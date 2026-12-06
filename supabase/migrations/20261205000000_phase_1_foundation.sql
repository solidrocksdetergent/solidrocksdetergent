-- Solid Rock Detergent: Phase 1 company, access, and product foundation.
create extension if not exists pgcrypto;

create schema if not exists app_private;
revoke all on schema app_private from public, anon;
grant usage on schema app_private to authenticated;

create table public.companies (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  currency text not null default 'UGX' check (currency = 'UGX'),
  timezone text not null default 'Africa/Kampala',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.departments (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  slug text not null,
  created_at timestamptz not null default now(),
  unique (company_id, slug),
  unique (id, company_id)
);

create table public.company_settings (
  company_id uuid primary key references public.companies(id) on delete cascade,
  preferences jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete set null
);

create table public.roles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  description text not null default ''
);

create table public.permissions (
  id uuid primary key default gen_random_uuid(),
  key text not null unique,
  description text not null default ''
);

create table public.role_permissions (
  role_id uuid not null references public.roles(id) on delete cascade,
  permission_id uuid not null references public.permissions(id) on delete cascade,
  primary key (role_id, permission_id)
);

create table public.user_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  company_id uuid not null references public.companies(id) on delete restrict,
  full_name text not null,
  phone text,
  status text not null default 'active' check (status in ('active', 'suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, company_id)
);

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null,
  role_id uuid not null references public.roles(id) on delete restrict,
  created_at timestamptz not null default now(),
  created_by uuid references auth.users(id) on delete set null,
  foreign key (user_id, company_id) references public.user_profiles(user_id, company_id) on delete cascade,
  unique (company_id, user_id, role_id)
);

create table public.user_product_access (
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null,
  product_id uuid not null,
  access_level text not null default 'read_write' check (access_level in ('read_only', 'read_write')),
  created_at timestamptz not null default now(),
  primary key (company_id, user_id, product_id)
);

create table public.locations (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  location_type text not null default 'site',
  address text,
  status text not null default 'active' check (status in ('active', 'inactive')),
  created_at timestamptz not null default now(),
  unique (company_id, name),
  unique (id, company_id)
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  sku text,
  description text not null default '',
  base_unit text not null default 'unit',
  status text not null default 'active' check (status in ('active', 'paused', 'retired')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  retired_at timestamptz,
  unique (id, company_id),
  unique (company_id, sku)
);

create table public.product_locations (
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  location_id uuid not null,
  is_active boolean not null default true,
  primary key (product_id, location_id),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade,
  foreign key (location_id, company_id) references public.locations(id, company_id) on delete cascade
);

create table public.items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  sku text,
  item_type text not null default 'raw_material' check (item_type in ('raw_material', 'packaging', 'finished_good')),
  unit text not null default 'unit',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (id, company_id),
  unique (company_id, sku)
);

create table public.product_recipes (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  version integer not null default 1 check (version > 0),
  output_quantity numeric(18, 4) not null default 1 check (output_quantity > 0),
  output_unit text not null default 'unit',
  effective_from date not null default current_date,
  effective_to date,
  status text not null default 'draft' check (status in ('draft', 'active', 'superseded')),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (product_id, version),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade,
  check (effective_to is null or effective_to >= effective_from)
);

create table public.recipe_items (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  recipe_id uuid not null references public.product_recipes(id) on delete cascade,
  item_id uuid not null,
  quantity numeric(18, 6) not null check (quantity > 0),
  unit text not null,
  expected_waste_percent numeric(7, 4) not null default 0 check (expected_waste_percent between 0 and 100),
  foreign key (item_id, company_id) references public.items(id, company_id) on delete restrict,
  unique (recipe_id, item_id)
);

create table public.product_prices (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  label text not null default 'Standard',
  unit text not null,
  amount numeric(18, 2) not null check (amount >= 0),
  currency text not null default 'UGX' check (currency = 'UGX'),
  effective_from date not null default current_date,
  effective_to date,
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade,
  check (effective_to is null or effective_to >= effective_from)
);

create table public.product_targets (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  target_type text not null check (target_type in ('production_quantity', 'sales_quantity', 'revenue')),
  period_start date not null,
  period_end date not null,
  target_value numeric(18, 4) not null check (target_value >= 0),
  unit text not null default 'unit',
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade,
  check (period_end >= period_start)
);

create table public.product_budgets (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  department_id uuid,
  period_start date not null,
  period_end date not null,
  amount numeric(18, 2) not null check (amount >= 0),
  currency text not null default 'UGX' check (currency = 'UGX'),
  notes text not null default '',
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade,
  foreign key (department_id, company_id) references public.departments(id, company_id) on delete set null (department_id),
  check (period_end >= period_start)
);

create table public.shared_cost_rules (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  method text not null check (method in ('equal', 'by_units', 'by_revenue', 'overhead')),
  effective_from date not null default current_date,
  effective_to date,
  created_at timestamptz not null default now(),
  check (effective_to is null or effective_to >= effective_from)
);

create table public.shared_cost_allocations (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  source_reference text not null,
  period_start date not null,
  period_end date not null,
  basis_value numeric(18, 4) not null default 0,
  amount numeric(18, 2) not null default 0,
  currency text not null default 'UGX' check (currency = 'UGX'),
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete cascade,
  check (period_end >= period_start)
);

create table public.approval_policies (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  department_id uuid not null,
  request_type text not null,
  approval_limit numeric(18, 2) not null default 0 check (approval_limit >= 0),
  currency text not null default 'UGX' check (currency = 'UGX'),
  created_at timestamptz not null default now(),
  foreign key (department_id, company_id) references public.departments(id, company_id) on delete cascade,
  unique (department_id, request_type)
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  recipient_user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null default '',
  category text not null default 'info',
  related_table text,
  related_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.announcements (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  title text not null,
  body text not null,
  audience_role_id uuid references public.roles(id) on delete set null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid,
  title text not null,
  description text not null default '',
  assignee_user_id uuid references auth.users(id) on delete set null,
  department_id uuid,
  due_at timestamptz,
  status text not null default 'open' check (status in ('open', 'in_progress', 'done', 'cancelled')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id, company_id) references public.products(id, company_id) on delete set null (product_id),
  foreign key (department_id, company_id) references public.departments(id, company_id) on delete set null (department_id)
);

create table public.activity_log (
  id bigint generated always as identity primary key,
  company_id uuid not null references public.companies(id) on delete cascade,
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  changes jsonb not null default '{}'::jsonb,
  occurred_at timestamptz not null default now()
);

create index user_roles_user_company_idx on public.user_roles(user_id, company_id);
create index user_product_access_user_product_idx on public.user_product_access(user_id, product_id);
create index products_company_status_idx on public.products(company_id, status);
create index items_company_name_idx on public.items(company_id, name);
create index product_prices_product_effective_idx on public.product_prices(product_id, effective_from desc);
create index product_targets_product_period_idx on public.product_targets(product_id, period_start, period_end);
create index notifications_recipient_created_idx on public.notifications(recipient_user_id, created_at desc);
create index activity_log_company_time_idx on public.activity_log(company_id, occurred_at desc);

-- Private authorization helpers are SECURITY DEFINER to avoid recursive RLS
-- checks on user_roles. They can only inspect membership for the current JWT.
create or replace function app_private.has_company_role(p_company_id uuid, p_role_slug text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1
    from public.user_roles ur
    join public.roles r on r.id = ur.role_id
    join public.user_profiles up on up.user_id = ur.user_id and up.company_id = ur.company_id
    where ur.company_id = p_company_id
      and ur.user_id = auth.uid()
      and up.status = 'active'
      and r.slug = p_role_slug
  );
$$;

create or replace function app_private.is_company_member(p_company_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.user_profiles up
    join public.user_roles ur on ur.user_id = up.user_id and ur.company_id = up.company_id
    where up.user_id = auth.uid() and up.company_id = p_company_id and up.status = 'active'
  );
$$;

create or replace function app_private.can_access_product(p_company_id uuid, p_product_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null
    and app_private.is_company_member(p_company_id)
    and (
      app_private.has_company_role(p_company_id, 'owner')
      or not exists (
        select 1 from public.user_product_access upa
        where upa.company_id = p_company_id and upa.user_id = auth.uid()
      )
      or exists (
        select 1 from public.user_product_access upa
        where upa.company_id = p_company_id and upa.user_id = auth.uid() and upa.product_id = p_product_id
      )
    );
$$;

grant execute on function app_private.has_company_role(uuid, text) to authenticated;
grant execute on function app_private.is_company_member(uuid) to authenticated;
grant execute on function app_private.can_access_product(uuid, uuid) to authenticated;

-- Log product and company setting changes from database triggers. Direct client
-- writes to activity_log are never granted.
create or replace function app_private.log_product_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_company_id uuid;
  v_product_id uuid;
  v_old jsonb;
  v_new jsonb;
begin
  if tg_op = 'INSERT' then
    v_company_id := new.company_id;
    v_product_id := new.id;
    v_old := null;
    v_new := to_jsonb(new);
  elsif tg_op = 'DELETE' then
    v_company_id := old.company_id;
    v_product_id := old.id;
    v_old := to_jsonb(old);
    v_new := null;
  else
    v_company_id := new.company_id;
    v_product_id := new.id;
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
  end if;
  if auth.uid() is null then
    if tg_op = 'DELETE' then return old; else return new; end if;
  end if;
  insert into public.activity_log (company_id, actor_user_id, action, entity_type, entity_id, changes)
  values (v_company_id, auth.uid(), lower(tg_op), 'product', v_product_id, jsonb_build_object('old', v_old, 'new', v_new));
  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;

create trigger products_audit after insert or update or delete on public.products
for each row execute function app_private.log_product_change();

-- Company and initial product seed: no invented inventory, recipe, or price data.
insert into public.companies (slug, name, currency, timezone)
values ('solid-rock-detergent', 'Solid Rock Detergent', 'UGX', 'Africa/Kampala')
on conflict (slug) do nothing;

insert into public.company_settings (company_id, preferences)
select id, '{}'::jsonb from public.companies where slug = 'solid-rock-detergent'
on conflict (company_id) do nothing;

insert into public.departments (company_id, name, slug)
select c.id, d.name, d.slug
from public.companies c
cross join (values
  ('Production', 'production'),
  ('Procurement & Logistics', 'procurement'),
  ('Sales & Logistics', 'sales'),
  ('Marketing', 'marketing'),
  ('Human Resources', 'hr'),
  ('Accounting', 'accounting')
) as d(name, slug)
where c.slug = 'solid-rock-detergent'
on conflict (company_id, slug) do nothing;

insert into public.roles (slug, name, description) values
  ('owner', 'Owner', 'Full company access'),
  ('production_manager', 'Production Manager', 'Production planning and batch operations'),
  ('hr_manager', 'HR Manager', 'People, attendance, and payroll'),
  ('marketing_manager', 'Marketing Manager', 'Campaigns and marketing activity'),
  ('sales_logistics_manager', 'Sales & Logistics Manager', 'Sales, customers, and deliveries'),
  ('procurement_logistics_manager', 'Procurement & Logistics Manager', 'Purchasing and raw-material inventory'),
  ('accounting_manager', 'Accounting Manager', 'Accounting, budgets, and financial reports')
on conflict (slug) do nothing;

insert into public.permissions (key, description) values
  ('company.read', 'View company information'),
  ('company.manage', 'Edit company settings'),
  ('products.read', 'View products'),
  ('products.manage', 'Create and manage products and product plans'),
  ('users.manage', 'Manage company access'),
  ('audit.read', 'View company activity history')
on conflict (key) do nothing;

insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r cross join public.permissions p where r.slug = 'owner'
on conflict do nothing;

insert into public.role_permissions (role_id, permission_id)
select r.id, p.id
from public.roles r
join public.permissions p on p.key in ('company.read', 'products.read')
where r.slug <> 'owner'
on conflict do nothing;

insert into public.products (company_id, name, description, base_unit)
select c.id, 'Glow Soap', 'Flagship soap product', 'unit'
from public.companies c
where c.slug = 'solid-rock-detergent'
  and not exists (select 1 from public.products p where p.company_id = c.id and lower(p.name) = 'glow soap');

-- Enable RLS for every public application table.
alter table public.companies enable row level security;
alter table public.departments enable row level security;
alter table public.company_settings enable row level security;
alter table public.roles enable row level security;
alter table public.permissions enable row level security;
alter table public.role_permissions enable row level security;
alter table public.user_profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.user_product_access enable row level security;
alter table public.locations enable row level security;
alter table public.products enable row level security;
alter table public.product_locations enable row level security;
alter table public.items enable row level security;
alter table public.product_recipes enable row level security;
alter table public.recipe_items enable row level security;
alter table public.product_prices enable row level security;
alter table public.product_targets enable row level security;
alter table public.product_budgets enable row level security;
alter table public.shared_cost_rules enable row level security;
alter table public.shared_cost_allocations enable row level security;
alter table public.approval_policies enable row level security;
alter table public.notifications enable row level security;
alter table public.announcements enable row level security;
alter table public.tasks enable row level security;
alter table public.activity_log enable row level security;

grant select on public.roles, public.permissions, public.role_permissions to authenticated;
grant select, update on public.companies to authenticated;
grant select on public.departments, public.user_profiles to authenticated;
grant select, update on public.company_settings to authenticated;
grant select, insert, update, delete on public.user_roles, public.user_product_access to authenticated;
grant select, insert, update, delete on public.locations, public.products, public.product_locations,
  public.items, public.product_recipes, public.recipe_items, public.product_prices,
  public.product_targets, public.product_budgets, public.shared_cost_rules,
  public.shared_cost_allocations, public.approval_policies, public.notifications,
  public.announcements, public.tasks to authenticated;
grant select on public.activity_log to authenticated;

create policy "members read company" on public.companies for select to authenticated
using (app_private.is_company_member(id));
create policy "owners update company" on public.companies for update to authenticated
using (app_private.has_company_role(id, 'owner'))
with check (app_private.has_company_role(id, 'owner'));

create policy "members read departments" on public.departments for select to authenticated
using (app_private.is_company_member(company_id));
create policy "members read company settings" on public.company_settings for select to authenticated
using (app_private.is_company_member(company_id));
create policy "owners update company settings" on public.company_settings for update to authenticated
using (app_private.has_company_role(company_id, 'owner'))
with check (app_private.has_company_role(company_id, 'owner'));
create policy "authenticated read role catalog" on public.roles for select to authenticated using (true);
create policy "authenticated read permission catalog" on public.permissions for select to authenticated using (true);
create policy "authenticated read role permissions" on public.role_permissions for select to authenticated using (true);

create policy "users read own profile or owner reads company" on public.user_profiles for select to authenticated
using (user_id = auth.uid() or app_private.has_company_role(company_id, 'owner'));
create policy "users read their role or owner reads company roles" on public.user_roles for select to authenticated
using (user_id = auth.uid() or app_private.has_company_role(company_id, 'owner'));
create policy "owners manage roles" on public.user_roles for all to authenticated
using (app_private.has_company_role(company_id, 'owner'))
with check (app_private.has_company_role(company_id, 'owner'));
create policy "users read their product grants or owner reads grants" on public.user_product_access for select to authenticated
using (user_id = auth.uid() or app_private.has_company_role(company_id, 'owner'));
create policy "owners manage product grants" on public.user_product_access for all to authenticated
using (app_private.has_company_role(company_id, 'owner'))
with check (app_private.has_company_role(company_id, 'owner'));

create policy "members read locations" on public.locations for select to authenticated
using (app_private.is_company_member(company_id));
create policy "owners manage locations" on public.locations for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read products" on public.products for select to authenticated
using (app_private.can_access_product(company_id, id));
create policy "owners manage products" on public.products for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));

create policy "members read product locations" on public.product_locations for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "owners manage product locations" on public.product_locations for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read items" on public.items for select to authenticated
using (app_private.is_company_member(company_id));
create policy "owners manage items" on public.items for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));

create policy "members read recipes" on public.product_recipes for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "owners manage recipes" on public.product_recipes for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read recipe items" on public.recipe_items for select to authenticated
using (app_private.can_access_product(company_id, (select pr.product_id from public.product_recipes pr where pr.id = recipe_id)));
create policy "owners manage recipe items" on public.recipe_items for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));

create policy "members read prices" on public.product_prices for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "owners manage prices" on public.product_prices for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read targets" on public.product_targets for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "owners manage targets" on public.product_targets for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read product budgets" on public.product_budgets for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "owners manage product budgets" on public.product_budgets for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));

create policy "members read shared cost rules" on public.shared_cost_rules for select to authenticated
using (app_private.is_company_member(company_id));
create policy "owners manage shared cost rules" on public.shared_cost_rules for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read cost allocations" on public.shared_cost_allocations for select to authenticated
using (app_private.can_access_product(company_id, product_id));
create policy "owners manage cost allocations" on public.shared_cost_allocations for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "owners manage approval policies" on public.approval_policies for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));

create policy "users read own notifications" on public.notifications for select to authenticated
using (recipient_user_id = auth.uid() and app_private.is_company_member(company_id));
create policy "users update own notifications" on public.notifications for update to authenticated
using (recipient_user_id = auth.uid() and app_private.is_company_member(company_id))
with check (recipient_user_id = auth.uid() and app_private.is_company_member(company_id));
create policy "members read announcements" on public.announcements for select to authenticated
using (app_private.is_company_member(company_id));
create policy "owners manage announcements" on public.announcements for all to authenticated
using (app_private.has_company_role(company_id, 'owner')) with check (app_private.has_company_role(company_id, 'owner'));
create policy "members read tasks" on public.tasks for select to authenticated
using (app_private.is_company_member(company_id));
create policy "members manage own tasks" on public.tasks for all to authenticated
using (app_private.is_company_member(company_id) and (assignee_user_id = auth.uid() or app_private.has_company_role(company_id, 'owner')))
with check (app_private.is_company_member(company_id) and (assignee_user_id = auth.uid() or app_private.has_company_role(company_id, 'owner')));
create policy "owners read audit log" on public.activity_log for select to authenticated
using (app_private.has_company_role(company_id, 'owner'));


