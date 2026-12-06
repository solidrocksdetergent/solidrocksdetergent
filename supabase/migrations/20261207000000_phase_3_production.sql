-- Phase 3: production plans, batch posting, quality, waste, and maintenance.
alter table public.product_recipes add constraint product_recipes_id_company_key unique (id,company_id);
alter table public.recipe_items drop constraint recipe_items_recipe_id_fkey;
alter table public.recipe_items add constraint recipe_items_recipe_company_fkey
  foreign key (recipe_id,company_id) references public.product_recipes(id,company_id) on delete cascade;
alter table public.inventory_movements alter column goods_receipt_item_id drop not null;
alter table public.inventory_movements add column production_batch_id uuid;
alter table public.inventory_movements drop constraint if exists inventory_movements_movement_type_check;
alter table public.inventory_movements add constraint inventory_movements_origin_check
  check ((goods_receipt_item_id is not null) <> (production_batch_id is not null));

create table public.production_plans (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  plan_name text not null,
  period_start date not null,
  period_end date not null,
  shift text not null default 'Day',
  target_quantity numeric(18,6) not null check (target_quantity > 0),
  unit text not null,
  status text not null default 'planned' check (status in ('planned','in_progress','complete','cancelled')),
  notes text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  unique (id,company_id),
  check (period_end >= period_start)
);

create table public.production_batches (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  production_plan_id uuid,
  product_recipe_id uuid not null,
  inventory_location_id uuid not null,
  batch_number text not null,
  produced_at timestamptz not null default now(),
  shift text not null default 'Day',
  quantity_produced numeric(18,6) not null check (quantity_produced > 0),
  rejects_quantity numeric(18,6) not null default 0 check (rejects_quantity >= 0),
  good_quantity numeric(18,6) generated always as (quantity_produced - rejects_quantity) stored,
  labor_hours numeric(12,4) not null default 0 check (labor_hours >= 0),
  labor_cost numeric(18,2) not null default 0 check (labor_cost >= 0),
  other_cost numeric(18,2) not null default 0 check (other_cost >= 0),
  material_cost numeric(18,2) not null default 0 check (material_cost >= 0),
  total_cost numeric(18,2) not null default 0 check (total_cost >= 0),
  unit_cost numeric(18,6) not null default 0 check (unit_cost >= 0),
  quality_status text not null default 'pending' check (quality_status in ('pending','passed','conditional','failed')),
  notes text not null default '',
  status text not null default 'posted' check (status in ('posted','voided')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (production_plan_id,company_id) references public.production_plans(id,company_id) on delete restrict,
  foreign key (product_recipe_id,company_id) references public.product_recipes(id,company_id) on delete restrict,
  foreign key (inventory_location_id,company_id) references public.inventory_locations(id,company_id) on delete restrict,
  unique (id,company_id),
  unique (company_id,product_id,batch_number),
  check (rejects_quantity <= quantity_produced),
  check (good_quantity > 0)
);
alter table public.inventory_movements add constraint inventory_movements_production_batch_fkey
  foreign key (production_batch_id,company_id) references public.production_batches(id,company_id) on delete restrict;
alter table public.inventory_movements add constraint inventory_movements_type_origin_check
  check ((movement_type='purchase_receipt' and goods_receipt_item_id is not null and direction='in') or
         (movement_type<>'purchase_receipt' and production_batch_id is not null));

create table public.production_batch_materials (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  production_batch_id uuid not null,
  item_id uuid not null,
  quantity_used numeric(18,6) not null check (quantity_used > 0),
  unit text not null,
  unit_cost numeric(18,6) not null check (unit_cost >= 0),
  line_cost numeric(18,2) not null check (line_cost >= 0),
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (production_batch_id,company_id) references public.production_batches(id,company_id) on delete cascade,
  foreign key (item_id,company_id) references public.items(id,company_id) on delete restrict,
  unique (production_batch_id,item_id)
);

create table public.finished_goods_balances (
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  inventory_location_id uuid not null,
  on_hand_quantity numeric(18,6) not null default 0 check (on_hand_quantity >= 0),
  quality_hold_quantity numeric(18,6) not null default 0 check (quality_hold_quantity >= 0),
  available_quantity numeric(18,6) generated always as (on_hand_quantity-quality_hold_quantity) stored,
  reserved_quantity numeric(18,6) not null default 0 check (reserved_quantity >= 0),
  updated_at timestamptz not null default now(),
  primary key (company_id,product_id,inventory_location_id),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (inventory_location_id,company_id) references public.inventory_locations(id,company_id) on delete restrict,
  check (quality_hold_quantity <= on_hand_quantity)
);

create table public.finished_goods_movements (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  inventory_location_id uuid not null,
  production_batch_id uuid,
  movement_type text not null check (movement_type in ('production_output','adjustment','sale','return','damage')),
  direction text not null check (direction in ('in','out')),
  quantity numeric(18,6) not null check (quantity > 0),
  unit_cost numeric(18,6) not null default 0 check (unit_cost >= 0),
  note text not null default '',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (inventory_location_id,company_id) references public.inventory_locations(id,company_id) on delete restrict,
  foreign key (production_batch_id,company_id) references public.production_batches(id,company_id) on delete restrict
);

create table public.quality_inspections (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  production_batch_id uuid not null,
  inspected_at timestamptz not null default now(),
  inspector_user_id uuid not null references auth.users(id) on delete restrict,
  result text not null check (result in ('passed','conditional','failed')),
  sample_size numeric(18,6) not null default 0 check (sample_size >= 0),
  notes text not null default '',
  corrective_action text not null default '',
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (production_batch_id,company_id) references public.production_batches(id,company_id) on delete restrict,
  unique (id,company_id,product_id)
);

create table public.quality_defects (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  quality_inspection_id uuid not null,
  defect_type text not null,
  quantity numeric(18,6) not null default 1 check (quantity > 0),
  severity text not null default 'minor' check (severity in ('minor','major','critical')),
  corrective_action text not null default '',
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (quality_inspection_id,company_id,product_id) references public.quality_inspections(id,company_id,product_id) on delete cascade
);

create table public.production_events (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  production_batch_id uuid,
  event_type text not null check (event_type in ('waste','downtime')),
  occurred_at timestamptz not null default now(),
  quantity numeric(18,6) not null default 0 check (quantity >= 0),
  unit text not null default '',
  downtime_minutes integer not null default 0 check (downtime_minutes >= 0),
  reason text not null,
  corrective_action text not null default '',
  cost numeric(18,2) not null default 0 check (cost >= 0),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (production_batch_id,company_id) references public.production_batches(id,company_id) on delete restrict
);

create table public.equipment_assets (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  asset_name text not null,
  asset_tag text not null default '',
  status text not null default 'operational' check (status in ('operational','maintenance_due','out_of_service','retired')),
  condition_notes text not null default '',
  last_maintenance_at date,
  next_maintenance_due date,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  unique (id,company_id,product_id)
);
create unique index equipment_assets_tag_unique_idx on public.equipment_assets(company_id,asset_tag) where asset_tag<>'';

create table public.equipment_maintenance (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  product_id uuid not null,
  equipment_asset_id uuid not null,
  service_type text not null,
  performed_at date not null default current_date,
  next_due date,
  maintenance_cost numeric(18,2) not null default 0 check (maintenance_cost >= 0),
  downtime_minutes integer not null default 0 check (downtime_minutes >= 0),
  notes text not null default '',
  performed_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  foreign key (product_id,company_id) references public.products(id,company_id) on delete restrict,
  foreign key (equipment_asset_id,company_id,product_id) references public.equipment_assets(id,company_id,product_id) on delete restrict
);

create index production_batches_product_date_idx on public.production_batches(company_id,product_id,produced_at desc);
create index production_plans_product_period_idx on public.production_plans(company_id,product_id,period_start,period_end);
create index production_events_product_date_idx on public.production_events(company_id,product_id,occurred_at desc);
create index finished_goods_product_idx on public.finished_goods_balances(company_id,product_id);
create index quality_inspections_batch_idx on public.quality_inspections(company_id,production_batch_id,inspected_at desc);

create or replace function app_private.can_produce(p_company_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select app_private.has_company_role(p_company_id,'owner') or app_private.has_company_role(p_company_id,'production_manager');
$$;
grant execute on function app_private.can_produce(uuid) to authenticated;

create or replace function public.post_production_batch(
  p_product_id uuid,
  p_batch_number text,
  p_product_recipe_id uuid,
  p_inventory_location_id uuid,
  p_produced_at timestamptz,
  p_shift text,
  p_quantity_produced numeric,
  p_rejects_quantity numeric,
  p_labor_hours numeric,
  p_labor_cost numeric,
  p_other_cost numeric,
  p_materials jsonb,
  p_notes text default '',
  p_production_plan_id uuid default null
)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_company_id uuid;
  v_batch_id uuid;
  v_product public.products%rowtype;
  v_recipe public.product_recipes%rowtype;
  v_line jsonb;
  v_recipe_line record;
  v_item public.items%rowtype;
  v_qty numeric(18,6);
  v_stock numeric(18,6);
  v_avg_cost numeric(18,6);
  v_material_cost numeric(18,2) := 0;
  v_total_cost numeric(18,2);
  v_good_quantity numeric(18,6);
  v_used_ids uuid[] := array[]::uuid[];
  v_unit_cost numeric(18,6);
begin
  select up.company_id into v_company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active';
  if v_company_id is null or not app_private.can_produce(v_company_id) then raise exception 'Only the Production Manager or Owner can post a production batch'; end if;
  if not app_private.can_access_product(v_company_id,p_product_id) then raise exception 'You do not have access to this product'; end if;
  select * into v_product from public.products p where p.id=p_product_id and p.company_id=v_company_id and p.status='active';
  if not found then raise exception 'Product must be active to produce a batch'; end if;
  select * into v_recipe from public.product_recipes pr where pr.id=p_product_recipe_id and pr.company_id=v_company_id and pr.product_id=p_product_id and pr.status='active' and pr.effective_from<=coalesce((p_produced_at at time zone 'Africa/Kampala')::date,current_date) and (pr.effective_to is null or pr.effective_to >= coalesce((p_produced_at at time zone 'Africa/Kampala')::date,current_date));
  if not found then raise exception 'Choose an active effective recipe for this product'; end if;
  if nullif(trim(p_batch_number),'') is null or p_quantity_produced<=0 or coalesce(p_rejects_quantity,0)<0 or p_rejects_quantity>=p_quantity_produced then raise exception 'Batch quantities or batch number are invalid'; end if;
  if coalesce(p_labor_hours,0)<0 or coalesce(p_labor_cost,0)<0 or coalesce(p_other_cost,0)<0 then raise exception 'Batch cost and labor inputs cannot be negative'; end if;
  if jsonb_typeof(p_materials)<>'array' or jsonb_array_length(p_materials)=0 then raise exception 'Record actual material quantities used from the recipe'; end if;
  if not exists(select 1 from public.inventory_locations il where il.id=p_inventory_location_id and il.company_id=v_company_id and il.status='active') then raise exception 'Choose an active production stock location'; end if;
  if p_production_plan_id is not null and not exists(select 1 from public.production_plans pp where pp.id=p_production_plan_id and pp.company_id=v_company_id and pp.product_id=p_product_id) then raise exception 'Production plan does not match this product'; end if;
  if exists(select 1 from jsonb_array_elements(p_materials) x where (x->>'item_id')::uuid is null or (x->>'quantity_used')::numeric<=0) then raise exception 'Each material line must include an item and positive quantity'; end if;
  if (select count(*) from jsonb_array_elements(p_materials)) <> (select count(distinct (value->>'item_id')) from jsonb_array_elements(p_materials)) then raise exception 'Each recipe material may appear only once'; end if;
  if (select count(*) from public.recipe_items ri where ri.recipe_id=v_recipe.id) <> (select count(*) from jsonb_array_elements(p_materials)) then raise exception 'Include every material in the active recipe'; end if;

  v_good_quantity := p_quantity_produced-p_rejects_quantity;
  insert into public.production_batches(company_id,product_id,production_plan_id,product_recipe_id,inventory_location_id,batch_number,produced_at,shift,quantity_produced,rejects_quantity,labor_hours,labor_cost,other_cost,created_by,notes)
  values(v_company_id,p_product_id,p_production_plan_id,v_recipe.id,p_inventory_location_id,trim(p_batch_number),coalesce(p_produced_at,now()),coalesce(nullif(trim(p_shift),''),'Day'),p_quantity_produced,coalesce(p_rejects_quantity,0),coalesce(p_labor_hours,0),coalesce(p_labor_cost,0),coalesce(p_other_cost,0),auth.uid(),coalesce(trim(p_notes),''))
  returning id into v_batch_id;

  for v_line in select value from jsonb_array_elements(p_materials)
  loop
    select * into v_item from public.items i where i.id=(v_line->>'item_id')::uuid and i.company_id=v_company_id and i.is_active and i.item_type in ('raw_material','packaging');
    if not found then raise exception 'A batch material is inactive or not in this company'; end if;
    if not exists(select 1 from public.recipe_items ri where ri.recipe_id=v_recipe.id and ri.item_id=v_item.id) then raise exception 'Batch material is not in the selected recipe'; end if;
    if not exists(select 1 from public.item_products ip where ip.company_id=v_company_id and ip.item_id=v_item.id and ip.product_id=p_product_id) then raise exception 'Material is not allocated to this product'; end if;
    v_qty := (v_line->>'quantity_used')::numeric;
    select ipb.on_hand_quantity into v_stock from public.inventory_product_balances ipb where ipb.company_id=v_company_id and ipb.item_id=v_item.id and ipb.product_id=p_product_id and ipb.inventory_location_id=p_inventory_location_id for update;
    if not found or v_stock < v_qty then raise exception 'Insufficient allocated raw-material stock for %; available % %',v_item.name,coalesce(v_stock,0),v_item.unit; end if;
    perform 1 from public.inventory_balances ib where ib.company_id=v_company_id and ib.item_id=v_item.id and ib.inventory_location_id=p_inventory_location_id for update;
    select coalesce(sum(im.quantity*im.unit_cost)/nullif(sum(im.quantity),0),0) into v_avg_cost
    from public.inventory_movements im where im.company_id=v_company_id and im.product_id=p_product_id and im.item_id=v_item.id and im.inventory_location_id=p_inventory_location_id and im.direction='in' and im.movement_type='purchase_receipt';
    select ri.unit into v_recipe_line from public.recipe_items ri where ri.recipe_id=v_recipe.id and ri.item_id=v_item.id;
    if v_recipe_line.unit is distinct from v_item.unit and v_recipe_line.unit is distinct from v_line->>'unit' then raise exception 'Material unit does not match the recipe or stock unit'; end if;
    if (v_line->>'unit') is distinct from v_item.unit then raise exception 'Convert material quantities to inventory unit % before posting',v_item.unit; end if;
    v_unit_cost:=v_avg_cost;
    insert into public.production_batch_materials(company_id,product_id,production_batch_id,item_id,quantity_used,unit,unit_cost,line_cost)
    values(v_company_id,p_product_id,v_batch_id,v_item.id,v_qty,v_item.unit,v_unit_cost,round(v_qty*v_unit_cost,2));
    v_material_cost:=v_material_cost+round(v_qty*v_unit_cost,2);
    update public.inventory_product_balances set on_hand_quantity=on_hand_quantity-v_qty,updated_at=now() where company_id=v_company_id and item_id=v_item.id and product_id=p_product_id and inventory_location_id=p_inventory_location_id;
    update public.inventory_balances set on_hand_quantity=on_hand_quantity-v_qty,updated_at=now() where company_id=v_company_id and item_id=v_item.id and inventory_location_id=p_inventory_location_id;
    insert into public.inventory_movements(company_id,product_id,item_id,inventory_location_id,production_batch_id,movement_type,direction,quantity,unit_cost,note,created_by)
    values(v_company_id,p_product_id,v_item.id,p_inventory_location_id,v_batch_id,'production_use','out',v_qty,v_unit_cost,'Issued to batch '||trim(p_batch_number),auth.uid());
    v_used_ids:=array_append(v_used_ids,v_item.id);
  end loop;
  if exists(select 1 from public.recipe_items ri where ri.recipe_id=v_recipe.id and not ri.item_id=any(v_used_ids)) then raise exception 'Batch is missing one or more recipe materials'; end if;

  v_total_cost:=v_material_cost+coalesce(p_labor_cost,0)+coalesce(p_other_cost,0);
  update public.production_batches set material_cost=v_material_cost,total_cost=v_total_cost,unit_cost=round(v_total_cost/nullif(v_good_quantity,0),6) where id=v_batch_id;
  insert into public.finished_goods_balances(company_id,product_id,inventory_location_id,on_hand_quantity,quality_hold_quantity,updated_at)
  values(v_company_id,p_product_id,p_inventory_location_id,v_good_quantity,v_good_quantity,now())
  on conflict(company_id,product_id,inventory_location_id) do update set on_hand_quantity=public.finished_goods_balances.on_hand_quantity+excluded.on_hand_quantity,quality_hold_quantity=public.finished_goods_balances.quality_hold_quantity+excluded.quality_hold_quantity,updated_at=now();
  insert into public.finished_goods_movements(company_id,product_id,inventory_location_id,production_batch_id,movement_type,direction,quantity,unit_cost,note,created_by)
  values(v_company_id,p_product_id,p_inventory_location_id,v_batch_id,'production_output','in',v_good_quantity,round(v_total_cost/nullif(v_good_quantity,0),6),'Finished goods from batch '||trim(p_batch_number),auth.uid());
  return v_batch_id;
end;
$$;

revoke all on function public.post_production_batch(uuid,text,uuid,uuid,timestamptz,text,numeric,numeric,numeric,numeric,numeric,jsonb,text,uuid) from public,anon;
grant execute on function public.post_production_batch(uuid,text,uuid,uuid,timestamptz,text,numeric,numeric,numeric,numeric,numeric,jsonb,text,uuid) to authenticated;

create or replace function app_private.sync_batch_quality()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  update public.production_batches set quality_status=new.result where id=new.production_batch_id and company_id=new.company_id;
  return new;
end;
$$;
create trigger quality_inspection_batch_status after insert or update of result on public.quality_inspections
for each row execute function app_private.sync_batch_quality();

create or replace function app_private.release_quality_hold()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.quality_status in ('passed','conditional') and old.quality_status not in ('passed','conditional') then
    update public.finished_goods_balances set quality_hold_quantity=greatest(0,quality_hold_quantity-new.good_quantity),updated_at=now()
    where company_id=new.company_id and product_id=new.product_id and inventory_location_id=new.inventory_location_id;
  end if;
  return new;
end;
$$;
create trigger production_batch_quality_release after update of quality_status on public.production_batches
for each row execute function app_private.release_quality_hold();

create or replace function app_private.update_plan_progress()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_total numeric(18,6); v_target numeric(18,6);
begin
  if new.production_plan_id is null then return new; end if;
  select pp.target_quantity into v_target from public.production_plans pp where pp.id=new.production_plan_id;
  select coalesce(sum(pb.good_quantity),0) into v_total from public.production_batches pb where pb.production_plan_id=new.production_plan_id and pb.status='posted';
  update public.production_plans set status=case when v_total>=v_target then 'complete' else 'in_progress' end,updated_at=now()
  where id=new.production_plan_id and status not in ('cancelled','complete');
  return new;
end;
$$;
create trigger production_batch_plan_progress after insert on public.production_batches
for each row execute function app_private.update_plan_progress();

alter table public.production_plans enable row level security;
alter table public.production_batches enable row level security;
alter table public.production_batch_materials enable row level security;
alter table public.finished_goods_balances enable row level security;
alter table public.finished_goods_movements enable row level security;
alter table public.quality_inspections enable row level security;
alter table public.quality_defects enable row level security;
alter table public.production_events enable row level security;
alter table public.equipment_assets enable row level security;
alter table public.equipment_maintenance enable row level security;

grant select,insert,update,delete on public.production_plans,public.quality_inspections,public.quality_defects,public.production_events,public.equipment_assets,public.equipment_maintenance to authenticated;
grant select on public.production_batches,public.production_batch_materials,public.finished_goods_balances,public.finished_goods_movements to authenticated;

create policy "production team reads plans" on public.production_plans for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production team manages plans" on public.production_plans for all to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id)) with check(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id));
create policy "production and accounting read batches" on public.production_batches for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production and accounting read batch materials" on public.production_batch_materials for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "authorized roles read finished stock" on public.finished_goods_balances for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'sales_logistics_manager') or app_private.has_company_role(company_id,'accounting_manager')));
create policy "authorized roles read finished movements" on public.finished_goods_movements for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'sales_logistics_manager') or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production team reads quality inspections" on public.quality_inspections for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production team manages quality inspections" on public.quality_inspections for all to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id)) with check(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id) and inspector_user_id=auth.uid());
create policy "production team reads defects" on public.quality_defects for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production team manages defects" on public.quality_defects for all to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id)) with check(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id));
create policy "production team reads events" on public.production_events for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production team manages events" on public.production_events for all to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id)) with check(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id));
create policy "production team reads equipment" on public.equipment_assets for select to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id));
create policy "production team manages equipment" on public.equipment_assets for all to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id)) with check(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id));
create policy "production and accounting read maintenance" on public.equipment_maintenance for select to authenticated using(app_private.can_access_product(company_id,product_id) and (app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));
create policy "production team manages maintenance" on public.equipment_maintenance for all to authenticated using(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id)) with check(app_private.can_access_product(company_id,product_id) and app_private.can_produce(company_id));

drop policy if exists "authorized users read inventory movements" on public.inventory_movements;
create policy "authorized users read inventory movements" on public.inventory_movements for select to authenticated
using(app_private.can_access_product(company_id,product_id) and (app_private.can_procure(company_id) or app_private.can_produce(company_id) or app_private.has_company_role(company_id,'accounting_manager')));

create trigger production_plans_audit after insert or update or delete on public.production_plans for each row execute function app_private.log_procurement_change();
create trigger production_batches_audit after insert or update or delete on public.production_batches for each row execute function app_private.log_procurement_change();
create trigger production_batch_materials_audit after insert or update or delete on public.production_batch_materials for each row execute function app_private.log_procurement_change();
create trigger finished_goods_movements_audit after insert or update or delete on public.finished_goods_movements for each row execute function app_private.log_procurement_change();
create trigger finished_goods_balances_audit after insert or update or delete on public.finished_goods_balances for each row execute function app_private.log_procurement_change();
create trigger quality_inspections_audit after insert or update or delete on public.quality_inspections for each row execute function app_private.log_procurement_change();
create trigger quality_defects_audit after insert or update or delete on public.quality_defects for each row execute function app_private.log_procurement_change();
create trigger production_events_audit after insert or update or delete on public.production_events for each row execute function app_private.log_procurement_change();
create trigger equipment_assets_audit after insert or update or delete on public.equipment_assets for each row execute function app_private.log_procurement_change();
create trigger equipment_maintenance_audit after insert or update or delete on public.equipment_maintenance for each row execute function app_private.log_procurement_change();

