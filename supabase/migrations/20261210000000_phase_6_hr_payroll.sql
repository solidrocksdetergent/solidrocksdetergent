-- Phase 6: employee records, recruitment, attendance, leave, payroll and salary controls.
create table public.employees (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_number text not null,
  auth_user_id uuid,
  full_name text not null,
  email text not null default '',
  phone text not null default '',
  department_id uuid,
  job_title text not null default '',
  employment_type text not null default 'permanent' check(employment_type in ('permanent','contract','casual','daily_wage')),
  status text not null default 'active' check(status in ('active','on_leave','inactive','terminated')),
  hire_date date not null default current_date,
  pay_basis text not null default 'monthly' check(pay_basis in ('monthly','daily','hourly')),
  base_rate numeric(18,2) not null default 0 check(base_rate>=0),
  nssf_number text not null default '',
  tin_number text not null default '',
  bank_name text not null default '',
  bank_account text not null default '',
  mobile_money_number text not null default '',
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(auth_user_id,company_id) references public.user_profiles(user_id,company_id) on delete set null (auth_user_id),
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete set null (department_id),
  unique(id,company_id), unique(company_id,employee_number), unique(auth_user_id)
);
create index employees_company_status_idx on public.employees(company_id,status,full_name);

create table public.employee_documents (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  document_type text not null default 'other' check(document_type in ('contract','identification','certificate','payroll','other')),
  file_name text not null,
  storage_path text not null unique,
  mime_type text not null default 'application/octet-stream',
  file_size bigint not null default 0 check(file_size>=0),
  uploaded_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete cascade
);

create table public.job_requisitions (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  department_id uuid not null,
  product_id uuid,
  job_title text not null,
  employment_type text not null default 'permanent' check(employment_type in ('permanent','contract','casual','daily_wage')),
  openings integer not null default 1 check(openings>0),
  description text not null default '',
  status text not null default 'open' check(status in ('open','paused','filled','closed')),
  requested_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  unique(id,company_id)
);

create table public.job_candidates (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  job_requisition_id uuid not null,
  full_name text not null,
  email text not null default '',
  phone text not null default '',
  stage text not null default 'applied' check(stage in ('applied','screening','interview','offer','hired','rejected')),
  notes text not null default '',
  applied_at date not null default current_date,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(job_requisition_id,company_id) references public.job_requisitions(id,company_id) on delete cascade
);

create table public.employee_access_requests (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  email text not null,
  role_slug text not null check(role_slug in ('hr_manager','accounting_manager','production_manager','sales_logistics_manager','procurement_logistics_manager','marketing_manager')),
  status text not null default 'pending' check(status in ('pending','approved','rejected')),
  request_note text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  auth_user_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete cascade
);

create table public.employee_attendance (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  product_id uuid,
  department_id uuid,
  work_date date not null,
  shift text not null default 'Day',
  attendance_status text not null check(attendance_status in ('present','absent','leave','off_shift')),
  hours_worked numeric(10,2) not null default 0 check(hours_worked>=0),
  overtime_hours numeric(10,2) not null default 0 check(overtime_hours>=0),
  notes text not null default '',
  recorded_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete restrict,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  unique nulls not distinct(company_id,employee_id,work_date,shift,product_id)
);
create index employee_attendance_date_idx on public.employee_attendance(company_id,work_date desc,product_id);

create table public.leave_requests (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  product_id uuid,
  leave_type text not null default 'annual' check(leave_type in ('annual','sick','maternity','paternity','unpaid','other')),
  start_date date not null,
  end_date date not null,
  reason text not null default '',
  status text not null default 'pending' check(status in ('pending','approved','rejected','cancelled')),
  decision_note text not null default '',
  requested_by uuid references auth.users(id) on delete set null,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete restrict,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  check(end_date>=start_date)
);

create table public.performance_reviews (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  review_date date not null default current_date,
  review_period text not null default '',
  rating numeric(3,1) check(rating between 1 and 5),
  strengths text not null default '',
  improvement_plan text not null default '',
  notes text not null default '',
  reviewer_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete cascade
);

create table public.disciplinary_cases (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  case_date date not null default current_date,
  case_type text not null default 'other' check(case_type in ('warning','attendance','conduct','safety','other')),
  summary text not null,
  action_taken text not null default '',
  status text not null default 'open' check(status in ('open','resolved','closed')),
  recorded_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete cascade
);

create table public.payroll_runs (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  run_number text not null default ('PAY-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,10))),
  period_start date not null,
  period_end date not null,
  pay_date date not null default current_date,
  payment_method text not null default 'bank' check(payment_method in ('cash','bank','mobile_money')),
  status text not null default 'draft' check(status in ('draft','paid')),
  total_gross numeric(18,2) not null default 0,
  total_net numeric(18,2) not null default 0,
  total_paye numeric(18,2) not null default 0,
  total_nssf numeric(18,2) not null default 0,
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  paid_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  paid_at timestamptz,
  check(period_end>=period_start),
  unique(id,company_id), unique(company_id,run_number)
);

create table public.payroll_advances (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  employee_id uuid not null,
  product_id uuid not null,
  department_id uuid,
  amount numeric(18,2) not null check(amount>0),
  recovered_amount numeric(18,2) not null default 0 check(recovered_amount>=0 and recovered_amount<=amount),
  paid_at date not null default current_date,
  payment_method text not null check(payment_method in ('cash','bank','mobile_money')),
  reference text not null default '',
  status text not null default 'paid' check(status in ('paid','repaid','void')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete restrict,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  unique(id,company_id)
);

create table public.payroll_items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  payroll_run_id uuid not null,
  employee_id uuid not null,
  product_id uuid not null,
  department_id uuid,
  payroll_advance_id uuid,
  days_worked numeric(8,2) not null default 0 check(days_worked>=0),
  hours_worked numeric(10,2) not null default 0 check(hours_worked>=0),
  overtime_hours numeric(10,2) not null default 0 check(overtime_hours>=0),
  gross_pay numeric(18,2) not null check(gross_pay>=0),
  paye numeric(18,2) not null default 0 check(paye>=0),
  employee_nssf numeric(18,2) not null default 0 check(employee_nssf>=0),
  employer_nssf numeric(18,2) not null default 0 check(employer_nssf>=0),
  advance_deduction numeric(18,2) not null default 0 check(advance_deduction>=0),
  other_deductions numeric(18,2) not null default 0 check(other_deductions>=0),
  net_pay numeric(18,2) generated always as (gross_pay-paye-employee_nssf-advance_deduction-other_deductions) stored,
  created_at timestamptz not null default now(),
  foreign key(payroll_run_id,company_id) references public.payroll_runs(id,company_id) on delete cascade,
  foreign key(employee_id,company_id) references public.employees(id,company_id) on delete restrict,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  foreign key(payroll_advance_id,company_id) references public.payroll_advances(id,company_id) on delete restrict,
  check(net_pay>=0), unique(payroll_run_id,employee_id,product_id)
);
create index payroll_items_employee_idx on public.payroll_items(company_id,employee_id,payroll_run_id);

insert into public.accounting_accounts(company_id,code,name,account_type,normal_balance,system_key,is_control)
select c.id,v.code,v.name,v.kind,v.normal,v.key,v.control from public.companies c
cross join (values
 ('1120','Employee advances','asset','debit','employee_advances',true),
 ('2150','Other payroll deductions payable','liability','credit','other_payroll_deductions',true),
 ('5500','Payroll expense','expense','debit','payroll_expense',false)
) as v(code,name,kind,normal,key,control)
on conflict(company_id,code) do nothing;

create or replace function app_private.can_hr(p_company_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select app_private.has_company_role(p_company_id,'owner') or app_private.has_company_role(p_company_id,'hr_manager');
$$;
grant execute on function app_private.can_hr(uuid) to authenticated;

create or replace function app_private.refresh_attendance_summary(p_company_id uuid,p_product_id uuid,p_work_date date,p_shift text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_planned integer; v_present integer; v_absent integer; v_hours numeric(12,4); v_id uuid;
begin
  if p_product_id is null then return; end if;
  select count(distinct employee_id),count(distinct employee_id) filter(where attendance_status='present'),count(distinct employee_id) filter(where attendance_status='absent'),coalesce(sum(hours_worked+overtime_hours) filter(where attendance_status='present'),0)
    into v_planned,v_present,v_absent,v_hours from public.employee_attendance where company_id=p_company_id and product_id=p_product_id and work_date=p_work_date and shift=p_shift;
  select id into v_id from public.production_attendance_summaries where company_id=p_company_id and product_id=p_product_id and work_date=p_work_date and shift=p_shift;
  if v_planned=0 then delete from public.production_attendance_summaries where company_id=p_company_id and product_id=p_product_id and work_date=p_work_date and shift=p_shift;
  elsif v_id is null then
    insert into public.production_attendance_summaries(company_id,product_id,work_date,shift,planned_headcount,present_headcount,absent_headcount,labor_hours,source_record_count,updated_by)
    values(p_company_id,p_product_id,p_work_date,p_shift,v_planned,v_present,v_absent,v_hours,v_planned,auth.uid());
  else
    update public.production_attendance_summaries set planned_headcount=v_planned,present_headcount=v_present,absent_headcount=v_absent,labor_hours=v_hours,source_record_count=v_planned,updated_at=now(),updated_by=auth.uid()
    where id=v_id;
  end if;
end $$;

create or replace function app_private.sync_employee_attendance_summary()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if tg_op<>'INSERT' then perform app_private.refresh_attendance_summary(old.company_id,old.product_id,old.work_date,old.shift); end if;
  if tg_op<>'DELETE' then perform app_private.refresh_attendance_summary(new.company_id,new.product_id,new.work_date,new.shift); return new; end if;
  return old;
end $$;
create trigger employee_attendance_summary after insert or update or delete on public.employee_attendance for each row execute function app_private.sync_employee_attendance_summary();

create or replace function app_private.account_employee_advance()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_cash text;
begin
  v_cash:=case new.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
  perform app_private.post_accounting_entry(new.company_id,'payroll_advance',new.id,'advance',new.paid_at,new.reference,'Employee salary advance',
    jsonb_build_array(jsonb_build_object('account_key','employee_advances','product_id',new.product_id,'department_id',new.department_id,'debit',new.amount,'credit',0,'description','Employee advance receivable'),jsonb_build_object('account_key',v_cash,'product_id',new.product_id,'department_id',new.department_id,'debit',0,'credit',new.amount,'description','Advance paid')),new.created_by);
  return new;
end $$;
create trigger accounting_employee_advance after insert on public.payroll_advances for each row when(new.status='paid') execute function app_private.account_employee_advance();

create or replace function app_private.account_payroll_run()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_item record; v_cash text; v_clearing numeric(18,2); v_clear numeric(18,2); v_expense numeric(18,2); v_lines jsonb; v_run_total numeric(18,2); v_cleared jsonb:='{}'::jsonb; v_prior numeric(18,2);
begin
  if new.status='paid' and old.status is distinct from new.status then
    v_cash:=case new.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
    v_lines:='[]'::jsonb;
    for v_item in select * from public.payroll_items where company_id=new.company_id and payroll_run_id=new.id order by employee_id,product_id loop
      select greatest(0,coalesce(sum(jl.credit-jl.debit),0)) into v_clearing from public.journal_lines jl join public.accounting_accounts aa on aa.id=jl.account_id and aa.company_id=jl.company_id join public.journal_entries je on je.id=jl.journal_entry_id and je.company_id=jl.company_id
        where jl.company_id=new.company_id and jl.product_id=v_item.product_id and aa.system_key='production_cost_clearing' and je.entry_date<=new.pay_date;
      v_prior:=coalesce((v_cleared->>v_item.product_id::text)::numeric,0);
      v_clear:=least(v_item.gross_pay,greatest(0,v_clearing-v_prior));
      v_cleared:=jsonb_set(v_cleared,array[v_item.product_id::text],to_jsonb(v_prior+v_clear),true);
      v_expense:=v_item.gross_pay+v_item.employer_nssf-v_clear;
      if v_clear>0 then v_lines:=v_lines||jsonb_build_array(jsonb_build_object('account_key','production_cost_clearing','product_id',v_item.product_id,'department_id',v_item.department_id,'debit',v_clear,'credit',0,'description','Production labor clearing - payroll')); end if;
      if v_expense>0 then v_lines:=v_lines||jsonb_build_array(jsonb_build_object('account_key','payroll_expense','product_id',v_item.product_id,'department_id',v_item.department_id,'debit',v_expense,'credit',0,'description','Payroll gross and employer contributions')); end if;
      if v_item.net_pay>0 then v_lines:=v_lines||jsonb_build_array(jsonb_build_object('account_key',v_cash,'product_id',v_item.product_id,'department_id',v_item.department_id,'debit',0,'credit',v_item.net_pay,'description','Net payroll paid')); end if;
      if v_item.paye+v_item.employee_nssf+v_item.employer_nssf>0 then v_lines:=v_lines||jsonb_build_array(jsonb_build_object('account_key','taxes_payable','product_id',v_item.product_id,'department_id',v_item.department_id,'debit',0,'credit',v_item.paye+v_item.employee_nssf+v_item.employer_nssf,'description','PAYE and NSSF payable')); end if;
      if v_item.advance_deduction>0 then v_lines:=v_lines||jsonb_build_array(jsonb_build_object('account_key','employee_advances','product_id',v_item.product_id,'department_id',v_item.department_id,'debit',0,'credit',v_item.advance_deduction,'description','Advance recovered')); end if;
      if v_item.other_deductions>0 then v_lines:=v_lines||jsonb_build_array(jsonb_build_object('account_key','other_payroll_deductions','product_id',v_item.product_id,'department_id',v_item.department_id,'debit',0,'credit',v_item.other_deductions,'description','Other payroll deduction payable')); end if;
    end loop;
    select coalesce(sum(gross_pay),0) into v_run_total from public.payroll_items where payroll_run_id=new.id;
    if v_run_total<=0 then raise exception 'Payroll run must contain at least one positive payroll item'; end if;
    perform app_private.post_accounting_entry(new.company_id,'payroll_run',new.id,'payroll',new.pay_date,new.run_number,'Payroll for '||new.period_start||' to '||new.period_end,v_lines,new.created_by);
  end if;
  return new;
end $$;
create trigger accounting_payroll_run after update of status on public.payroll_runs for each row execute function app_private.account_payroll_run();

create or replace function public.record_payroll_advance(p_employee_id uuid,p_product_id uuid,p_department_id uuid,p_amount numeric,p_paid_at date,p_method text,p_reference text default '')
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_hr(v_company_id) then raise exception 'HR Manager or Owner access is required'; end if;
  if p_amount<=0 or p_method not in ('cash','bank','mobile_money') then raise exception 'Advance amount and payment method are invalid'; end if;
  if exists(select 1 from public.accounting_periods where company_id=v_company_id and status='closed' and p_paid_at between period_start and period_end) then raise exception 'Accounting period is closed'; end if;
  insert into public.payroll_advances(company_id,employee_id,product_id,department_id,amount,paid_at,payment_method,reference,created_by)
  values(v_company_id,p_employee_id,p_product_id,p_department_id,p_amount,p_paid_at,p_method,coalesce(trim(p_reference),''),auth.uid()) returning id into v_id;
  return v_id;
end $$;
revoke all on function public.record_payroll_advance(uuid,uuid,uuid,numeric,date,text,text) from public,anon;
grant execute on function public.record_payroll_advance(uuid,uuid,uuid,numeric,date,text,text) to authenticated;

create or replace function public.process_payroll_run(p_payroll_run_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_run public.payroll_runs%rowtype; v_item record; v_available numeric(18,2); v_paye numeric(18,2); v_nssf numeric(18,2);
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_hr(v_company_id) then raise exception 'HR Manager or Owner access is required to process payroll'; end if;
  select * into v_run from public.payroll_runs where id=p_payroll_run_id and company_id=v_company_id for update;
  if not found or v_run.status<>'draft' then raise exception 'Choose a draft payroll run'; end if;
  if exists(select 1 from public.accounting_periods where company_id=v_company_id and status='closed' and v_run.pay_date between period_start and period_end) then raise exception 'Accounting period is closed'; end if;
  if not exists(select 1 from public.payroll_items where company_id=v_company_id and payroll_run_id=v_run.id) then raise exception 'Add payroll items before processing'; end if;
  for v_item in select * from public.payroll_items where company_id=v_company_id and payroll_run_id=v_run.id and advance_deduction>0 loop
    if v_item.payroll_advance_id is null then raise exception 'Select the salary advance being recovered'; end if;
    select amount-recovered_amount into v_available from public.payroll_advances where id=v_item.payroll_advance_id and company_id=v_company_id and employee_id=v_item.employee_id and product_id=v_item.product_id and status='paid' for update;
    if not found or v_item.advance_deduction>v_available then raise exception 'Payroll advance recovery exceeds the employee balance'; end if;
    update public.payroll_advances set recovered_amount=recovered_amount+v_item.advance_deduction,status=case when recovered_amount+v_item.advance_deduction>=amount then 'repaid' else 'paid' end where id=v_item.payroll_advance_id;
  end loop;
  select coalesce(sum(gross_pay),0),coalesce(sum(paye),0),coalesce(sum(employee_nssf+employer_nssf),0) into v_available,v_paye,v_nssf from public.payroll_items where company_id=v_company_id and payroll_run_id=v_run.id;
  update public.payroll_runs set status='paid',total_gross=v_available,total_net=(select sum(net_pay) from public.payroll_items where payroll_run_id=v_run.id),total_paye=v_paye,total_nssf=v_nssf,paid_by=auth.uid(),paid_at=now() where id=v_run.id;
  insert into public.tax_records(company_id,product_id,department_id,tax_type,period_start,period_end,taxable_amount,tax_amount,status,reference,notes,created_by)
  select v_company_id,pi.product_id,pi.department_id,t.tax_type,v_run.period_start,v_run.period_end,sum(pi.gross_pay),sum(t.tax_amount),'accrued',v_run.run_number,'Automatic payroll tax tracking from payroll run '||v_run.run_number,auth.uid()
  from public.payroll_items pi cross join lateral (values ('paye',pi.paye),('nssf',pi.employee_nssf+pi.employer_nssf)) t(tax_type,tax_amount)
  where pi.company_id=v_company_id and pi.payroll_run_id=v_run.id and t.tax_amount>0 group by pi.product_id,pi.department_id,t.tax_type;
end $$;
revoke all on function public.process_payroll_run(uuid) from public,anon;
grant execute on function public.process_payroll_run(uuid) to authenticated;

alter table public.employees enable row level security;
alter table public.employee_documents enable row level security;
alter table public.job_requisitions enable row level security;
alter table public.job_candidates enable row level security;
alter table public.employee_access_requests enable row level security;
alter table public.employee_attendance enable row level security;
alter table public.leave_requests enable row level security;
alter table public.performance_reviews enable row level security;
alter table public.disciplinary_cases enable row level security;
alter table public.payroll_runs enable row level security;
alter table public.payroll_items enable row level security;
alter table public.payroll_advances enable row level security;
grant select,insert,update on public.employees,public.employee_attendance,public.leave_requests,public.job_requisitions,public.job_candidates,public.performance_reviews,public.disciplinary_cases to authenticated;
grant select,insert on public.employee_documents,public.employee_access_requests,public.payroll_runs to authenticated;
grant select,insert,update,delete on public.payroll_items to authenticated;
grant select on public.payroll_advances to authenticated;

create policy "hr and accounting read employee salary records" on public.employees for select to authenticated using(app_private.can_hr(company_id) or app_private.can_account(company_id));
create policy "hr manages employee records" on public.employees for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr reads employee documents" on public.employee_documents for select to authenticated using(app_private.can_hr(company_id));
create policy "hr manages employee documents" on public.employee_documents for insert to authenticated with check(app_private.can_hr(company_id));
create policy "hr removes employee documents" on public.employee_documents for delete to authenticated using(app_private.can_hr(company_id));
create policy "hr reads recruitment" on public.job_requisitions for select to authenticated using(app_private.can_hr(company_id));
create policy "hr manages recruitment" on public.job_requisitions for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr reads candidates" on public.job_candidates for select to authenticated using(app_private.can_hr(company_id));
create policy "hr manages candidates" on public.job_candidates for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr and owner read access requests" on public.employee_access_requests for select to authenticated using(app_private.can_hr(company_id));
create policy "hr creates access requests" on public.employee_access_requests for insert to authenticated with check(app_private.can_hr(company_id));
create policy "hr manages employee attendance" on public.employee_attendance for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr manages leave requests" on public.leave_requests for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr manages appraisals" on public.performance_reviews for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr manages discipline records" on public.disciplinary_cases for all to authenticated using(app_private.can_hr(company_id)) with check(app_private.can_hr(company_id));
create policy "hr and accounting read payroll runs" on public.payroll_runs for select to authenticated using(app_private.can_hr(company_id) or app_private.can_account(company_id));
create policy "hr creates draft payroll runs" on public.payroll_runs for insert to authenticated with check(app_private.can_hr(company_id) and status='draft');
create policy "hr and accounting read payroll items" on public.payroll_items for select to authenticated using(app_private.can_hr(company_id) or app_private.can_account(company_id));
create policy "hr edits draft payroll items" on public.payroll_items for insert to authenticated with check(app_private.can_hr(company_id) and exists(select 1 from public.payroll_runs pr where pr.id=public.payroll_items.payroll_run_id and pr.company_id=public.payroll_items.company_id and pr.status='draft'));
create policy "hr updates draft payroll items" on public.payroll_items for update to authenticated using(app_private.can_hr(company_id) and exists(select 1 from public.payroll_runs pr where pr.id=public.payroll_items.payroll_run_id and pr.company_id=public.payroll_items.company_id and pr.status='draft')) with check(app_private.can_hr(company_id) and exists(select 1 from public.payroll_runs pr where pr.id=public.payroll_items.payroll_run_id and pr.company_id=public.payroll_items.company_id and pr.status='draft'));
create policy "hr deletes draft payroll items" on public.payroll_items for delete to authenticated using(app_private.can_hr(company_id) and exists(select 1 from public.payroll_runs pr where pr.id=public.payroll_items.payroll_run_id and pr.company_id=public.payroll_items.company_id and pr.status='draft'));
create policy "hr reads payroll advances" on public.payroll_advances for select to authenticated using(app_private.can_hr(company_id) or app_private.can_account(company_id));

create trigger employees_audit after insert or update or delete on public.employees for each row execute function app_private.log_procurement_change();
create trigger employee_documents_audit after insert or update or delete on public.employee_documents for each row execute function app_private.log_procurement_change();
create trigger employee_attendance_audit after insert or update or delete on public.employee_attendance for each row execute function app_private.log_procurement_change();
create trigger leave_requests_audit after insert or update or delete on public.leave_requests for each row execute function app_private.log_procurement_change();
create trigger job_requisitions_audit after insert or update or delete on public.job_requisitions for each row execute function app_private.log_procurement_change();
create trigger job_candidates_audit after insert or update or delete on public.job_candidates for each row execute function app_private.log_procurement_change();
create trigger performance_reviews_audit after insert or update or delete on public.performance_reviews for each row execute function app_private.log_procurement_change();
create trigger disciplinary_cases_audit after insert or update or delete on public.disciplinary_cases for each row execute function app_private.log_procurement_change();
create trigger payroll_runs_audit after insert or update or delete on public.payroll_runs for each row execute function app_private.log_procurement_change();
create trigger payroll_items_audit after insert or update or delete on public.payroll_items for each row execute function app_private.log_procurement_change();
create trigger payroll_advances_audit after insert or update or delete on public.payroll_advances for each row execute function app_private.log_procurement_change();

-- Private employee files are stored under company/employee paths.
insert into storage.buckets(id,name,public) values('employee-documents','employee-documents',false) on conflict(id) do nothing;
create policy "hr reads employee files" on storage.objects for select to authenticated using(bucket_id='employee-documents' and (storage.foldername(name))[1]=(select up.company_id::text from public.user_profiles up where up.user_id=auth.uid() and up.status='active') and app_private.can_hr((select up.company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active')));
create policy "hr uploads employee files" on storage.objects for insert to authenticated with check(bucket_id='employee-documents' and (storage.foldername(name))[1]=(select up.company_id::text from public.user_profiles up where up.user_id=auth.uid() and up.status='active') and app_private.can_hr((select up.company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active')));
create policy "hr deletes employee files" on storage.objects for delete to authenticated using(bucket_id='employee-documents' and (storage.foldername(name))[1]=(select up.company_id::text from public.user_profiles up where up.user_id=auth.uid() and up.status='active') and app_private.can_hr((select up.company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active')));

