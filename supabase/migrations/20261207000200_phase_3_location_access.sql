-- Production managers need to select a storage location while posting stock movements.
create policy "production reads active inventory locations" on public.inventory_locations for select to authenticated
using (status='active' and (app_private.can_produce(company_id) or app_private.can_procure(company_id)));

