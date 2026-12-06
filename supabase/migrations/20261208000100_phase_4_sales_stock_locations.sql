create policy "sales reads active finished goods locations" on public.inventory_locations for select to authenticated
using (status='active' and (app_private.can_sell(company_id) or app_private.can_procure(company_id) or app_private.can_produce(company_id)));

