create table public.production_attendance_summaries (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  work_date date not null,
  shift text not null,
  planned_headcount integer not null default 0 check (planned_headcount >= 0),
  present_headcount integer not null default 0 check (present_headcount >= 0),
  absent_headcount integer not null default 0 check (absent_headcount >= 0),
  labor_hours numeric(12,4) not null default 0 check (labor_hours >= 0),
  source_record_count integer not null default 0 check (source_record_count >= 0),
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete set null,
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  unique(company_id,product_id,work_date,shift),
  check(present_headcount+absent_headcount <= planned_headcount or planned_headcount=0)
);
create index production_attendance_product_date_idx on public.production_attendance_summaries(company_id,product_id,work_date desc);
alter table public.production_attendance_summaries enable row level security;
grant select,insert,update on public.production_attendance_summaries to authenticated;
create policy "production and owner read shift attendance" on public.production_attendance_summaries for select to authenticated
using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'hr_manager')));
create policy "hr and owner maintain shift attendance summaries" on public.production_attendance_summaries for all to authenticated
using(app_private.can_access_product(company_id,product_id) and (app_private.has_company_role(company_id,'owner') or app_private.has_company_role(company_id,'hr_manager')))
with check(app_private.can_access_product(company_id,product_id) and (app_private.has_company_role(company_id,'owner') or app_private.has_company_role(company_id,'hr_manager')));
create trigger production_attendance_summaries_audit after insert or update or delete on public.production_attendance_summaries
for each row execute function app_private.log_procurement_change();

