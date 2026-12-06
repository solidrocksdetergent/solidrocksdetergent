-- Phase 7: flexible marketing tools with aggregated sales access and automatic expense posting.
create table public.marketing_campaigns (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  campaign_name text not null,
  channel text not null default '',
  sales_location_id uuid,
  status text not null default 'planning' check(status in ('planning','active','paused','completed','cancelled')),
  start_date date,
  end_date date,
  target_units numeric(18,3) check(target_units is null or target_units>=0),
  target_revenue numeric(18,2) check(target_revenue is null or target_revenue>=0),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(sales_location_id,company_id) references public.locations(id,company_id) on delete set null (sales_location_id),
  unique(id,company_id)
);
create index marketing_campaigns_product_date_idx on public.marketing_campaigns(company_id,product_id,start_date desc);

create table public.marketing_budget_requests (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  campaign_id uuid,
  requested_amount numeric(18,2) not null check(requested_amount>0),
  period_start date not null,
  period_end date not null,
  purpose text not null,
  supporting_data jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check(status in ('pending','approved','rejected','cancelled')),
  decision_note text not null default '',
  requested_by uuid references auth.users(id) on delete set null,
  decided_by uuid references auth.users(id) on delete set null,
  decided_at timestamptz,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(campaign_id,company_id) references public.marketing_campaigns(id,company_id) on delete set null (campaign_id),
  check(period_end>=period_start),
  unique(id,company_id)
);
create index marketing_budget_requests_product_status_idx on public.marketing_budget_requests(company_id,product_id,status,created_at desc);

create table public.marketing_expenses (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  campaign_id uuid,
  expense_date date not null default current_date,
  channel text not null default '',
  description text not null,
  amount numeric(18,2) not null check(amount>0),
  payment_method text not null check(payment_method in ('cash','bank','mobile_money')),
  reference text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(campaign_id,company_id) references public.marketing_campaigns(id,company_id) on delete set null (campaign_id),
  unique(id,company_id)
);
create index marketing_expenses_product_date_idx on public.marketing_expenses(company_id,product_id,expense_date desc);

create table public.marketing_campaign_results (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  campaign_id uuid not null,
  sales_before_units numeric(18,3) not null default 0 check(sales_before_units>=0),
  sales_before_revenue numeric(18,2) not null default 0 check(sales_before_revenue>=0),
  sales_during_units numeric(18,3) not null default 0 check(sales_during_units>=0),
  sales_during_revenue numeric(18,2) not null default 0 check(sales_during_revenue>=0),
  sales_after_units numeric(18,3) not null default 0 check(sales_after_units>=0),
  sales_after_revenue numeric(18,2) not null default 0 check(sales_after_revenue>=0),
  campaign_cost numeric(18,2) not null default 0 check(campaign_cost>=0),
  cost_per_sale numeric(18,2) not null default 0 check(cost_per_sale>=0),
  measured_at timestamptz not null default now(),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(campaign_id,company_id) references public.marketing_campaigns(id,company_id) on delete cascade,
  unique(id,company_id)
);

create table public.marketing_feedback (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  campaign_id uuid,
  sales_location_id uuid,
  received_at date not null default current_date,
  source text not null default '',
  contact_name text not null default '',
  feedback text not null,
  sentiment text not null default '',
  follow_up text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(campaign_id,company_id) references public.marketing_campaigns(id,company_id) on delete set null (campaign_id),
  foreign key(sales_location_id,company_id) references public.locations(id,company_id) on delete set null (sales_location_id),
  unique(id,company_id)
);

create table public.marketing_competitor_notes (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  sales_location_id uuid,
  competitor_name text not null,
  observed_at date not null default current_date,
  observed_price numeric(18,2) check(observed_price is null or observed_price>=0),
  channel text not null default '',
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(sales_location_id,company_id) references public.locations(id,company_id) on delete set null (sales_location_id),
  unique(id,company_id)
);

create table public.marketing_materials (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  title text not null,
  material_type text not null default '',
  channel text not null default '',
  resource_url text not null default '',
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  unique(id,company_id)
);

create table public.marketing_tasks (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  campaign_id uuid,
  title text not null,
  description text not null default '',
  due_date date,
  priority text not null default 'normal' check(priority in ('low','normal','high')),
  status text not null default 'open' check(status in ('open','in_progress','done','cancelled')),
  assigned_to uuid references auth.users(id) on delete set null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(campaign_id,company_id) references public.marketing_campaigns(id,company_id) on delete set null (campaign_id),
  unique(id,company_id)
);

-- Only aggregated posted sales are exposed to Marketing; invoice/customer/payment columns remain unavailable.
create or replace function public.marketing_sales_insights(p_start_date date,p_end_date date,p_product_id uuid default null)
returns table(product_id uuid,product_name text,location_id uuid,location_name text,sale_date date,units numeric,revenue numeric)
language plpgsql stable security definer set search_path = '' as $$
declare v_company_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not (app_private.has_company_role(v_company_id,'owner') or app_private.has_company_role(v_company_id,'marketing_manager')) then
    raise exception 'Marketing Manager or Owner access is required';
  end if;
  if p_start_date is null or p_end_date is null or p_end_date<p_start_date then raise exception 'Choose a valid date range'; end if;
  if p_product_id is not null and not app_private.can_access_product(v_company_id,p_product_id) then raise exception 'Product is not available in this company'; end if;
  return query
    select s.product_id,p.name,s.sales_location_id,l.name,s.sold_at::date,sum(s.quantity),sum(s.net_total)
    from public.sales s join public.products p on p.id=s.product_id and p.company_id=s.company_id
    join public.locations l on l.id=s.sales_location_id and l.company_id=s.company_id
    where s.company_id=v_company_id and s.status='posted' and s.sold_at>=p_start_date and s.sold_at<(p_end_date+1)
      and (p_product_id is null or s.product_id=p_product_id)
    group by s.product_id,p.name,s.sales_location_id,l.name,s.sold_at::date
    order by s.sold_at::date desc,p.name,l.name;
end $$;
revoke all on function public.marketing_sales_insights(date,date,uuid) from public,anon;
grant execute on function public.marketing_sales_insights(date,date,uuid) to authenticated;

insert into public.accounting_accounts(company_id,code,name,account_type,normal_balance,system_key,is_control)
select id,'5500','Marketing expense','expense','debit','marketing_expense',false from public.companies
on conflict(company_id,code) do nothing;

create or replace function app_private.post_marketing_expense() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_cash_key text;
begin
  v_cash_key:=case new.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
  perform app_private.post_accounting_entry(new.company_id,'marketing_expense',new.id,'expense',new.expense_date,new.reference,new.description,
    jsonb_build_array(
      jsonb_build_object('account_key','marketing_expense','product_id',new.product_id,'department_id',(select id from public.departments where company_id=new.company_id and slug='marketing' limit 1),'debit',new.amount,'credit',0,'description',new.description),
      jsonb_build_object('account_key',v_cash_key,'product_id',new.product_id,'department_id',(select id from public.departments where company_id=new.company_id and slug='marketing' limit 1),'debit',0,'credit',new.amount,'description','Marketing expense payment')
    ),new.created_by);
  return new;
end $$;
create trigger marketing_expense_accounting after insert on public.marketing_expenses for each row execute function app_private.post_marketing_expense();

do $$ declare t text; begin
  foreach t in array array['marketing_campaigns','marketing_budget_requests','marketing_expenses','marketing_campaign_results','marketing_feedback','marketing_competitor_notes','marketing_materials','marketing_tasks'] loop
    execute format('alter table public.%I enable row level security',t);
    execute format('grant select,insert,update,delete on public.%I to authenticated',t);
  end loop;
end $$;

create policy "marketing manages campaigns" on public.marketing_campaigns for all to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "marketing reads budget requests" on public.marketing_budget_requests for select to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner') or app_private.has_company_role(company_id,'accounting_manager'));
create policy "marketing submits budget requests" on public.marketing_budget_requests for insert to authenticated with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "owner decides marketing budget requests" on public.marketing_budget_requests for update to authenticated using(app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'owner'));
create policy "marketing reads expenses" on public.marketing_expenses for select to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner') or app_private.has_company_role(company_id,'accounting_manager'));
create policy "marketing records expenses" on public.marketing_expenses for insert to authenticated with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "marketing manages campaign results" on public.marketing_campaign_results for all to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "marketing manages feedback" on public.marketing_feedback for all to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "marketing manages competitor notes" on public.marketing_competitor_notes for all to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "marketing manages materials" on public.marketing_materials for all to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));
create policy "marketing manages tasks" on public.marketing_tasks for all to authenticated using(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'marketing_manager') or app_private.has_company_role(company_id,'owner'));

create trigger marketing_campaigns_audit after insert or update or delete on public.marketing_campaigns for each row execute function app_private.log_procurement_change();
create trigger marketing_budget_requests_audit after insert or update or delete on public.marketing_budget_requests for each row execute function app_private.log_procurement_change();
create trigger marketing_expenses_audit after insert on public.marketing_expenses for each row execute function app_private.log_procurement_change();
create trigger marketing_campaign_results_audit after insert or update or delete on public.marketing_campaign_results for each row execute function app_private.log_procurement_change();
create trigger marketing_feedback_audit after insert or update or delete on public.marketing_feedback for each row execute function app_private.log_procurement_change();
create trigger marketing_competitor_notes_audit after insert or update or delete on public.marketing_competitor_notes for each row execute function app_private.log_procurement_change();
create trigger marketing_materials_audit after insert or update or delete on public.marketing_materials for each row execute function app_private.log_procurement_change();
create trigger marketing_tasks_audit after insert or update or delete on public.marketing_tasks for each row execute function app_private.log_procurement_change();

