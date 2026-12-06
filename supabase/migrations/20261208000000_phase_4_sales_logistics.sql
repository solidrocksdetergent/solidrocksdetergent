-- Phase 4: sales, customers, discount approvals, deliveries, returns, and complaints.
alter table public.product_prices add constraint product_prices_id_company_key unique(id,company_id);
alter table public.finished_goods_balances drop column available_quantity;
alter table public.finished_goods_balances add column available_quantity numeric(18,6)
  generated always as (on_hand_quantity-quality_hold_quantity-reserved_quantity) stored;
alter table public.finished_goods_balances drop constraint if exists finished_goods_balances_check;
alter table public.finished_goods_balances add constraint finished_goods_balances_reserved_check
  check (quality_hold_quantity+reserved_quantity <= on_hand_quantity);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  customer_type text not null default 'business' check (customer_type in ('individual','business','distributor','retailer')),
  phone text not null default '',
  email text not null default '',
  address text not null default '',
  credit_limit numeric(18,2) not null default 0 check (credit_limit>=0),
  status text not null default 'active' check (status in ('active','inactive')),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(id,company_id),
  unique(company_id,name)
);

create table public.sales_discount_policies (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  max_discount_percent numeric(7,4) not null default 0 check (max_discount_percent between 0 and 100),
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete cascade,
  unique(company_id,product_id)
);
insert into public.sales_discount_policies(company_id,product_id,max_discount_percent)
select company_id,id,0 from public.products on conflict(company_id,product_id) do nothing;

create table public.sales (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  customer_id uuid not null,
  sales_location_id uuid not null,
  inventory_location_id uuid not null,
  product_price_id uuid not null,
  invoice_number text not null,
  sold_at timestamptz not null default now(),
  quantity numeric(18,6) not null check (quantity>0),
  unit text not null,
  unit_price numeric(18,2) not null check (unit_price>=0),
  gross_amount numeric(18,2) not null check (gross_amount>=0),
  discount_percent numeric(7,4) not null default 0 check(discount_percent between 0 and 100),
  discount_amount numeric(18,2) not null default 0 check(discount_amount>=0),
  net_total numeric(18,2) not null check(net_total>=0),
  discount_reason text not null default '',
  approval_evidence jsonb not null default '{}'::jsonb,
  discount_reviewed_by uuid references auth.users(id) on delete set null,
  discount_reviewed_at timestamptz,
  salesperson_name text not null default '',
  payment_method text not null check(payment_method in ('cash','bank','mobile_money','credit','other')),
  payment_status text not null default 'unpaid' check(payment_status in ('unpaid','partial','paid')),
  paid_amount numeric(18,2) not null default 0 check(paid_amount>=0),
  status text not null default 'posted' check(status in ('pending_discount','posted','rejected','cancelled')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(customer_id,company_id) references public.customers(id,company_id) on delete restrict,
  foreign key(sales_location_id,company_id) references public.locations(id,company_id) on delete restrict,
  foreign key(inventory_location_id,company_id) references public.inventory_locations(id,company_id) on delete restrict,
  foreign key(product_price_id,company_id) references public.product_prices(id,company_id) on delete restrict,
  unique(id,company_id),
  unique(company_id,invoice_number),
  check(discount_amount=round(gross_amount*discount_percent/100,2)),
  check(net_total=gross_amount-discount_amount),
  check(paid_amount<=net_total)
);

create table public.sales_payments (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  sale_id uuid not null,
  amount numeric(18,2) not null check(amount>0),
  payment_method text not null check(payment_method in ('cash','bank','mobile_money','other')),
  reference text not null default '',
  paid_at timestamptz not null default now(),
  recorded_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(sale_id,company_id) references public.sales(id,company_id) on delete restrict
);

create table public.deliveries (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  sale_id uuid not null,
  delivery_number text not null default ('DL-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,10))),
  vehicle text not null default '',
  driver_name text not null default '',
  status text not null default 'pending' check(status in ('pending','in_transit','delivered','failed','returned')),
  dispatched_at timestamptz,
  delivered_at timestamptz,
  proof_of_delivery text not null default '',
  delivery_cost numeric(18,2) not null default 0 check(delivery_cost>=0),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(sale_id,company_id) references public.sales(id,company_id) on delete restrict,
  unique(company_id,delivery_number)
);

create table public.sales_returns (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  sale_id uuid not null,
  customer_id uuid not null,
  quantity numeric(18,6) not null check(quantity>0),
  reason text not null,
  status text not null default 'reported' check(status in ('reported','under_review','accepted','rejected','refunded','exchanged')),
  resolution text not null default '',
  received_back_at timestamptz,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(sale_id,company_id) references public.sales(id,company_id) on delete restrict,
  foreign key(customer_id,company_id) references public.customers(id,company_id) on delete restrict
);

create table public.sales_complaints (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  sale_id uuid,
  customer_id uuid not null,
  category text not null default 'general',
  complaint text not null,
  status text not null default 'open' check(status in ('open','investigating','resolved','closed')),
  resolution text not null default '',
  logged_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  foreign key(product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key(sale_id,company_id) references public.sales(id,company_id) on delete restrict,
  foreign key(customer_id,company_id) references public.customers(id,company_id) on delete restrict
);

create index sales_product_date_idx on public.sales(company_id,product_id,sold_at desc);
create index sales_location_date_idx on public.sales(company_id,sales_location_id,sold_at desc);
create index sales_customer_ar_idx on public.sales(company_id,customer_id,payment_status) where status='posted';
create index deliveries_status_idx on public.deliveries(company_id,status,created_at desc);
create index customer_company_idx on public.customers(company_id,name);

create or replace function app_private.can_sell(p_company_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select app_private.has_company_role(p_company_id,'owner') or app_private.has_company_role(p_company_id,'sales_logistics_manager');
$$;
grant execute on function app_private.can_sell(uuid) to authenticated;

create or replace function public.create_sales_location(p_name text,p_address text,p_product_ids jsonb)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_company_id uuid; v_location_id uuid; v_product_id uuid;
begin
  select up.company_id into v_company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active';
  if v_company_id is null or not app_private.can_sell(v_company_id) then raise exception 'Only Sales or Owner can add sales locations'; end if;
  if nullif(trim(p_name),'') is null or jsonb_typeof(p_product_ids)<>'array' or jsonb_array_length(p_product_ids)=0 then raise exception 'Location name and product assignment are required'; end if;
  insert into public.locations(company_id,name,location_type,address) values(v_company_id,trim(p_name),'sales',coalesce(trim(p_address),'')) returning id into v_location_id;
  for v_product_id in select value::text::uuid from jsonb_array_elements_text(p_product_ids) loop
    if not app_private.can_access_product(v_company_id,v_product_id) then raise exception 'Product is not accessible in this company'; end if;
    insert into public.product_locations(company_id,product_id,location_id,is_active) values(v_company_id,v_product_id,v_location_id,true);
  end loop;
  return v_location_id;
end;
$$;

create or replace function app_private.commit_sale_stock(p_sale_id uuid,p_reserved boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare v_sale public.sales%rowtype; v_balance numeric(18,6);
begin
  select * into v_sale from public.sales where id=p_sale_id for update;
  select available_quantity into v_balance from public.finished_goods_balances where company_id=v_sale.company_id and product_id=v_sale.product_id and inventory_location_id=v_sale.inventory_location_id for update;
  if not found then raise exception 'Finished-goods balance no longer exists'; end if;
  if p_reserved then
    if v_balance<0 then raise exception 'Reserved sale stock has changed'; end if;
    update public.finished_goods_balances set on_hand_quantity=on_hand_quantity-v_sale.quantity,reserved_quantity=reserved_quantity-v_sale.quantity,updated_at=now()
      where company_id=v_sale.company_id and product_id=v_sale.product_id and inventory_location_id=v_sale.inventory_location_id;
  else
    if v_balance<v_sale.quantity then raise exception 'Insufficient finished-goods stock; available % %',v_balance,v_sale.unit; end if;
    update public.finished_goods_balances set on_hand_quantity=on_hand_quantity-v_sale.quantity,updated_at=now()
      where company_id=v_sale.company_id and product_id=v_sale.product_id and inventory_location_id=v_sale.inventory_location_id;
  end if;
  insert into public.finished_goods_movements(company_id,product_id,inventory_location_id,movement_type,direction,quantity,unit_cost,note,created_by)
  values(v_sale.company_id,v_sale.product_id,v_sale.inventory_location_id,'sale','out',v_sale.quantity,
    coalesce((select sum(fgm.quantity*fgm.unit_cost)/nullif(sum(fgm.quantity),0) from public.finished_goods_movements fgm where fgm.company_id=v_sale.company_id and fgm.product_id=v_sale.product_id and fgm.inventory_location_id=v_sale.inventory_location_id and fgm.direction='in' and fgm.movement_type='production_output'),0),
    'Invoice '||v_sale.invoice_number,auth.uid());
  update public.sales set status='posted' where id=p_sale_id;
end;
$$;

create or replace function public.record_sale(
  p_invoice_number text,p_product_id uuid,p_customer_id uuid,p_sales_location_id uuid,p_inventory_location_id uuid,
  p_product_price_id uuid,p_quantity numeric,p_discount_percent numeric,p_discount_reason text,
  p_salesperson_name text,p_payment_method text,p_paid_amount numeric default 0,p_payment_reference text default ''
)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_company_id uuid; v_product public.products%rowtype; v_customer public.customers%rowtype; v_price public.product_prices%rowtype;
  v_sale_id uuid; v_gross numeric(18,2); v_discount numeric(18,2); v_net numeric(18,2); v_max_discount numeric(7,4);
  v_available numeric(18,6); v_recent_qty numeric(18,6); v_recent_revenue numeric(18,2); v_status text; v_balance numeric(18,2);
  v_owner record;
begin
  select up.company_id into v_company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active';
  if v_company_id is null or not app_private.can_sell(v_company_id) then raise exception 'Only Sales or Owner can record sales'; end if;
  if not app_private.can_access_product(v_company_id,p_product_id) then raise exception 'You do not have access to this product'; end if;
  select * into v_product from public.products p where p.id=p_product_id and p.company_id=v_company_id and p.status='active';
  if not found then raise exception 'Sales require an active product'; end if;
  select * into v_customer from public.customers c where c.id=p_customer_id and c.company_id=v_company_id and c.status='active';
  if not found then raise exception 'Choose an active customer'; end if;
  select * into v_price from public.product_prices pp where pp.id=p_product_price_id and pp.company_id=v_company_id and pp.product_id=p_product_id and pp.effective_from<=current_date and (pp.effective_to is null or pp.effective_to>=current_date);
  if not found then raise exception 'Choose a current price from this product price list'; end if;
  if not exists(select 1 from public.product_locations pl where pl.company_id=v_company_id and pl.product_id=p_product_id and pl.location_id=p_sales_location_id and pl.is_active) then raise exception 'Sales location is not assigned to this product'; end if;
  if not exists(select 1 from public.inventory_locations il where il.id=p_inventory_location_id and il.company_id=v_company_id and il.status='active') then raise exception 'Choose an active stock location'; end if;
  if p_quantity is null or p_quantity<=0 or coalesce(p_discount_percent,0)<0 or p_discount_percent>100 then raise exception 'Sale quantity or discount is invalid'; end if;
  if coalesce(p_paid_amount,0)<0 or p_paid_amount>p_quantity*v_price.amount then raise exception 'Paid amount is invalid'; end if;
  if p_payment_method not in ('cash','bank','mobile_money','credit','other') then raise exception 'Choose a valid payment method'; end if;
  if p_payment_method='credit' and coalesce(p_paid_amount,0)>0 then raise exception 'Use the payment method actually received when recording a partial credit sale'; end if;
  if p_discount_percent>0 and nullif(trim(p_discount_reason),'') is null then raise exception 'A reason is required for a discount'; end if;
  select coalesce(max_discount_percent,0) into v_max_discount from public.sales_discount_policies where company_id=v_company_id and product_id=p_product_id;
  v_gross:=round(p_quantity*v_price.amount,2); v_discount:=round(v_gross*coalesce(p_discount_percent,0)/100,2); v_net:=v_gross-v_discount;
  v_status:=case when coalesce(p_discount_percent,0)>coalesce(v_max_discount,0) then 'pending_discount' else 'posted' end;
  if v_status='pending_discount' and coalesce(p_paid_amount,0)>0 then raise exception 'Wait for Owner discount approval before taking payment'; end if;
  select coalesce(sum(s.net_total-s.paid_amount),0) into v_balance from public.sales s where s.company_id=v_company_id and s.customer_id=v_customer.id and s.status='posted' and s.payment_status<>'paid';
  if v_status='posted' and v_balance+v_net-coalesce(p_paid_amount,0)>v_customer.credit_limit then raise exception 'Sale exceeds customer credit limit. Open balance %; credit limit %',v_balance,v_customer.credit_limit; end if;
  select fgb.available_quantity into v_available from public.finished_goods_balances fgb where fgb.company_id=v_company_id and fgb.product_id=p_product_id and fgb.inventory_location_id=p_inventory_location_id for update;
  if not found or v_available<p_quantity then raise exception 'Insufficient finished-goods stock; available % %',coalesce(v_available,0),v_product.base_unit; end if;
  select coalesce(sum(s.quantity),0),coalesce(sum(s.net_total),0) into v_recent_qty,v_recent_revenue from public.sales s where s.company_id=v_company_id and s.product_id=p_product_id and s.sales_location_id=p_sales_location_id and s.status='posted' and s.sold_at>=now()-interval '30 days';
  insert into public.sales(company_id,product_id,customer_id,sales_location_id,inventory_location_id,product_price_id,invoice_number,quantity,unit,unit_price,gross_amount,discount_percent,discount_amount,net_total,discount_reason,approval_evidence,salesperson_name,payment_method,payment_status,paid_amount,status,created_by)
  values(v_company_id,p_product_id,p_customer_id,p_sales_location_id,p_inventory_location_id,v_price.id,trim(p_invoice_number),p_quantity,v_price.unit,v_price.amount,v_gross,coalesce(p_discount_percent,0),v_discount,v_net,coalesce(trim(p_discount_reason),''),
    jsonb_build_object('available_stock',v_available,'unit_price',v_price.amount,'gross_amount',v_gross,'discount_amount',v_discount,'maximum_discount_percent',coalesce(v_max_discount,0),'sales_30d_quantity',v_recent_qty,'sales_30d_revenue',v_recent_revenue,'customer_open_balance',v_balance,'customer_credit_limit',v_customer.credit_limit),
    coalesce(trim(p_salesperson_name),''),p_payment_method,case when p_paid_amount>=v_net then 'paid' when p_paid_amount>0 then 'partial' else 'unpaid' end,coalesce(p_paid_amount,0),v_status,auth.uid()) returning id into v_sale_id;
  if v_status='pending_discount' then
    update public.finished_goods_balances set reserved_quantity=reserved_quantity+p_quantity,updated_at=now() where company_id=v_company_id and product_id=p_product_id and inventory_location_id=p_inventory_location_id;
    for v_owner in select ur.user_id from public.user_roles ur join public.roles r on r.id=ur.role_id where ur.company_id=v_company_id and r.slug='owner' loop
      insert into public.notifications(company_id,recipient_user_id,title,body,category,related_table,related_id)
      values(v_company_id,v_owner.user_id,'Discount approval requested','Invoice '||trim(p_invoice_number)||' requests a '||p_discount_percent||'% discount on '||v_product.name,'sales','sales',v_sale_id);
    end loop;
  else
    perform app_private.commit_sale_stock(v_sale_id,false);
  end if;
  if coalesce(p_paid_amount,0)>0 then
    insert into public.sales_payments(company_id,product_id,sale_id,amount,payment_method,reference,recorded_by)
    values(v_company_id,p_product_id,v_sale_id,p_paid_amount,case when p_payment_method='credit' then 'other' else p_payment_method end,coalesce(trim(p_payment_reference),''),auth.uid());
  end if;
  return jsonb_build_object('sale_id',v_sale_id,'status',v_status,'invoice_number',trim(p_invoice_number),'net_total',v_net);
end;
$$;

create or replace function public.decide_sale_discount(p_sale_id uuid,p_decision text,p_reason text default '')
returns void language plpgsql security definer set search_path = '' as $$
declare v_sale public.sales%rowtype; v_balance numeric(18,2); v_limit numeric(18,2);
begin
  select * into v_sale from public.sales where id=p_sale_id for update;
  if not found or not app_private.has_company_role(v_sale.company_id,'owner') then raise exception 'Only the Owner can decide discount requests'; end if;
  if v_sale.status<>'pending_discount' then raise exception 'This sale is no longer awaiting discount approval'; end if;
  if p_decision not in ('approve','reject') then raise exception 'Choose approve or reject'; end if;
  if p_decision='reject' then
    if nullif(trim(p_reason),'') is null then raise exception 'A reason is required when rejecting a discount'; end if;
    update public.finished_goods_balances set reserved_quantity=reserved_quantity-v_sale.quantity,updated_at=now() where company_id=v_sale.company_id and product_id=v_sale.product_id and inventory_location_id=v_sale.inventory_location_id and reserved_quantity>=v_sale.quantity;
    update public.sales set status='rejected',discount_reviewed_by=auth.uid(),discount_reviewed_at=now(),discount_reason=discount_reason||' | Rejected: '||trim(p_reason) where id=v_sale.id;
    return;
  end if;
  select c.credit_limit into v_limit from public.customers c where c.id=v_sale.customer_id and c.company_id=v_sale.company_id;
  select coalesce(sum(s.net_total-s.paid_amount),0) into v_balance from public.sales s where s.company_id=v_sale.company_id and s.customer_id=v_sale.customer_id and s.status='posted';
  if v_balance+v_sale.net_total>v_limit then raise exception 'Approval would exceed customer credit limit; update payment terms or record payment first'; end if;
  update public.sales set discount_reviewed_by=auth.uid(),discount_reviewed_at=now() where id=v_sale.id;
  perform app_private.commit_sale_stock(v_sale.id,true);
end;
$$;

create or replace function public.record_sale_payment(p_sale_id uuid,p_amount numeric,p_method text,p_reference text default '')
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_sale public.sales%rowtype; v_payment_id uuid;
begin
  select * into v_sale from public.sales where id=p_sale_id for update;
  if not found or not (app_private.can_sell(v_sale.company_id) or app_private.has_company_role(v_sale.company_id,'accounting_manager')) then raise exception 'Only Sales, Accounting, or Owner can record sale payments'; end if;
  if v_sale.status<>'posted' or p_amount is null or p_amount<=0 then raise exception 'Choose a posted sale and a positive payment'; end if;
  if p_method not in ('cash','bank','mobile_money','other') then raise exception 'Choose a valid payment method'; end if;
  if p_amount>v_sale.net_total-v_sale.paid_amount then raise exception 'Payment exceeds the open sale balance'; end if;
  insert into public.sales_payments(company_id,product_id,sale_id,amount,payment_method,reference,recorded_by)
  values(v_sale.company_id,v_sale.product_id,v_sale.id,p_amount,p_method,coalesce(trim(p_reference),''),auth.uid()) returning id into v_payment_id;
  update public.sales set paid_amount=paid_amount+p_amount,payment_status=case when paid_amount+p_amount>=net_total then 'paid' else 'partial' end where id=v_sale.id;
  return v_payment_id;
end;
$$;

create or replace function public.record_sales_return(p_sale_id uuid,p_quantity numeric,p_reason text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_sale public.sales%rowtype; v_return_id uuid; v_returned numeric(18,6);
begin
  select * into v_sale from public.sales where id=p_sale_id for update;
  if not found or not app_private.can_sell(v_sale.company_id) then raise exception 'Only Sales or Owner can record returns'; end if;
  if v_sale.status<>'posted' or p_quantity is null or p_quantity<=0 or nullif(trim(p_reason),'') is null then raise exception 'Return details are invalid'; end if;
  select coalesce(sum(sr.quantity),0) into v_returned from public.sales_returns sr where sr.sale_id=v_sale.id and sr.status not in ('rejected');
  if v_returned+p_quantity>v_sale.quantity then raise exception 'Return quantity exceeds the sale quantity remaining'; end if;
  insert into public.sales_returns(company_id,product_id,sale_id,customer_id,quantity,reason,created_by)
  values(v_sale.company_id,v_sale.product_id,v_sale.id,v_sale.customer_id,p_quantity,trim(p_reason),auth.uid()) returning id into v_return_id;
  return v_return_id;
end;
$$;

create or replace function public.create_sales_delivery(p_sale_id uuid,p_vehicle text,p_driver text,p_delivery_cost numeric,p_notes text default '')
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_sale public.sales%rowtype; v_delivery_id uuid;
begin
  select * into v_sale from public.sales where id=p_sale_id and status='posted';
  if not found or not app_private.can_sell(v_sale.company_id) then raise exception 'Only Sales or Owner can schedule deliveries for posted sales'; end if;
  if coalesce(p_delivery_cost,0)<0 then raise exception 'Delivery cost cannot be negative'; end if;
  insert into public.deliveries(company_id,product_id,sale_id,vehicle,driver_name,delivery_cost,notes,created_by)
  values(v_sale.company_id,v_sale.product_id,v_sale.id,coalesce(trim(p_vehicle),''),coalesce(trim(p_driver),''),coalesce(p_delivery_cost,0),coalesce(trim(p_notes),''),auth.uid()) returning id into v_delivery_id;
  return v_delivery_id;
end;
$$;

revoke all on function public.create_sales_location(text,text,jsonb) from public,anon;
revoke all on function public.record_sale(text,uuid,uuid,uuid,uuid,uuid,numeric,numeric,text,text,text,numeric,text) from public,anon;
revoke all on function public.decide_sale_discount(uuid,text,text) from public,anon;
revoke all on function public.record_sale_payment(uuid,numeric,text,text) from public,anon;
revoke all on function public.record_sales_return(uuid,numeric,text) from public,anon;
revoke all on function public.create_sales_delivery(uuid,text,text,numeric,text) from public,anon;
grant execute on function public.create_sales_location(text,text,jsonb) to authenticated;
grant execute on function public.record_sale(text,uuid,uuid,uuid,uuid,uuid,numeric,numeric,text,text,text,numeric,text) to authenticated;
grant execute on function public.decide_sale_discount(uuid,text,text) to authenticated;
grant execute on function public.record_sale_payment(uuid,numeric,text,text) to authenticated;
grant execute on function public.record_sales_return(uuid,numeric,text) to authenticated;
grant execute on function public.create_sales_delivery(uuid,text,text,numeric,text) to authenticated;

alter table public.customers enable row level security;
alter table public.sales_discount_policies enable row level security;
alter table public.sales enable row level security;
alter table public.sales_payments enable row level security;
alter table public.deliveries enable row level security;
alter table public.sales_returns enable row level security;
alter table public.sales_complaints enable row level security;
grant select,insert,update on public.customers,public.sales_discount_policies,public.sales,public.sales_payments,public.deliveries,public.sales_returns,public.sales_complaints to authenticated;
create policy "sales and accounting read customers" on public.customers for select to authenticated using(app_private.can_sell(company_id) or app_private.has_company_role(company_id,'accounting_manager'));
create policy "sales manages customers" on public.customers for all to authenticated using(app_private.can_sell(company_id)) with check(app_private.can_sell(company_id));
create policy "members read discount policy" on public.sales_discount_policies for select to authenticated using(app_private.can_access_product(company_id,product_id));
create policy "owner manages discount policy" on public.sales_discount_policies for all to authenticated using(app_private.has_company_role(company_id,'owner')) with check(app_private.has_company_role(company_id,'owner'));
create policy "sales and accounting read sales" on public.sales for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_sell(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "sales and accounting read sale payments" on public.sales_payments for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_sell(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "sales and accounting read deliveries" on public.deliveries for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_sell(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "sales manages deliveries" on public.deliveries for update to authenticated using(app_private.can_sell(company_id)) with check(app_private.can_sell(company_id));
create policy "sales and accounting read returns" on public.sales_returns for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_sell(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "sales updates returns" on public.sales_returns for update to authenticated using(app_private.can_sell(company_id)) with check(app_private.can_sell(company_id));
create policy "sales and accounting read complaints" on public.sales_complaints for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_sell(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "sales manages complaints" on public.sales_complaints for all to authenticated using(app_private.can_sell(company_id)) with check(app_private.can_sell(company_id));
create policy "sales users read assigned sale locations" on public.product_locations for select to authenticated using(app_private.can_access_product(company_id,product_id));
create policy "sales and owner read location directory" on public.locations for select to authenticated using(app_private.is_company_member(company_id));

create trigger customers_audit after insert or update or delete on public.customers for each row execute function app_private.log_procurement_change();
create trigger sales_discount_policies_audit after insert or update or delete on public.sales_discount_policies for each row execute function app_private.log_procurement_change();
create trigger sales_audit after insert or update or delete on public.sales for each row execute function app_private.log_procurement_change();
create trigger sales_payments_audit after insert or update or delete on public.sales_payments for each row execute function app_private.log_procurement_change();
create trigger deliveries_audit after insert or update or delete on public.deliveries for each row execute function app_private.log_procurement_change();
create trigger sales_returns_audit after insert or update or delete on public.sales_returns for each row execute function app_private.log_procurement_change();
create trigger sales_complaints_audit after insert or update or delete on public.sales_complaints for each row execute function app_private.log_procurement_change();

