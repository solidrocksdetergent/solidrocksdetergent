-- Audit procurement line items and derived stock changes as well as parent records.
create trigger material_product_allocations_audit after insert or update or delete on public.item_products
for each row execute function app_private.log_procurement_change();
create trigger inventory_balances_audit after insert or update or delete on public.inventory_balances
for each row execute function app_private.log_procurement_change();
create trigger product_inventory_balances_audit after insert or update or delete on public.inventory_product_balances
for each row execute function app_private.log_procurement_change();
create trigger requisition_lines_audit after insert or update or delete on public.requisition_items
for each row execute function app_private.log_procurement_change();
create trigger purchase_order_lines_audit after insert or update or delete on public.purchase_order_items
for each row execute function app_private.log_procurement_change();
create trigger goods_receipt_lines_audit after insert or update or delete on public.goods_receipt_items
for each row execute function app_private.log_procurement_change();

