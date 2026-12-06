-- Enforce one budget per product, optional department, and period.
alter table public.product_budgets
  add constraint product_budgets_scope_period_key
  unique nulls not distinct(company_id,product_id,department_id,period_start,period_end);

