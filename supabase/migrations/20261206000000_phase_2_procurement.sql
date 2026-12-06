-- Phase 2: procurement, raw-material inventory, and receiving.

create table public.inventory_locations (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  location_type text not null default 'warehouse',
  status text not null default 'active' check (status in ('active', 'inactive')),
  created_at timestamptz not null default now(),
  unique (id, company_id),
  unique (company_id, name)
);

create table public.item_products (
  company_id uuid not null references public.companies(id) on delete cascade,
  item_id uuid not null,
  product_id uuid not null,
  allocation_percent numeric(7, 4) not null default 100 check (allocation_percent > 0 and allocation_percent <= 100),
  created_at timestamptz not null default now(),
  primary key (item_id, product_id),
  foreign key (item_id, company_id) references public.items(id, company_id) on delete cascade,
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade
);

create table public.inventory_balances (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  item_id uuid not null,
  inventory_location_id uuid not null,
  on_hand_quantity numeric(18, 6) not null default 0 check (on_hand_quantity >= 0),
  reserved_quantity numeric(18, 6) not null default 0 check (reserved_quantity >= 0),
  reorder_level numeric(18, 6) not null default 0 check (reorder_level >= 0),
  reorder_quantity numeric(18, 6) not null default 0 check (reorder_quantity >= 0),
  updated_at timestamptz not null default now(),
  foreign key (item_id, company_id) references public.items(id, company_id) on delete cascade,
  foreign key (inventory_location_id, company_id) references public.inventory_locations(id, company_id) on delete cascade,
  unique (company_id, item_id, inventory_location_id)
);

create table public.inventory_product_balances (
  company_id uuid not null references public.companies(id) on delete cascade,
  item_id uuid not null,
  inventory_location_id uuid not null,
  product_id uuid not null,
  on_hand_quantity numeric(18, 6) not null default 0 check (on_hand_quantity >= 0),
  updated_at timestamptz not null default now(),
  primary key (company_id, item_id, inventory_location_id, product_id),
  foreign key (item_id, company_id) references public.items(id, company_id) on delete cascade,
  foreign key (inventory_location_id, company_id) references public.inventory_locations(id, company_id) on delete cascade,
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade
);

create table public.suppliers (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  contact_name text not null default '',
  email text not null default '',
  phone text not null default '',
  address text not null default '',
  payment_terms text not null default '',
  rating numeric(3, 2) check (rating is null or rating between 0 and 5),
  status text not null default 'active' check (status in ('active', 'inactive')),
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, company_id),
  unique (company_id, name)
);

create table public.supplier_item_prices (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  supplier_id uuid not null,
  item_id uuid not null,
  unit text not null,
  unit_price numeric(18, 2) not null check (unit_price >= 0),
  currency text not null default 'UGX' check (currency = 'UGX'),
  effective_from date not null default current_date,
  effective_to date,
  source_reference text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (supplier_id, company_id) references public.suppliers(id, company_id) on delete cascade,
  foreign key (item_id, company_id) references public.items(id, company_id) on delete cascade,
  check (effective_to is null or effective_to >= effective_from)
);

create table public.requisitions (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  requisition_number text not null default ('REQ-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10))),
  department_id uuid not null,
  requested_by uuid not null references auth.users(id) on delete restrict,
  status text not null default 'submitted' check (status in ('submitted', 'info_requested', 'rejected', 'approved')),
  justification text not null default '',
  need_by date,
  supplier_id uuid,
  review_reason text not null default '',
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (department_id, company_id) references public.departments(id, company_id) on delete restrict,
  foreign key (supplier_id, company_id) references public.suppliers(id, company_id) on delete restrict,
  unique (id, company_id),
  unique (company_id, requisition_number)
);

create table public.requisition_items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  requisition_id uuid not null,
  product_id uuid not null,
  item_id uuid not null,
  quantity numeric(18, 6) not null check (quantity > 0),
  unit text not null,
  estimated_unit_cost numeric(18, 2) check (estimated_unit_cost is null or estimated_unit_cost >= 0),
  created_at timestamptz not null default now(),
  foreign key (requisition_id, company_id) references public.requisitions(id, company_id) on delete cascade,
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (item_id, company_id) references public.items(id, company_id) on delete restrict
);

create table public.purchase_orders (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  requisition_id uuid not null,
  supplier_id uuid not null,
  inventory_location_id uuid not null,
  po_number text not null default ('PO-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10))),
  status text not null default 'ordered' check (status in ('ordered', 'partially_received', 'received', 'cancelled')),
  currency text not null default 'UGX' check (currency = 'UGX'),
  subtotal numeric(18, 2) not null default 0 check (subtotal >= 0),
  transport_cost numeric(18, 2) not null default 0 check (transport_cost >= 0),
  total numeric(18, 2) not null default 0 check (total >= 0),
  ordered_at timestamptz not null default now(),
  expected_at date,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (requisition_id, company_id) references public.requisitions(id, company_id) on delete restrict,
  foreign key (supplier_id, company_id) references public.suppliers(id, company_id) on delete restrict,
  foreign key (inventory_location_id, company_id) references public.inventory_locations(id, company_id) on delete restrict,
  unique (requisition_id),
  unique (company_id, po_number),
  unique (id, company_id)
);

create table public.purchase_order_items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  purchase_order_id uuid not null,
  product_id uuid not null,
  item_id uuid not null,
  quantity numeric(18, 6) not null check (quantity > 0),
  unit text not null,
  unit_price numeric(18, 2) not null check (unit_price >= 0),
  line_total numeric(18, 2) not null check (line_total >= 0),
  foreign key (purchase_order_id, company_id) references public.purchase_orders(id, company_id) on delete cascade,
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (item_id, company_id) references public.items(id, company_id) on delete restrict,
  unique (id, company_id)
);

create table public.goods_receipts (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  purchase_order_id uuid not null,
  inventory_location_id uuid not null,
  receipt_number text not null default ('GR-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10))),
  is_final boolean not null default true,
  transport_cost numeric(18, 2) not null default 0 check (transport_cost >= 0),
  notes text not null default '',
  received_by uuid not null references auth.users(id) on delete restrict,
  received_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (purchase_order_id, company_id) references public.purchase_orders(id, company_id) on delete restrict,
  foreign key (inventory_location_id, company_id) references public.inventory_locations(id, company_id) on delete restrict,
  unique (id, company_id),
  unique (company_id, receipt_number)
);

create table public.goods_receipt_items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  goods_receipt_id uuid not null,
  purchase_order_item_id uuid not null,
  item_id uuid not null,
  quantity_received numeric(18, 6) not null default 0 check (quantity_received >= 0),
  quantity_damaged numeric(18, 6) not null default 0 check (quantity_damaged >= 0),
  shortage_quantity numeric(18, 6) not null default 0 check (shortage_quantity >= 0),
  quantity_accepted numeric(18, 6) generated always as (quantity_received - quantity_damaged) stored,
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (goods_receipt_id, company_id) references public.goods_receipts(id, company_id) on delete cascade,
  foreign key (purchase_order_item_id, company_id) references public.purchase_order_items(id, company_id) on delete restrict,
  foreign key (item_id, company_id) references public.items(id, company_id) on delete restrict,
  check (quantity_damaged <= quantity_received),
  unique (id, company_id)
);

create table public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  item_id uuid not null,
  inventory_location_id uuid not null,
  goods_receipt_item_id uuid not null,
  movement_type text not null default 'purchase_receipt' check (movement_type in ('purchase_receipt', 'adjustment', 'waste', 'production_use', 'return')),
  direction text not null default 'in' check (direction in ('in', 'out')),
  quantity numeric(18, 6) not null check (quantity > 0),
  unit_cost numeric(18, 2) not null default 0 check (unit_cost >= 0),
  note text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (item_id, company_id) references public.items(id, company_id) on delete restrict,
  foreign key (inventory_location_id, company_id) references public.inventory_locations(id, company_id) on delete restrict,
  foreign key (goods_receipt_item_id, company_id) references public.goods_receipt_items(id, company_id) on delete restrict,
  unique (goods_receipt_item_id, product_id)
);

create table public.supplier_invoices (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  purchase_order_id uuid not null,
  supplier_id uuid not null,
  invoice_number text not null,
  invoice_date date not null default current_date,
  due_date date,
  amount numeric(18, 2) not null check (amount >= 0),
  currency text not null default 'UGX' check (currency = 'UGX'),
  status text not null default 'open' check (status in ('open', 'partial', 'paid', 'void')),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (purchase_order_id, company_id) references public.purchase_orders(id, company_id) on delete restrict,
  foreign key (supplier_id, company_id) references public.suppliers(id, company_id) on delete restrict,
  unique (company_id, supplier_id, invoice_number)
);

create table public.supplier_payments (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  supplier_invoice_id uuid not null,
  amount numeric(18, 2) not null check (amount > 0),
  currency text not null default 'UGX' check (currency = 'UGX'),
  payment_method text not null check (payment_method in ('cash', 'bank', 'mobile_money', 'other')),
  payment_reference text not null default '',
  paid_at timestamptz not null default now(),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete restrict,
  foreign key (supplier_invoice_id) references public.supplier_invoices(id) on delete restrict
);

create index item_products_product_idx on public.item_products(company_id, product_id);
create index inventory_balances_item_idx on public.inventory_balances(company_id, item_id);
create index inventory_product_balances_product_idx on public.inventory_product_balances(company_id, product_id, item_id);
create index supplier_prices_lookup_idx on public.supplier_item_prices(company_id, supplier_id, item_id, effective_from desc);
create index requisitions_queue_idx on public.requisitions(company_id, status, created_at desc);
create index requisitions_product_idx on public.requisitions(company_id, product_id, created_at desc);
create index purchase_orders_status_idx on public.purchase_orders(company_id, status, ordered_at desc);
create index goods_receipts_po_idx on public.goods_receipts(company_id, purchase_order_id, received_at desc);
create index inventory_movements_item_idx on public.inventory_movements(company_id, item_id, created_at desc);
create index supplier_invoices_due_idx on public.supplier_invoices(company_id, status, due_date);

-- Seed one actual storage location; no opening stock is fabricated.
insert into public.inventory_locations (company_id, name, location_type)
select c.id, 'Kampala Plant Â· Raw Materials', 'warehouse'
from public.companies c
where c.slug = 'solid-rock-detergent'
on conflict (company_id, name) do nothing;

create or replace function app_private.can_procure(p_company_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.has_company_role(p_company_id, 'owner')
      or app_private.has_company_role(p_company_id, 'procurement_logistics_manager');
$$;

create or replace function app_private.can_request_material(p_company_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.has_company_role(p_company_id, 'owner')
      or app_private.has_company_role(p_company_id, 'production_manager')
      or app_private.has_company_role(p_company_id, 'procurement_logistics_manager');
$$;

grant execute on function app_private.can_procure(uuid) to authenticated;
grant execute on function app_private.can_request_material(uuid) to authenticated;

create or replace function app_private.log_procurement_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_company_id uuid;
  v_entity_id uuid;
  v_product_id uuid;
  v_old jsonb;
  v_new jsonb;
begin
  if tg_op = 'INSERT' then
    v_company_id := (to_jsonb(new)->>'company_id')::uuid;
    v_entity_id := (to_jsonb(new)->>'id')::uuid;
    v_product_id := (to_jsonb(new)->>'product_id')::uuid;
    v_old := null;
    v_new := to_jsonb(new);
  elsif tg_op = 'DELETE' then
    v_company_id := (to_jsonb(old)->>'company_id')::uuid;
    v_entity_id := (to_jsonb(old)->>'id')::uuid;
    v_product_id := (to_jsonb(old)->>'product_id')::uuid;
    v_old := to_jsonb(old);
    v_new := null;
  else
    v_company_id := (to_jsonb(new)->>'company_id')::uuid;
    v_entity_id := (to_jsonb(new)->>'id')::uuid;
    v_product_id := (to_jsonb(new)->>'product_id')::uuid;
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
  end if;
  if auth.uid() is not null then
    insert into public.activity_log (company_id, actor_user_id, action, entity_type, entity_id, changes)
    values (v_company_id, auth.uid(), lower(tg_op), tg_table_name, v_entity_id,
            jsonb_build_object('product_id', v_product_id, 'old', v_old, 'new', v_new));
  end if;
  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;

create trigger suppliers_audit after insert or update or delete on public.suppliers
for each row execute function app_private.log_procurement_change();
create trigger supplier_prices_audit after insert or update or delete on public.supplier_item_prices
for each row execute function app_private.log_procurement_change();
create trigger requisitions_audit after insert or update or delete on public.requisitions
for each row execute function app_private.log_procurement_change();
create trigger purchase_orders_audit after insert or update or delete on public.purchase_orders
for each row execute function app_private.log_procurement_change();
create trigger goods_receipts_audit after insert or update or delete on public.goods_receipts
for each row execute function app_private.log_procurement_change();
create trigger inventory_movements_audit after insert or update or delete on public.inventory_movements
for each row execute function app_private.log_procurement_change();
create trigger supplier_invoices_audit after insert or update or delete on public.supplier_invoices
for each row execute function app_private.log_procurement_change();
create trigger supplier_payments_audit after insert or update or delete on public.supplier_payments
for each row execute function app_private.log_procurement_change();

create or replace function public.create_raw_material(
  p_name text,
  p_sku text,
  p_unit text,
  p_product_id uuid,
  p_reorder_level numeric default 0,
  p_reorder_quantity numeric default 0
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_company_id uuid;
  v_item_id uuid;
  v_location_id uuid;
begin
  select up.company_id into v_company_id
  from public.user_profiles up where up.user_id = auth.uid() and up.status = 'active';
  if v_company_id is null or not app_private.can_procure(v_company_id) then
    raise exception 'Only Procurement or Owner can add materials';
  end if;
  if not app_private.can_access_product(v_company_id, p_product_id) then
    raise exception 'You do not have access to this product';
  end if;
  if nullif(trim(p_name), '') is null or nullif(trim(p_unit), '') is null then
    raise exception 'Material name and unit are required';
  end if;
  if coalesce(p_reorder_level, 0) < 0 or coalesce(p_reorder_quantity, 0) < 0 then
    raise exception 'Reorder values cannot be negative';
  end if;
  insert into public.items (company_id, name, sku, item_type, unit, is_active)
  values (v_company_id, trim(p_name), nullif(trim(p_sku), ''), 'raw_material', trim(p_unit), true)
  returning id into v_item_id;
  insert into public.item_products (company_id, item_id, product_id, allocation_percent)
  values (v_company_id, v_item_id, p_product_id, 100);
  select il.id into v_location_id from public.inventory_locations il
  where il.company_id = v_company_id and il.status = 'active' order by il.created_at limit 1;
  if v_location_id is null then raise exception 'No active raw-material location exists'; end if;
  insert into public.inventory_balances (company_id, item_id, inventory_location_id, reorder_level, reorder_quantity)
  values (v_company_id, v_item_id, v_location_id, coalesce(p_reorder_level, 0), coalesce(p_reorder_quantity, 0));
  insert into public.inventory_product_balances (company_id, item_id, inventory_location_id, product_id, on_hand_quantity)
  values (v_company_id, v_item_id, v_location_id, p_product_id, 0);
  return v_item_id;
end;
$$;

create or replace function public.create_requisition(
  p_product_id uuid,
  p_department_id uuid,
  p_justification text,
  p_need_by date,
  p_lines jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_company_id uuid;
  v_requisition_id uuid;
  v_requisition_number text;
  v_line jsonb;
  v_item_id uuid;
  v_quantity numeric;
  v_unit text;
  v_estimated_cost numeric;
begin
  select up.company_id into v_company_id
  from public.user_profiles up where up.user_id = auth.uid() and up.status = 'active';
  if v_company_id is null or not app_private.can_request_material(v_company_id) then
    raise exception 'You do not have permission to request materials';
  end if;
  if not app_private.can_access_product(v_company_id, p_product_id) then
    raise exception 'You do not have access to this product';
  end if;
  if not exists (select 1 from public.departments d where d.id = p_department_id and d.company_id = v_company_id) then
    raise exception 'Department does not belong to this company';
  end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then
    raise exception 'Add at least one material to the requisition';
  end if;
  insert into public.requisitions (company_id, product_id, department_id, requested_by, justification, need_by)
  values (v_company_id, p_product_id, p_department_id, auth.uid(), coalesce(trim(p_justification), ''), p_need_by)
  returning id, requisition_number into v_requisition_id, v_requisition_number;

  for v_line in select value from jsonb_array_elements(p_lines)
  loop
    v_item_id := (v_line->>'item_id')::uuid;
    v_quantity := (v_line->>'quantity')::numeric;
    v_unit := trim(v_line->>'unit');
    v_estimated_cost := nullif(v_line->>'estimated_unit_cost', '')::numeric;
    if v_quantity <= 0 or nullif(v_unit, '') is null then raise exception 'Each requisition line needs a positive quantity and unit'; end if;
    if not exists (select 1 from public.items i where i.id = v_item_id and i.company_id = v_company_id and i.is_active) then
      raise exception 'A selected material is inactive or does not belong to this company';
    end if;
    if not exists (select 1 from public.item_products ip where ip.company_id = v_company_id and ip.item_id = v_item_id and ip.product_id = p_product_id) then
      if exists (select 1 from public.item_products ip where ip.company_id = v_company_id and ip.item_id = v_item_id) then
        raise exception 'Material must be allocated to this product before it can be requested';
      end if;
      insert into public.item_products (company_id, item_id, product_id, allocation_percent)
      values (v_company_id, v_item_id, p_product_id, 100);
    end if;
    insert into public.requisition_items (company_id, requisition_id, product_id, item_id, quantity, unit, estimated_unit_cost)
    values (v_company_id, v_requisition_id, p_product_id, v_item_id, v_quantity, v_unit, v_estimated_cost);
  end loop;
  return jsonb_build_object('id', v_requisition_id, 'requisition_number', v_requisition_number);
end;
$$;

create or replace function public.resubmit_requisition(p_requisition_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare v_req public.requisitions%rowtype;
begin
  select * into v_req from public.requisitions where id = p_requisition_id for update;
  if not found or v_req.requested_by <> auth.uid() or v_req.status <> 'info_requested' then
    raise exception 'This requisition cannot be resubmitted';
  end if;
  update public.requisitions set status = 'submitted', review_reason = '', reviewed_by = null, reviewed_at = null, updated_at = now()
  where id = p_requisition_id;
end;
$$;

create or replace function public.procurement_decide_requisition(
  p_requisition_id uuid,
  p_decision text,
  p_reason text default '',
  p_supplier_id uuid default null,
  p_inventory_location_id uuid default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_req public.requisitions%rowtype;
  v_order_id uuid;
  v_po_number text;
begin
  select * into v_req from public.requisitions where id = p_requisition_id for update;
  if not found or not app_private.can_procure(v_req.company_id) then
    raise exception 'Only Procurement or Owner can review this requisition';
  end if;
  if v_req.status not in ('submitted', 'info_requested') then raise exception 'This requisition has already been reviewed'; end if;
  if p_decision not in ('approve', 'reject', 'request_info') then raise exception 'Invalid review decision'; end if;
  if p_decision in ('reject', 'request_info') then
    if nullif(trim(p_reason), '') is null then raise exception 'Provide a reason for this decision'; end if;
    update public.requisitions set status = case when p_decision = 'reject' then 'rejected' else 'info_requested' end,
      review_reason = trim(p_reason), reviewed_by = auth.uid(), reviewed_at = now(), updated_at = now()
    where id = p_requisition_id;
    insert into public.notifications (company_id, recipient_user_id, title, body, category, related_table, related_id)
    values (v_req.company_id, v_req.requested_by,
      case when p_decision = 'reject' then 'Requisition declined' else 'More information requested' end,
      trim(p_reason), 'procurement', 'requisitions', v_req.id);
    return jsonb_build_object('decision', p_decision);
  end if;

  if p_supplier_id is null or p_inventory_location_id is null then raise exception 'Choose a supplier and receiving location'; end if;
  if not exists (select 1 from public.suppliers s where s.id = p_supplier_id and s.company_id = v_req.company_id and s.status = 'active') then
    raise exception 'Choose an active supplier';
  end if;
  if not exists (select 1 from public.inventory_locations il where il.id = p_inventory_location_id and il.company_id = v_req.company_id and il.status = 'active') then
    raise exception 'Choose an active receiving location';
  end if;
  if not exists (select 1 from public.requisition_items ri where ri.requisition_id = v_req.id) then raise exception 'This requisition has no material lines'; end if;
  if exists (
    select 1 from public.requisition_items ri
    where ri.requisition_id = v_req.id and not exists (
      select 1 from public.supplier_item_prices sp
      where sp.company_id = v_req.company_id and sp.supplier_id = p_supplier_id and sp.item_id = ri.item_id
        and sp.effective_from <= current_date and (sp.effective_to is null or sp.effective_to >= current_date)
    )
  ) then raise exception 'Add current supplier prices for every requested material before approving'; end if;

  insert into public.purchase_orders (company_id, product_id, requisition_id, supplier_id, inventory_location_id, created_by)
  values (v_req.company_id, v_req.product_id, v_req.id, p_supplier_id, p_inventory_location_id, auth.uid())
  returning id, po_number into v_order_id, v_po_number;

  insert into public.purchase_order_items (company_id, purchase_order_id, product_id, item_id, quantity, unit, unit_price, line_total)
  select ri.company_id, v_order_id, ri.product_id, ri.item_id, ri.quantity, ri.unit, price.unit_price, round(ri.quantity * price.unit_price, 2)
  from public.requisition_items ri
  cross join lateral (
    select sp.unit_price from public.supplier_item_prices sp
    where sp.company_id = ri.company_id and sp.supplier_id = p_supplier_id and sp.item_id = ri.item_id
      and sp.effective_from <= current_date and (sp.effective_to is null or sp.effective_to >= current_date)
    order by sp.effective_from desc, sp.created_at desc limit 1
  ) price
  where ri.requisition_id = v_req.id;

  update public.purchase_orders po set subtotal = coalesce((select sum(poi.line_total) from public.purchase_order_items poi where poi.purchase_order_id = po.id), 0),
    total = coalesce((select sum(poi.line_total) from public.purchase_order_items poi where poi.purchase_order_id = po.id), 0) + po.transport_cost
  where po.id = v_order_id;
  update public.requisitions set status = 'approved', supplier_id = p_supplier_id, review_reason = coalesce(trim(p_reason), ''),
    reviewed_by = auth.uid(), reviewed_at = now(), updated_at = now() where id = v_req.id;
  insert into public.notifications (company_id, recipient_user_id, title, body, category, related_table, related_id)
  values (v_req.company_id, v_req.requested_by, 'Requisition approved', 'Purchase order ' || v_po_number || ' created.', 'procurement', 'purchase_orders', v_order_id);
  return jsonb_build_object('decision', 'approve', 'purchase_order_id', v_order_id, 'po_number', v_po_number);
end;
$$;

create or replace function public.receive_purchase_order(
  p_purchase_order_id uuid,
  p_inventory_location_id uuid,
  p_lines jsonb,
  p_transport_cost numeric default 0,
  p_is_final boolean default true,
  p_notes text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_po public.purchase_orders%rowtype;
  v_receipt_id uuid;
  v_receipt_number text;
  v_entry jsonb;
  v_po_item public.purchase_order_items%rowtype;
  v_received numeric(18, 6);
  v_damaged numeric(18, 6);
  v_shortage numeric(18, 6);
  v_remaining numeric(18, 6);
  v_accepted numeric(18, 6);
  v_map record;
  v_map_count integer;
  v_map_index integer;
  v_allocated numeric(18, 6);
  v_allocated_so_far numeric(18, 6);
  v_receipt_item_id uuid;
  v_company_id uuid;
begin
  select * into v_po from public.purchase_orders where id = p_purchase_order_id for update;
  if not found or not app_private.can_procure(v_po.company_id) then raise exception 'Only Procurement or Owner can receive this purchase order'; end if;
  if v_po.status not in ('ordered', 'partially_received') then raise exception 'This purchase order is not open for receiving'; end if;
  if p_inventory_location_id <> v_po.inventory_location_id then raise exception 'Goods must be received at the location on the purchase order'; end if;
  if coalesce(p_transport_cost, 0) < 0 then raise exception 'Transport cost cannot be negative'; end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then raise exception 'Enter at least one received line'; end if;
  v_company_id := v_po.company_id;

  insert into public.goods_receipts (company_id, product_id, purchase_order_id, inventory_location_id, is_final, transport_cost, notes, received_by)
  values (v_company_id, v_po.product_id, v_po.id, p_inventory_location_id, coalesce(p_is_final, true), coalesce(p_transport_cost, 0), coalesce(trim(p_notes), ''), auth.uid())
  returning id, receipt_number into v_receipt_id, v_receipt_number;

  for v_entry in select value from jsonb_array_elements(p_lines)
  loop
    select * into v_po_item from public.purchase_order_items poi
    where poi.id = (v_entry->>'purchase_order_item_id')::uuid and poi.purchase_order_id = v_po.id for update;
    if not found then raise exception 'A received line does not belong to this purchase order'; end if;
    v_received := coalesce((v_entry->>'quantity_received')::numeric, 0);
    v_damaged := coalesce((v_entry->>'quantity_damaged')::numeric, 0);
    v_shortage := coalesce((v_entry->>'shortage_quantity')::numeric, 0);
    if v_received < 0 or v_damaged < 0 or v_shortage < 0 or v_damaged > v_received then raise exception 'Received, damaged, and shortage quantities are invalid'; end if;
    select v_po_item.quantity - coalesce(sum(gri.quantity_received + gri.shortage_quantity), 0) into v_remaining
    from public.goods_receipt_items gri where gri.purchase_order_item_id = v_po_item.id;
    if v_received + v_shortage > v_remaining then raise exception 'Received and shortage quantities exceed the remaining order quantity for %', v_po_item.item_id; end if;
    if v_received = 0 and v_shortage = 0 then continue; end if;

    insert into public.goods_receipt_items (company_id, product_id, goods_receipt_id, purchase_order_item_id, item_id, quantity_received, quantity_damaged, shortage_quantity)
    values (v_company_id, v_po_item.product_id, v_receipt_id, v_po_item.id, v_po_item.item_id, v_received, v_damaged, v_shortage)
    returning id into v_receipt_item_id;
    v_accepted := v_received - v_damaged;
    if v_accepted <= 0 then continue; end if;

    if not exists (select 1 from public.item_products ip where ip.company_id = v_company_id and ip.item_id = v_po_item.item_id) then
      insert into public.item_products (company_id, item_id, product_id, allocation_percent)
      values (v_company_id, v_po_item.item_id, v_po_item.product_id, 100);
    end if;
    select count(*), coalesce(sum(ip.allocation_percent), 0) into v_map_count, v_allocated_so_far
    from public.item_products ip where ip.company_id = v_company_id and ip.item_id = v_po_item.item_id;
    if abs(v_allocated_so_far - 100) > 0.0001 then raise exception 'Product allocation for material % must add up to 100%%', v_po_item.item_id; end if;

    insert into public.inventory_balances (company_id, item_id, inventory_location_id, on_hand_quantity, updated_at)
    values (v_company_id, v_po_item.item_id, p_inventory_location_id, v_accepted, now())
    on conflict (company_id, item_id, inventory_location_id) do update
      set on_hand_quantity = public.inventory_balances.on_hand_quantity + excluded.on_hand_quantity, updated_at = now();

    v_map_index := 0;
    v_allocated_so_far := 0;
    for v_map in select ip.product_id, ip.allocation_percent from public.item_products ip
      where ip.company_id = v_company_id and ip.item_id = v_po_item.item_id order by ip.product_id
    loop
      v_map_index := v_map_index + 1;
      if v_map_index = v_map_count then
        v_allocated := v_accepted - v_allocated_so_far;
      else
        v_allocated := round(v_accepted * v_map.allocation_percent / 100, 6);
        v_allocated_so_far := v_allocated_so_far + v_allocated;
      end if;
      if v_allocated <= 0 then continue; end if;
      insert into public.inventory_product_balances (company_id, item_id, inventory_location_id, product_id, on_hand_quantity, updated_at)
      values (v_company_id, v_po_item.item_id, p_inventory_location_id, v_map.product_id, v_allocated, now())
      on conflict (company_id, item_id, inventory_location_id, product_id) do update
        set on_hand_quantity = public.inventory_product_balances.on_hand_quantity + excluded.on_hand_quantity, updated_at = now();
      insert into public.inventory_movements (company_id, product_id, item_id, inventory_location_id, goods_receipt_item_id, quantity, unit_cost, created_by)
      values (v_company_id, v_map.product_id, v_po_item.item_id, p_inventory_location_id, v_receipt_item_id, v_allocated, v_po_item.unit_price, auth.uid());
    end loop;
  end loop;

  if p_is_final then
    update public.purchase_orders set status = 'received', transport_cost = coalesce(p_transport_cost, 0),
      total = subtotal + coalesce(p_transport_cost, 0) where id = v_po.id;
  else
    update public.purchase_orders set status = 'partially_received', transport_cost = transport_cost + coalesce(p_transport_cost, 0),
      total = subtotal + transport_cost + coalesce(p_transport_cost, 0) where id = v_po.id;
  end if;
  return jsonb_build_object('goods_receipt_id', v_receipt_id, 'receipt_number', v_receipt_number);
end;
$$;

revoke all on function public.create_raw_material(text, text, text, uuid, numeric, numeric) from public, anon;
revoke all on function public.create_requisition(uuid, uuid, text, date, jsonb) from public, anon;
revoke all on function public.resubmit_requisition(uuid) from public, anon;
revoke all on function public.procurement_decide_requisition(uuid, text, text, uuid, uuid) from public, anon;
revoke all on function public.receive_purchase_order(uuid, uuid, jsonb, numeric, boolean, text) from public, anon;
grant execute on function public.create_raw_material(text, text, text, uuid, numeric, numeric) to authenticated;
grant execute on function public.create_requisition(uuid, uuid, text, date, jsonb) to authenticated;
grant execute on function public.resubmit_requisition(uuid) to authenticated;
grant execute on function public.procurement_decide_requisition(uuid, text, text, uuid, uuid) to authenticated;
grant execute on function public.receive_purchase_order(uuid, uuid, jsonb, numeric, boolean, text) to authenticated;

alter table public.inventory_locations enable row level security;
alter table public.item_products enable row level security;
alter table public.inventory_balances enable row level security;
alter table public.inventory_product_balances enable row level security;
alter table public.suppliers enable row level security;
alter table public.supplier_item_prices enable row level security;
alter table public.requisitions enable row level security;
alter table public.requisition_items enable row level security;
alter table public.purchase_orders enable row level security;
alter table public.purchase_order_items enable row level security;
alter table public.goods_receipts enable row level security;
alter table public.goods_receipt_items enable row level security;
alter table public.inventory_movements enable row level security;
alter table public.supplier_invoices enable row level security;
alter table public.supplier_payments enable row level security;

grant select on public.inventory_locations, public.item_products, public.inventory_balances,
  public.inventory_product_balances, public.suppliers, public.supplier_item_prices,
  public.requisitions, public.requisition_items, public.purchase_orders, public.purchase_order_items,
  public.goods_receipts, public.goods_receipt_items, public.inventory_movements,
  public.supplier_invoices, public.supplier_payments to authenticated;
grant insert, update on public.suppliers to authenticated;
grant insert on public.supplier_item_prices to authenticated;
grant insert, update on public.requisitions to authenticated;
grant update (reorder_level, reorder_quantity, updated_at) on public.inventory_balances to authenticated;
grant insert, update on public.supplier_invoices to authenticated;
grant insert on public.supplier_payments to authenticated;
revoke delete on public.items from authenticated;

create policy "procurement manages inventory locations" on public.inventory_locations for all to authenticated
using (app_private.can_procure(company_id)) with check (app_private.can_procure(company_id));
create policy "members read product material links" on public.item_products for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "procurement manages product material links" on public.item_products for all to authenticated
using (app_private.can_procure(company_id)) with check (app_private.can_procure(company_id));
create policy "members read physical inventory balances" on public.inventory_balances for select to authenticated
using (app_private.is_company_member(company_id) and (
  app_private.can_procure(company_id) or exists (
    select 1 from public.item_products ip where ip.company_id = company_id and ip.item_id = item_id
      and app_private.can_access_product(company_id, ip.product_id)
  )
));
create policy "procurement updates reorder levels" on public.inventory_balances for update to authenticated
using (app_private.can_procure(company_id)) with check (app_private.can_procure(company_id));
create policy "members read product inventory balances" on public.inventory_product_balances for select to authenticated
using (app_private.can_access_product(company_id, product_id));

create policy "members read suppliers" on public.suppliers for select to authenticated
using (app_private.is_company_member(company_id));
create policy "procurement manages suppliers" on public.suppliers for all to authenticated
using (app_private.can_procure(company_id)) with check (app_private.can_procure(company_id));
create policy "members read supplier price history" on public.supplier_item_prices for select to authenticated
using (app_private.is_company_member(company_id));
create policy "procurement adds supplier prices" on public.supplier_item_prices for insert to authenticated
with check (app_private.can_procure(company_id));

create policy "requesters and procurement read requisitions" on public.requisitions for select to authenticated
using (requested_by = auth.uid() or app_private.can_procure(company_id));
create policy "members create material requisitions" on public.requisitions for insert to authenticated
with check (requested_by = auth.uid() and app_private.can_request_material(company_id)
  and app_private.can_access_product(company_id, product_id));
create policy "requesters and procurement update requisitions" on public.requisitions for update to authenticated
using (requested_by = auth.uid() or app_private.can_procure(company_id))
with check (requested_by = auth.uid() or app_private.can_procure(company_id));
create policy "authorized users read requisition lines" on public.requisition_items for select to authenticated
using (app_private.can_access_product(company_id, product_id)
  and (exists (select 1 from public.requisitions r where r.id = requisition_id and r.requested_by = auth.uid()) or app_private.can_procure(company_id)));

create policy "members read purchase orders" on public.purchase_orders for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "members read purchase order lines" on public.purchase_order_items for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "members read goods receipts" on public.goods_receipts for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "members read goods receipt lines" on public.goods_receipt_items for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "members read product inventory movements" on public.inventory_movements for select to authenticated
using (app_private.can_access_product(company_id, product_id));

create policy "members read supplier invoices" on public.supplier_invoices for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "procurement creates supplier invoices" on public.supplier_invoices for insert to authenticated
with check (app_private.can_procure(company_id) and app_private.can_access_product(company_id, product_id));
create policy "procurement updates supplier invoices" on public.supplier_invoices for update to authenticated
using (app_private.can_procure(company_id)) with check (app_private.can_procure(company_id));
create policy "members read supplier payments" on public.supplier_payments for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "procurement records supplier payments" on public.supplier_payments for insert to authenticated
with check (app_private.can_procure(company_id) and app_private.can_access_product(company_id, product_id));

-- New procurement managers can add raw material records; finished goods remain Owner-managed.
create policy "procurement manages raw material catalog" on public.items for all to authenticated
using (app_private.can_procure(company_id) and item_type in ('raw_material', 'packaging'))
with check (app_private.can_procure(company_id) and item_type in ('raw_material', 'packaging'));

