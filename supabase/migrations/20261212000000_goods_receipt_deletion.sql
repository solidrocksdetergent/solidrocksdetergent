-- Permanently remove receipt lines or a whole receipt while keeping inventory,
-- purchase-order state, accounting, and the audit trail consistent.
create trigger goods_receipt_items_audit
after insert or update or delete on public.goods_receipt_items
for each row execute function app_private.log_procurement_change();

create or replace function public.delete_goods_receipt(
  p_goods_receipt_id uuid,
  p_goods_receipt_item_id uuid default null
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_receipt public.goods_receipts%rowtype;
  v_po public.purchase_orders%rowtype;
  v_lines_deleted integer := 0;
  v_movement record;
  v_line_ids uuid[];
  v_remaining_qty boolean;
  v_has_final boolean;
  v_new_status text;
  v_new_transport numeric(18,2);
begin
  select * into v_receipt from public.goods_receipts
  where id = p_goods_receipt_id for update;
  if not found or not app_private.can_procure(v_receipt.company_id) then
    raise exception 'Only Procurement or Owner can delete a goods receipt';
  end if;
  select * into v_po from public.purchase_orders
  where id = v_receipt.purchase_order_id for update;
  if not found then raise exception 'The purchase order for this receipt was not found'; end if;

  if p_goods_receipt_item_id is not null and not exists (
    select 1 from public.goods_receipt_items
    where id = p_goods_receipt_item_id and goods_receipt_id = v_receipt.id
      and company_id = v_receipt.company_id
  ) then raise exception 'The selected line does not belong to this receipt'; end if;

  select array_agg(id) into v_line_ids from public.goods_receipt_items
  where goods_receipt_id = v_receipt.id and company_id = v_receipt.company_id
    and (p_goods_receipt_item_id is null or id = p_goods_receipt_item_id);
  if coalesce(array_length(v_line_ids, 1), 0) = 0 then
    raise exception 'There are no receipt lines to delete';
  end if;

  -- Deletion may not remove stock that has already been used or dispatched.
  if exists (
    select 1 from (
      select item_id, inventory_location_id, sum(quantity) quantity
      from public.inventory_movements
      where company_id = v_receipt.company_id and goods_receipt_item_id = any(v_line_ids)
        and movement_type = 'purchase_receipt' and direction = 'in'
      group by item_id, inventory_location_id
    ) required
    left join public.inventory_balances b on b.company_id = v_receipt.company_id
      and b.item_id = required.item_id and b.inventory_location_id = required.inventory_location_id
    where coalesce(b.on_hand_quantity, 0) < required.quantity
  ) then
    raise exception 'Cannot delete this receipt: some received stock has already been used. Delete is allowed only when the full received quantity is still in stock.';
  end if;
  if exists (
    select 1 from (
      select product_id, item_id, inventory_location_id, sum(quantity) quantity
      from public.inventory_movements
      where company_id = v_receipt.company_id and goods_receipt_item_id = any(v_line_ids)
        and movement_type = 'purchase_receipt' and direction = 'in'
      group by product_id, item_id, inventory_location_id
    ) required
    left join public.inventory_product_balances b on b.company_id = v_receipt.company_id
      and b.product_id = required.product_id and b.item_id = required.item_id
      and b.inventory_location_id = required.inventory_location_id
    where coalesce(b.on_hand_quantity, 0) < required.quantity
  ) then
    raise exception 'Cannot delete this receipt: a product allocation has already been used. Restore the allocated quantity before deleting.';
  end if;

  -- Reverse each automatic receipt journal with a new immutable correcting entry.
  for v_movement in
    select * from public.inventory_movements
    where company_id = v_receipt.company_id and goods_receipt_item_id = any(v_line_ids)
      and movement_type = 'purchase_receipt' and direction = 'in'
    for update
  loop
    if round(v_movement.quantity * v_movement.unit_cost, 2) > 0 then
      perform app_private.post_accounting_entry(
        v_movement.company_id, 'inventory_receipt_reversal', v_movement.id, 'delete',
        current_date, 'GRN-DELETE-' || v_movement.goods_receipt_item_id::text,
        'Deleted raw-material receipt reversal',
        jsonb_build_array(
          jsonb_build_object('account_key','goods_received_not_invoiced','product_id',v_movement.product_id,
            'debit',round(v_movement.quantity*v_movement.unit_cost,2),'credit',0,'description','Receipt deletion reversal'),
          jsonb_build_object('account_key','raw_material_inventory','product_id',v_movement.product_id,
            'debit',0,'credit',round(v_movement.quantity*v_movement.unit_cost,2),'description','Raw material inventory removed')
        ), auth.uid()
      );
    end if;
  end loop;

  -- Apply stock reversals before deleting the source movements and receipt rows.
  update public.inventory_balances b set on_hand_quantity = b.on_hand_quantity - x.quantity, updated_at = now()
  from (
    select item_id, inventory_location_id, sum(quantity) quantity
    from public.inventory_movements where company_id = v_receipt.company_id
      and goods_receipt_item_id = any(v_line_ids) and movement_type = 'purchase_receipt' and direction = 'in'
    group by item_id, inventory_location_id
  ) x where b.company_id = v_receipt.company_id and b.item_id = x.item_id
    and b.inventory_location_id = x.inventory_location_id;
  update public.inventory_product_balances b set on_hand_quantity = b.on_hand_quantity - x.quantity, updated_at = now()
  from (
    select product_id, item_id, inventory_location_id, sum(quantity) quantity
    from public.inventory_movements where company_id = v_receipt.company_id
      and goods_receipt_item_id = any(v_line_ids) and movement_type = 'purchase_receipt' and direction = 'in'
    group by product_id, item_id, inventory_location_id
  ) x where b.company_id = v_receipt.company_id and b.product_id = x.product_id
    and b.item_id = x.item_id and b.inventory_location_id = x.inventory_location_id;

  delete from public.inventory_movements where company_id = v_receipt.company_id
    and goods_receipt_item_id = any(v_line_ids) and movement_type = 'purchase_receipt';
  delete from public.goods_receipt_items where company_id = v_receipt.company_id and id = any(v_line_ids);
  get diagnostics v_lines_deleted = row_count;

  if p_goods_receipt_item_id is null then
    delete from public.goods_receipts where id = v_receipt.id and company_id = v_receipt.company_id;
    v_new_transport := greatest(v_po.transport_cost - v_receipt.transport_cost, 0);
  else
    v_new_transport := v_po.transport_cost;
  end if;

  select exists (
    select 1 from public.goods_receipts gr where gr.purchase_order_id = v_po.id
      and gr.company_id = v_po.company_id and gr.is_final
  ) into v_has_final;
  select exists (
    select 1 from public.purchase_order_items poi where poi.purchase_order_id = v_po.id
      and poi.company_id = v_po.company_id and poi.quantity > coalesce((
        select sum(gri.quantity_received + gri.shortage_quantity)
        from public.goods_receipt_items gri where gri.purchase_order_item_id = poi.id
      ), 0)
  ) into v_remaining_qty;
  v_new_status := case when v_has_final and not v_remaining_qty then 'received'
    when exists (select 1 from public.goods_receipt_items gri join public.goods_receipts gr on gr.id=gri.goods_receipt_id
      where gr.purchase_order_id=v_po.id and gr.company_id=v_po.company_id) then 'partially_received'
    else 'ordered' end;
  update public.purchase_orders set status = v_new_status, transport_cost = v_new_transport,
    total = subtotal + v_new_transport where id = v_po.id and company_id = v_po.company_id;

  return jsonb_build_object('deleted_lines', v_lines_deleted,
    'deleted_receipt', p_goods_receipt_item_id is null, 'purchase_order_status', v_new_status);
end;
$$;

revoke all on function public.delete_goods_receipt(uuid,uuid) from public, anon;
grant execute on function public.delete_goods_receipt(uuid,uuid) to authenticated;

