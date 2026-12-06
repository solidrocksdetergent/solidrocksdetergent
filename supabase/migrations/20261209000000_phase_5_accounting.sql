-- Phase 5: product-tagged accounting ledger, budgets, tax tracking and close controls.
create table public.accounting_accounts (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  code text not null,
  name text not null,
  account_type text not null check (account_type in ('asset','liability','equity','revenue','expense')),
  normal_balance text not null check (normal_balance in ('debit','credit')),
  system_key text,
  is_control boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(company_id,code), unique(company_id,system_key), unique(id,company_id)
);

create table public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  entry_date date not null default current_date,
  reference text not null default '',
  description text not null,
  source_type text not null,
  source_id uuid,
  source_event text not null default 'posted',
  currency text not null default 'UGX' check(currency='UGX'),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  unique(company_id,source_type,source_id,source_event), unique(id,company_id)
);

create table public.journal_lines (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  journal_entry_id uuid not null,
  account_id uuid not null,
  product_id uuid,
  department_id uuid,
  description text not null default '',
  debit numeric(18,2) not null default 0 check(debit>=0),
  credit numeric(18,2) not null default 0 check(credit>=0),
  created_at timestamptz not null default now(),
  foreign key(journal_entry_id,company_id) references public.journal_entries(id,company_id) on delete restrict,
  foreign key(account_id,company_id) references public.accounting_accounts(id,company_id) on delete restrict,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  check((debit>0 and credit=0) or (credit>0 and debit=0))
);

create table public.department_budgets (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  department_id uuid not null,
  period_start date not null,
  period_end date not null,
  amount numeric(18,2) not null check(amount>=0),
  currency text not null default 'UGX' check(currency='UGX'),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  check(period_end>=period_start), unique(company_id,department_id,period_start,period_end)
);

create table public.accounting_periods (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  period_start date not null,
  period_end date not null,
  status text not null default 'open' check(status in ('open','closed')),
  closed_at timestamptz,
  closed_by uuid references auth.users(id) on delete set null,
  reopened_at timestamptz,
  reopened_by uuid references auth.users(id) on delete set null,
  reopen_reason text not null default '',
  unique(company_id,period_start), check(period_end>=period_start)
);

create table public.account_reconciliations (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  account_id uuid not null,
  statement_start date not null,
  statement_end date not null,
  opening_balance numeric(18,2) not null,
  closing_balance numeric(18,2) not null,
  status text not null default 'draft' check(status in ('draft','reconciled')),
  created_by uuid references auth.users(id) on delete set null,
  reconciled_by uuid references auth.users(id) on delete set null,
  reconciled_at timestamptz,
  created_at timestamptz not null default now(),
  foreign key(account_id,company_id) references public.accounting_accounts(id,company_id) on delete restrict,
  check(statement_end>=statement_start)
);

create table public.account_reconciliation_items (
  reconciliation_id uuid not null references public.account_reconciliations(id) on delete cascade,
  journal_line_id uuid not null references public.journal_lines(id) on delete restrict,
  company_id uuid not null references public.companies(id) on delete cascade,
  primary key(reconciliation_id,journal_line_id), unique(journal_line_id)
);

create table public.tax_records (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid,
  department_id uuid,
  tax_type text not null check(tax_type in ('vat','paye','nssf','other')),
  period_start date not null,
  period_end date not null,
  due_date date,
  taxable_amount numeric(18,2) not null default 0 check(taxable_amount>=0),
  tax_amount numeric(18,2) not null check(tax_amount>=0),
  status text not null default 'accrued' check(status in ('accrued','filed','paid')),
  reference text not null default '',
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(department_id,company_id) references public.departments(id,company_id) on delete restrict,
  check(period_end>=period_start)
);

create index journal_entries_date_idx on public.journal_entries(company_id,entry_date desc,id);
create index journal_lines_account_idx on public.journal_lines(company_id,account_id,journal_entry_id);
create index journal_lines_product_idx on public.journal_lines(company_id,product_id,journal_entry_id);
create index tax_records_period_idx on public.tax_records(company_id,period_start desc,status);

create or replace function app_private.can_account(p_company_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select app_private.has_company_role(p_company_id,'owner') or app_private.has_company_role(p_company_id,'accounting_manager');
$$;
grant execute on function app_private.can_account(uuid) to authenticated;

-- Company chart of accounts. Product dimensions live on journal lines, so shared
-- control accounts can still support reporting by product and department.
insert into public.accounting_accounts(company_id,code,name,account_type,normal_balance,system_key,is_control)
select c.id,v.code,v.name,v.kind,v.normal,v.key,v.control
from public.companies c
cross join (values
 ('1000','Cash on hand','asset','debit','cash',true),
 ('1010','Bank','asset','debit','bank',true),
 ('1020','Mobile money','asset','debit','mobile_money',true),
 ('1100','Accounts receivable','asset','debit','accounts_receivable',true),
 ('1200','Raw material inventory','asset','debit','raw_material_inventory',true),
 ('1300','Finished goods inventory','asset','debit','finished_goods_inventory',true),
 ('2000','Accounts payable','liability','credit','accounts_payable',true),
 ('2010','Goods received not invoiced','liability','credit','goods_received_not_invoiced',true),
 ('2100','Taxes payable','liability','credit','taxes_payable',true),
 ('3000','Owner equity','equity','credit','owner_equity',true),
 ('4000','Sales revenue','revenue','credit','sales_revenue',false),
 ('4100','Sales returns and allowances','revenue','debit','sales_returns',false),
 ('5000','Cost of goods sold','expense','debit','cost_of_goods_sold',false),
 ('5100','Delivery expense','expense','debit','delivery_expense',false),
 ('5200','Production cost clearing','liability','credit','production_cost_clearing',true),
 ('5300','General operating expense','expense','debit','general_expense',false),
 ('5400','Tax and statutory expense','expense','debit','tax_expense',false)
) as v(code,name,kind,normal,key,control)
on conflict(company_id,code) do nothing;

create or replace function app_private.post_accounting_entry(
  p_company_id uuid,p_source_type text,p_source_id uuid,p_source_event text,p_entry_date date,
  p_reference text,p_description text,p_lines jsonb,p_created_by uuid default null
) returns uuid language plpgsql security definer set search_path = '' as $$
declare v_entry_id uuid; v_debits numeric(18,2); v_credits numeric(18,2); v_line record; v_account uuid;
begin
  select id into v_entry_id from public.journal_entries where company_id=p_company_id and source_type=p_source_type and source_id=p_source_id and source_event=p_source_event;
  if v_entry_id is not null then return v_entry_id; end if;
  if p_entry_date is null or jsonb_typeof(p_lines)<>'array' or jsonb_array_length(p_lines)<2 then raise exception 'Journal entry requires a date and at least two lines'; end if;
  select coalesce(sum((x->>'debit')::numeric),0),coalesce(sum((x->>'credit')::numeric),0) into v_debits,v_credits from jsonb_array_elements(p_lines) x;
  if v_debits<=0 or round(v_debits,2)<>round(v_credits,2) then raise exception 'Journal entry must balance to the cent'; end if;
  if exists(select 1 from public.accounting_periods ap where ap.company_id=p_company_id and ap.status='closed' and p_entry_date between ap.period_start and ap.period_end) then raise exception 'Accounting period is closed'; end if;
  insert into public.journal_entries(company_id,entry_date,reference,description,source_type,source_id,source_event,created_by)
  values(p_company_id,p_entry_date,coalesce(p_reference,''),p_description,p_source_type,p_source_id,p_source_event,p_created_by) returning id into v_entry_id;
  for v_line in select * from jsonb_to_recordset(p_lines) as x(account_key text,product_id uuid,department_id uuid,description text,debit numeric,credit numeric)
  loop
    select id into v_account from public.accounting_accounts where company_id=p_company_id and system_key=v_line.account_key and is_active;
    if v_account is null then raise exception 'Required accounting account % is missing',v_line.account_key; end if;
    if v_line.product_id is not null and not app_private.can_access_product(p_company_id,v_line.product_id) and p_source_type='manual' then raise exception 'Product is not accessible in this company'; end if;
    insert into public.journal_lines(company_id,journal_entry_id,account_id,product_id,department_id,description,debit,credit)
    values(p_company_id,v_entry_id,v_account,v_line.product_id,v_line.department_id,coalesce(v_line.description,''),coalesce(v_line.debit,0),coalesce(v_line.credit,0));
  end loop;
  return v_entry_id;
end $$;
revoke all on function app_private.post_accounting_entry(uuid,text,uuid,text,date,text,text,jsonb,uuid) from public,anon,authenticated;

-- Sales establish receivables and revenue; each receipt settles receivables.
create or replace function app_private.account_sales_posting() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.status='posted' and (tg_op='INSERT' or old.status is distinct from new.status) and new.net_total>0 then
    perform app_private.post_accounting_entry(new.company_id,'sale',new.id,'sale',new.sold_at::date,new.invoice_number,'Sale revenue - '||new.invoice_number,
      jsonb_build_array(jsonb_build_object('account_key','accounts_receivable','product_id',new.product_id,'debit',new.net_total,'credit',0,'description','Customer receivable'),jsonb_build_object('account_key','sales_revenue','product_id',new.product_id,'debit',0,'credit',new.net_total,'description','Net sales revenue')),new.created_by);
  end if;
  return new;
end $$;
create trigger accounting_sales_posting after insert or update of status on public.sales for each row execute function app_private.account_sales_posting();

create or replace function app_private.account_sale_payment() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_sale public.sales%rowtype; v_cash_key text;
begin
  select * into v_sale from public.sales where id=new.sale_id;
  v_cash_key:=case new.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
  perform app_private.post_accounting_entry(new.company_id,'sale_payment',new.id,'payment',new.paid_at::date,coalesce(new.payment_reference,''),'Customer payment for sale',
    jsonb_build_array(jsonb_build_object('account_key',v_cash_key,'product_id',new.product_id,'debit',new.amount,'credit',0,'description','Customer payment received'),jsonb_build_object('account_key','accounts_receivable','product_id',new.product_id,'debit',0,'credit',new.amount,'description','Receivable settled')),new.recorded_by);
  return new;
end $$;
create trigger accounting_sale_payment after insert on public.sales_payments for each row execute function app_private.account_sale_payment();

-- Raw-material receipts debit inventory and credit GRNI at their actual receipt cost.
create or replace function app_private.account_inventory_receipt() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.movement_type='purchase_receipt' and round(new.quantity*new.unit_cost,2)>0 then
    perform app_private.post_accounting_entry(new.company_id,'inventory_receipt',new.id,'receipt',new.created_at::date,'GRN-'||new.goods_receipt_item_id::text,'Raw material receipt',
      jsonb_build_array(jsonb_build_object('account_key','raw_material_inventory','product_id',new.product_id,'debit',round(new.quantity*new.unit_cost,2),'credit',0,'description','Material inventory received'),jsonb_build_object('account_key','goods_received_not_invoiced','product_id',new.product_id,'debit',0,'credit',round(new.quantity*new.unit_cost,2),'description','Receipt pending supplier invoice')),new.created_by);
  end if;
  return new;
end $$;
create trigger accounting_inventory_receipt after insert on public.inventory_movements for each row execute function app_private.account_inventory_receipt();

create or replace function app_private.account_finished_goods_sale() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_cost numeric(18,2);
begin
  if new.movement_type='sale' and new.direction='out' then
    v_cost:=round(new.quantity*new.unit_cost,2);
    if v_cost>0 then
      perform app_private.post_accounting_entry(new.company_id,'finished_goods_movement',new.id,'sale_cost',new.created_at::date,new.note,'Cost of goods sold',
        jsonb_build_array(jsonb_build_object('account_key','cost_of_goods_sold','product_id',new.product_id,'debit',v_cost,'credit',0,'description','Cost of sold finished goods'),jsonb_build_object('account_key','finished_goods_inventory','product_id',new.product_id,'debit',0,'credit',v_cost,'description','Finished goods relieved')),new.created_by);
    end if;
  end if;
  return new;
end $$;
create trigger accounting_finished_goods_sale after insert on public.finished_goods_movements for each row execute function app_private.account_finished_goods_sale();

create or replace function app_private.account_receipt_transport() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_delta numeric(18,2);
begin
  v_delta:=new.transport_cost-coalesce(old.transport_cost,0);
  if v_delta<>0 then
    perform app_private.post_accounting_entry(new.company_id,'purchase_order',new.id,'transport:'||new.transport_cost::text,new.ordered_at::date,'PO-'||new.po_number,'Inbound transport cost',
      case when v_delta>0 then jsonb_build_array(jsonb_build_object('account_key','raw_material_inventory','product_id',new.product_id,'debit',v_delta,'credit',0,'description','Transport cost capitalized'),jsonb_build_object('account_key','goods_received_not_invoiced','product_id',new.product_id,'debit',0,'credit',v_delta,'description','Transport accrued'))
      else jsonb_build_array(jsonb_build_object('account_key','goods_received_not_invoiced','product_id',new.product_id,'debit',abs(v_delta),'credit',0,'description','Transport accrual reversed'),jsonb_build_object('account_key','raw_material_inventory','product_id',new.product_id,'debit',0,'credit',abs(v_delta),'description','Transport cost adjustment')) end,new.created_by);
  end if;
  return new;
end $$;
create trigger accounting_receipt_transport after update of transport_cost on public.purchase_orders for each row execute function app_private.account_receipt_transport();

create or replace function app_private.account_supplier_invoice() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform app_private.post_accounting_entry(new.company_id,'supplier_invoice',new.id,'invoice',new.invoice_date,new.invoice_number,'Supplier invoice '||new.invoice_number,
    jsonb_build_array(jsonb_build_object('account_key','goods_received_not_invoiced','product_id',new.product_id,'debit',new.amount,'credit',0,'description','Receipt cost invoiced'),jsonb_build_object('account_key','accounts_payable','product_id',new.product_id,'debit',0,'credit',new.amount,'description','Supplier payable')),new.created_by);
  return new;
end $$;
create trigger accounting_supplier_invoice after insert on public.supplier_invoices for each row execute function app_private.account_supplier_invoice();

create or replace function app_private.account_supplier_payment() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_invoice public.supplier_invoices%rowtype; v_cash_key text;
begin
  select * into v_invoice from public.supplier_invoices where id=new.supplier_invoice_id;
  v_cash_key:=case new.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
  perform app_private.post_accounting_entry(new.company_id,'supplier_payment',new.id,'payment',new.paid_at::date,new.payment_reference,'Supplier payment',
    jsonb_build_array(jsonb_build_object('account_key','accounts_payable','product_id',new.product_id,'debit',new.amount,'credit',0,'description','Supplier payable settled'),jsonb_build_object('account_key',v_cash_key,'product_id',new.product_id,'debit',0,'credit',new.amount,'description','Payment disbursed')),new.created_by);
  return new;
end $$;
create trigger accounting_supplier_payment after insert on public.supplier_payments for each row execute function app_private.account_supplier_payment();

create or replace function app_private.account_production_batch() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_conversion numeric(18,2);
begin
  if new.status='posted' and new.total_cost>0 then
    v_conversion:=greatest(0,new.total_cost-new.material_cost);
    perform app_private.post_accounting_entry(new.company_id,'production_batch',new.id,'batch',new.produced_at::date,new.batch_number,'Production batch cost - '||new.batch_number,
      jsonb_build_array(jsonb_build_object('account_key','finished_goods_inventory','product_id',new.product_id,'debit',new.total_cost,'credit',0,'description','Finished goods produced'),jsonb_build_object('account_key','raw_material_inventory','product_id',new.product_id,'debit',0,'credit',new.material_cost,'description','Materials consumed'))
        ||case when v_conversion>0 then jsonb_build_array(jsonb_build_object('account_key','production_cost_clearing','product_id',new.product_id,'debit',0,'credit',v_conversion,'description','Labor and conversion costs applied')) else '[]'::jsonb end,new.created_by);
  end if;
  return new;
end $$;
create trigger accounting_production_batch after insert on public.production_batches for each row execute function app_private.account_production_batch();

create or replace function app_private.account_delivery_cost() returns trigger language plpgsql security definer set search_path = '' as $$
declare v_delta numeric(18,2);
begin
  v_delta:=new.delivery_cost-coalesce(old.delivery_cost,0);
  if v_delta<>0 then
    perform app_private.post_accounting_entry(new.company_id,'delivery',new.id,'cost:'||new.delivery_cost::text,coalesce(new.dispatched_at::date,current_date),new.delivery_number,'Delivery cost - '||new.delivery_number,
      case when v_delta>0 then jsonb_build_array(jsonb_build_object('account_key','delivery_expense','product_id',new.product_id,'debit',v_delta,'credit',0,'description','Delivery expense'),jsonb_build_object('account_key','cash','product_id',new.product_id,'debit',0,'credit',v_delta,'description','Delivery cost paid'))
      else jsonb_build_array(jsonb_build_object('account_key','cash','product_id',new.product_id,'debit',abs(v_delta),'credit',0,'description','Delivery cost adjustment'),jsonb_build_object('account_key','delivery_expense','product_id',new.product_id,'debit',0,'credit',abs(v_delta),'description','Delivery expense reversed')) end,new.created_by);
  end if;
  return new;
end $$;
create trigger accounting_delivery_cost after insert or update on public.deliveries for each row execute function app_private.account_delivery_cost();

-- Journal records are append-only. Corrections are posted as a new journal.
create or replace function app_private.reject_journal_mutation() returns trigger language plpgsql set search_path = '' as $$
begin raise exception 'Posted accounting entries are immutable; post a correcting journal'; end $$;
create trigger journal_entries_immutable before update or delete on public.journal_entries for each row execute function app_private.reject_journal_mutation();
create trigger journal_lines_immutable before update or delete on public.journal_lines for each row execute function app_private.reject_journal_mutation();

create or replace function public.post_manual_journal(p_entry_date date,p_reference text,p_description text,p_lines jsonb)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_entry_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_account(v_company_id) then raise exception 'Accounting Manager or Owner access is required'; end if;
  if nullif(trim(p_description),'') is null then raise exception 'Journal description is required'; end if;
  v_entry_id:=app_private.post_accounting_entry(v_company_id,'manual',gen_random_uuid(),'posted',p_entry_date,coalesce(trim(p_reference),''),trim(p_description),p_lines,auth.uid());
  return v_entry_id;
end $$;
revoke all on function public.post_manual_journal(date,text,text,jsonb) from public,anon;
grant execute on function public.post_manual_journal(date,text,text,jsonb) to authenticated;

create or replace function public.close_accounting_period(p_period_start date,p_period_end date)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_period_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_account(v_company_id) then raise exception 'Accounting Manager or Owner access is required'; end if;
  if p_period_start>p_period_end or date_trunc('month',p_period_start)::date<>p_period_start or p_period_end<>((p_period_start+interval '1 month - 1 day')::date) then raise exception 'Close a complete calendar month'; end if;
  insert into public.accounting_periods(company_id,period_start,period_end,status,closed_at,closed_by)
  values(v_company_id,p_period_start,p_period_end,'closed',now(),auth.uid())
  on conflict(company_id,period_start) do update set status='closed',closed_at=now(),closed_by=auth.uid(),reopened_at=null,reopened_by=null returning id into v_period_id;
  return v_period_id;
end $$;
revoke all on function public.close_accounting_period(date,date) from public,anon;
grant execute on function public.close_accounting_period(date,date) to authenticated;

create or replace function public.reopen_accounting_period(p_period_id uuid,p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid;
begin
  select company_id into v_company_id from public.accounting_periods where id=p_period_id;
  if v_company_id is null or not app_private.has_company_role(v_company_id,'owner') then raise exception 'Only the Owner can reopen a closed period'; end if;
  if nullif(trim(p_reason),'') is null then raise exception 'A reason is required to reopen a period'; end if;
  update public.accounting_periods set status='open',reopened_at=now(),reopened_by=auth.uid(),reopen_reason=trim(p_reason) where id=p_period_id and status='closed';
end $$;
revoke all on function public.reopen_accounting_period(uuid,text) from public,anon;
grant execute on function public.reopen_accounting_period(uuid,text) to authenticated;

create or replace function public.save_department_budget(p_department_id uuid,p_period_start date,p_period_end date,p_amount numeric,p_notes text default '')
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_account(v_company_id) then raise exception 'Accounting Manager or Owner access is required'; end if;
  if p_amount<0 or p_period_end<p_period_start then raise exception 'Budget amount or period is invalid'; end if;
  insert into public.department_budgets(company_id,department_id,period_start,period_end,amount,notes,created_by)
  values(v_company_id,p_department_id,p_period_start,p_period_end,p_amount,coalesce(p_notes,''),auth.uid())
  on conflict(company_id,department_id,period_start,period_end) do update set amount=excluded.amount,notes=excluded.notes returning id into v_id;
  return v_id;
end $$;
revoke all on function public.save_department_budget(uuid,date,date,numeric,text) from public,anon;
grant execute on function public.save_department_budget(uuid,date,date,numeric,text) to authenticated;

create or replace function public.save_account_reconciliation(p_account_id uuid,p_start date,p_end date,p_opening numeric,p_closing numeric,p_line_ids uuid[])
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_reconciliation_id uuid; v_sum numeric(18,2); v_account record;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_account(v_company_id) then raise exception 'Accounting Manager or Owner access is required'; end if;
  select * into v_account from public.accounting_accounts where id=p_account_id and company_id=v_company_id and system_key in ('cash','bank','mobile_money');
  if not found then raise exception 'Choose a cash, bank, or mobile money account'; end if;
  if p_end<p_start or p_line_ids is null then raise exception 'Statement dates and matched transactions are required'; end if;
  select coalesce(sum(jl.debit-jl.credit),0) into v_sum from public.journal_lines jl join public.journal_entries je on je.id=jl.journal_entry_id and je.company_id=jl.company_id
    where jl.id=any(p_line_ids) and jl.company_id=v_company_id and jl.account_id=p_account_id and je.entry_date between p_start and p_end;
  if round(v_sum,2)<>round(p_closing-p_opening,2) then raise exception 'Matched ledger movement % does not equal statement movement %',v_sum,p_closing-p_opening; end if;
  insert into public.account_reconciliations(company_id,account_id,statement_start,statement_end,opening_balance,closing_balance,status,created_by,reconciled_by,reconciled_at)
  values(v_company_id,p_account_id,p_start,p_end,p_opening,p_closing,'reconciled',auth.uid(),auth.uid(),now()) returning id into v_reconciliation_id;
  insert into public.account_reconciliation_items(reconciliation_id,journal_line_id,company_id)
  select v_reconciliation_id,unnest(p_line_ids),v_company_id;
  return v_reconciliation_id;
end $$;
revoke all on function public.save_account_reconciliation(uuid,date,date,numeric,numeric,uuid[]) from public,anon;
grant execute on function public.save_account_reconciliation(uuid,date,date,numeric,numeric,uuid[]) to authenticated;

create or replace function public.save_tax_record(p_product_id uuid,p_department_id uuid,p_tax_type text,p_start date,p_end date,p_due date,p_taxable numeric,p_amount numeric,p_status text,p_reference text,p_notes text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_account(v_company_id) then raise exception 'Accounting Manager or Owner access is required'; end if;
  insert into public.tax_records(company_id,product_id,department_id,tax_type,period_start,period_end,due_date,taxable_amount,tax_amount,status,reference,notes,created_by)
  values(v_company_id,p_product_id,p_department_id,p_tax_type,p_start,p_end,p_due,p_taxable,p_amount,p_status,coalesce(p_reference,''),coalesce(p_notes,''),auth.uid()) returning id into v_id;
  return v_id;
end $$;
revoke all on function public.save_tax_record(uuid,uuid,text,date,date,date,numeric,numeric,text,text,text) from public,anon;
grant execute on function public.save_tax_record(uuid,uuid,text,date,date,date,numeric,numeric,text,text,text) to authenticated;

create or replace function public.update_tax_record_status(p_tax_id uuid,p_status text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid;
begin
  select company_id into v_company_id from public.user_profiles where user_id=auth.uid() and status='active';
  if v_company_id is null or not app_private.can_account(v_company_id) then raise exception 'Accounting Manager or Owner access is required'; end if;
  if p_status not in ('accrued','filed','paid') then raise exception 'Invalid tax record status'; end if;
  update public.tax_records set status=p_status where id=p_tax_id and company_id=v_company_id;
end $$;
revoke all on function public.update_tax_record_status(uuid,text) from public,anon;
grant execute on function public.update_tax_record_status(uuid,text) to authenticated;

alter table public.accounting_accounts enable row level security;
alter table public.journal_entries enable row level security;
alter table public.journal_lines enable row level security;
alter table public.department_budgets enable row level security;
alter table public.accounting_periods enable row level security;
alter table public.account_reconciliations enable row level security;
alter table public.account_reconciliation_items enable row level security;
alter table public.tax_records enable row level security;
grant select on public.accounting_accounts,public.journal_entries,public.journal_lines,public.department_budgets,public.accounting_periods,public.account_reconciliations,public.account_reconciliation_items,public.tax_records to authenticated;
grant select on public.product_budgets,public.departments,public.products,public.sales,public.sales_payments,public.supplier_invoices,public.supplier_payments,public.purchase_orders,public.purchase_order_items,public.goods_receipts,public.goods_receipt_items,public.inventory_movements,public.production_batches,public.deliveries to authenticated;
create policy "accounting reads accounts" on public.accounting_accounts for select to authenticated using(app_private.can_account(company_id));
create policy "accounting reads journal entries" on public.journal_entries for select to authenticated using(app_private.can_account(company_id));
create policy "accounting reads journal lines" on public.journal_lines for select to authenticated using(app_private.can_account(company_id));
create policy "accounting manages department budgets" on public.department_budgets for all to authenticated using(app_private.can_account(company_id)) with check(app_private.can_account(company_id));
create policy "accounting reads periods" on public.accounting_periods for select to authenticated using(app_private.can_account(company_id));
create policy "accounting reads reconciliations" on public.account_reconciliations for select to authenticated using(app_private.can_account(company_id));
create policy "accounting reads reconciliation items" on public.account_reconciliation_items for select to authenticated using(app_private.can_account(company_id));
create policy "accounting reads taxes" on public.tax_records for select to authenticated using(app_private.can_account(company_id));
create policy "accounting can record taxes" on public.tax_records for insert to authenticated with check(app_private.can_account(company_id));
create policy "accounting reads product budgets" on public.product_budgets for select to authenticated using(app_private.can_account(company_id));
create policy "accounting manages product budgets" on public.product_budgets for all to authenticated using(app_private.can_account(company_id)) with check(app_private.can_account(company_id));

create trigger department_budgets_audit after insert or update or delete on public.department_budgets for each row execute function app_private.log_procurement_change();
create trigger accounting_periods_audit after insert or update or delete on public.accounting_periods for each row execute function app_private.log_procurement_change();
create trigger tax_records_audit after insert or update or delete on public.tax_records for each row execute function app_private.log_procurement_change();

-- Idempotent source backfill, including records entered before this phase.
create or replace function app_private.backfill_accounting_sources()
returns void language plpgsql security definer set search_path = '' as $$
declare r record; v_account_key text; v_amount numeric(18,2);
begin
  for r in select * from public.sales where status='posted' and net_total>0 loop
    perform app_private.post_accounting_entry(r.company_id,'sale',r.id,'sale',r.sold_at::date,r.invoice_number,'Sale revenue - '||r.invoice_number,
      jsonb_build_array(jsonb_build_object('account_key','accounts_receivable','product_id',r.product_id,'debit',r.net_total,'credit',0,'description','Customer receivable'),jsonb_build_object('account_key','sales_revenue','product_id',r.product_id,'debit',0,'credit',r.net_total,'description','Net sales revenue')),r.created_by);
  end loop;
  for r in select * from public.sales_payments loop
    v_account_key:=case r.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
    perform app_private.post_accounting_entry(r.company_id,'sale_payment',r.id,'payment',r.paid_at::date,r.payment_reference,'Customer payment for sale',
      jsonb_build_array(jsonb_build_object('account_key',v_account_key,'product_id',r.product_id,'debit',r.amount,'credit',0,'description','Customer payment received'),jsonb_build_object('account_key','accounts_receivable','product_id',r.product_id,'debit',0,'credit',r.amount,'description','Receivable settled')),r.recorded_by);
  end loop;
  for r in select * from public.inventory_movements where movement_type='purchase_receipt' and round(quantity*unit_cost,2)>0 loop
    perform app_private.post_accounting_entry(r.company_id,'inventory_receipt',r.id,'receipt',r.created_at::date,'GRN-'||r.goods_receipt_item_id::text,'Raw material receipt',
      jsonb_build_array(jsonb_build_object('account_key','raw_material_inventory','product_id',r.product_id,'debit',round(r.quantity*r.unit_cost,2),'credit',0,'description','Material inventory received'),jsonb_build_object('account_key','goods_received_not_invoiced','product_id',r.product_id,'debit',0,'credit',round(r.quantity*r.unit_cost,2),'description','Receipt pending supplier invoice')),r.created_by);
  end loop;
  for r in select * from public.supplier_invoices where amount>0 loop
    perform app_private.post_accounting_entry(r.company_id,'supplier_invoice',r.id,'invoice',r.invoice_date,r.invoice_number,'Supplier invoice '||r.invoice_number,
      jsonb_build_array(jsonb_build_object('account_key','goods_received_not_invoiced','product_id',r.product_id,'debit',r.amount,'credit',0,'description','Receipt cost invoiced'),jsonb_build_object('account_key','accounts_payable','product_id',r.product_id,'debit',0,'credit',r.amount,'description','Supplier payable')),r.created_by);
  end loop;
  for r in select * from public.supplier_payments loop
    v_account_key:=case r.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
    perform app_private.post_accounting_entry(r.company_id,'supplier_payment',r.id,'payment',r.paid_at::date,r.payment_reference,'Supplier payment',
      jsonb_build_array(jsonb_build_object('account_key','accounts_payable','product_id',r.product_id,'debit',r.amount,'credit',0,'description','Supplier payable settled'),jsonb_build_object('account_key',v_account_key,'product_id',r.product_id,'debit',0,'credit',r.amount,'description','Payment disbursed')),r.created_by);
  end loop;
  for r in select * from public.production_batches where status='posted' and total_cost>0 loop
    perform app_private.post_accounting_entry(r.company_id,'production_batch',r.id,'batch',r.produced_at::date,r.batch_number,'Production batch cost - '||r.batch_number,
      jsonb_build_array(jsonb_build_object('account_key','finished_goods_inventory','product_id',r.product_id,'debit',r.total_cost,'credit',0,'description','Finished goods produced'),jsonb_build_object('account_key','raw_material_inventory','product_id',r.product_id,'debit',0,'credit',r.material_cost,'description','Materials consumed'))
        ||case when r.total_cost>r.material_cost then jsonb_build_array(jsonb_build_object('account_key','production_cost_clearing','product_id',r.product_id,'debit',0,'credit',r.total_cost-r.material_cost,'description','Labor and conversion costs applied')) else '[]'::jsonb end,r.created_by);
  end loop;
  for r in select * from public.finished_goods_movements where movement_type='sale' and direction='out' and round(quantity*unit_cost,2)>0 loop
    v_amount:=round(r.quantity*r.unit_cost,2);
    perform app_private.post_accounting_entry(r.company_id,'finished_goods_movement',r.id,'sale_cost',r.created_at::date,r.note,'Cost of goods sold',
      jsonb_build_array(jsonb_build_object('account_key','cost_of_goods_sold','product_id',r.product_id,'debit',v_amount,'credit',0,'description','Cost of sold finished goods'),jsonb_build_object('account_key','finished_goods_inventory','product_id',r.product_id,'debit',0,'credit',v_amount,'description','Finished goods relieved')),r.created_by);
  end loop;
  for r in select * from public.deliveries where delivery_cost>0 loop
    perform app_private.post_accounting_entry(r.company_id,'delivery',r.id,'cost:'||r.delivery_cost::text,coalesce(r.dispatched_at::date,current_date),r.delivery_number,'Delivery cost - '||r.delivery_number,
      jsonb_build_array(jsonb_build_object('account_key','delivery_expense','product_id',r.product_id,'debit',r.delivery_cost,'credit',0,'description','Delivery expense'),jsonb_build_object('account_key','cash','product_id',r.product_id,'debit',0,'credit',r.delivery_cost,'description','Delivery cost paid')),r.created_by);
  end loop;
end $$;
revoke all on function app_private.backfill_accounting_sources() from public,anon,authenticated;
select app_private.backfill_accounting_sources();

