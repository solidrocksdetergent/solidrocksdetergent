-- Keep requisition decisions behind the guarded workflow functions.
revoke update on public.requisitions from authenticated;
drop policy if exists "requesters and procurement update requisitions" on public.requisitions;

-- Qualify the outer balance row so product membership checks cannot become tautologies.
drop policy if exists "members read physical inventory balances" on public.inventory_balances;
create policy "members read physical inventory balances" on public.inventory_balances for select to authenticated
using (app_private.is_company_member(inventory_balances.company_id) and (
  app_private.can_procure(inventory_balances.company_id) or exists (
    select 1 from public.item_products ip
    where ip.company_id = inventory_balances.company_id and ip.item_id = inventory_balances.item_id
      and app_private.can_access_product(inventory_balances.company_id, ip.product_id)
  )
));

-- Supplier and purchasing information is limited to Procurement, Owner, and Accounting.
drop policy if exists "members read suppliers" on public.suppliers;
create policy "authorized users read suppliers" on public.suppliers for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read supplier price history" on public.supplier_item_prices;
create policy "authorized users read supplier price history" on public.supplier_item_prices for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read purchase orders" on public.purchase_orders;
create policy "authorized users read purchase orders" on public.purchase_orders for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read purchase order lines" on public.purchase_order_items;
create policy "authorized users read purchase order lines" on public.purchase_order_items for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read goods receipts" on public.goods_receipts;
create policy "authorized users read goods receipts" on public.goods_receipts for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read goods receipt lines" on public.goods_receipt_items;
create policy "authorized users read goods receipt lines" on public.goods_receipt_items for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read product inventory movements" on public.inventory_movements;
create policy "authorized users read inventory movements" on public.inventory_movements for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager')
  or app_private.has_company_role(company_id, 'production_manager'));
drop policy if exists "members read supplier invoices" on public.supplier_invoices;
create policy "authorized users read supplier invoices" on public.supplier_invoices for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));
drop policy if exists "members read supplier payments" on public.supplier_payments;
create policy "authorized users read supplier payments" on public.supplier_payments for select to authenticated
using (app_private.can_procure(company_id) or app_private.has_company_role(company_id, 'accounting_manager'));

create or replace function public.set_material_allocation(p_item_id uuid, p_allocations jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_company_id uuid;
  v_total numeric(9,4);
begin
  select up.company_id into v_company_id from public.user_profiles up
  where up.user_id = auth.uid() and up.status = 'active';
  if v_company_id is null or not app_private.can_procure(v_company_id) then
    raise exception 'Only Procurement or Owner can allocate shared materials';
  end if;
  if not exists (select 1 from public.items i where i.id = p_item_id and i.company_id = v_company_id and i.item_type in ('raw_material','packaging')) then
    raise exception 'Material does not belong to this company';
  end if;
  if jsonb_typeof(p_allocations) <> 'array' or jsonb_array_length(p_allocations) = 0 then
    raise exception 'Add at least one product allocation';
  end if;
  select sum((value->>'allocation_percent')::numeric) into v_total from jsonb_array_elements(p_allocations);
  if abs(coalesce(v_total, 0) - 100) > 0.0001 then raise exception 'Product allocations must total 100%%'; end if;
  if exists (
    select 1 from jsonb_array_elements(p_allocations) x
    where (x->>'allocation_percent')::numeric <= 0
       or not exists (select 1 from public.products p where p.id = (x->>'product_id')::uuid and p.company_id = v_company_id and p.status <> 'retired')
  ) then raise exception 'Each allocation needs a valid active product and a positive percentage'; end if;
  if (select count(*) from jsonb_array_elements(p_allocations)) <> (select count(distinct value->>'product_id') from jsonb_array_elements(p_allocations)) then
    raise exception 'A product can appear only once in the allocation';
  end if;
  if exists (select 1 from public.inventory_balances ib where ib.company_id=v_company_id and ib.item_id=p_item_id and ib.on_hand_quantity > 0) then
    raise exception 'Change product allocation before receiving stock so historical movements remain correctly attributed';
  end if;
  delete from public.item_products where company_id = v_company_id and item_id = p_item_id;
  insert into public.item_products(company_id,item_id,product_id,allocation_percent)
  select v_company_id,p_item_id,(value->>'product_id')::uuid,(value->>'allocation_percent')::numeric
  from jsonb_array_elements(p_allocations);
  insert into public.inventory_product_balances(company_id,item_id,inventory_location_id,product_id,on_hand_quantity)
  select v_company_id, ib.item_id, ib.inventory_location_id, ip.product_id,
         round(ib.on_hand_quantity * ip.allocation_percent / 100, 6)
  from public.inventory_balances ib
  join public.item_products ip on ip.company_id=ib.company_id and ip.item_id=ib.item_id
  where ib.company_id=v_company_id and ib.item_id=p_item_id
  on conflict (company_id,item_id,inventory_location_id,product_id) do update
    set on_hand_quantity=excluded.on_hand_quantity,updated_at=now();
  delete from public.inventory_product_balances ipb
  where ipb.company_id=v_company_id and ipb.item_id=p_item_id
    and not exists (select 1 from public.item_products ip where ip.company_id=ipb.company_id and ip.item_id=ipb.item_id and ip.product_id=ipb.product_id);
end;
$$;

create or replace function public.record_supplier_payment(
  p_supplier_invoice_id uuid,
  p_amount numeric,
  p_payment_method text,
  p_payment_reference text default '',
  p_paid_at timestamptz default now()
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_invoice public.supplier_invoices%rowtype;
  v_paid numeric(18,2);
  v_payment_id uuid;
begin
  select * into v_invoice from public.supplier_invoices where id=p_supplier_invoice_id for update;
  if not found or not app_private.can_procure(v_invoice.company_id) then raise exception 'Only Procurement or Owner can record supplier payments'; end if;
  if v_invoice.status='void' then raise exception 'A void invoice cannot be paid'; end if;
  if p_amount is null or p_amount <= 0 then raise exception 'Payment amount must be positive'; end if;
  if p_payment_method not in ('cash','bank','mobile_money','other') then raise exception 'Choose a valid payment method'; end if;
  select coalesce(sum(sp.amount),0) into v_paid from public.supplier_payments sp where sp.supplier_invoice_id=v_invoice.id;
  if p_amount > v_invoice.amount-v_paid then raise exception 'Payment exceeds the remaining invoice balance of %', v_invoice.amount-v_paid; end if;
  insert into public.supplier_payments(company_id,product_id,supplier_invoice_id,amount,payment_method,payment_reference,paid_at,created_by)
  values(v_invoice.company_id,v_invoice.product_id,v_invoice.id,p_amount,p_payment_method,coalesce(trim(p_payment_reference),''),coalesce(p_paid_at,now()),auth.uid())
  returning id into v_payment_id;
  update public.supplier_invoices set status=case when v_paid+p_amount >= amount then 'paid' else 'partial' end where id=v_invoice.id;
  return v_payment_id;
end;
$$;

create or replace function app_private.prevent_incomplete_receipt_close()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status='received' and old.status is distinct from new.status and exists (
    select 1 from public.purchase_order_items poi
    where poi.purchase_order_id=new.id and poi.quantity > coalesce((
      select sum(gri.quantity_received+gri.shortage_quantity) from public.goods_receipt_items gri where gri.purchase_order_item_id=poi.id
    ),0)
  ) then raise exception 'A final receipt must account for every ordered quantity'; end if;
  return new;
end;
$$;
create trigger purchase_order_complete_receipt_guard before update of status on public.purchase_orders
for each row execute function app_private.prevent_incomplete_receipt_close();

revoke all on function public.set_material_allocation(uuid,jsonb) from public,anon;
revoke all on function public.record_supplier_payment(uuid,numeric,text,text,timestamptz) from public,anon;
grant execute on function public.set_material_allocation(uuid,jsonb) to authenticated;
grant execute on function public.record_supplier_payment(uuid,numeric,text,text,timestamptz) to authenticated;

