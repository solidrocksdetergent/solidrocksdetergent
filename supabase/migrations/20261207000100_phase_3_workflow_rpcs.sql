create or replace function public.record_quality_inspection(
  p_production_batch_id uuid,
  p_result text,
  p_sample_size numeric,
  p_notes text default '',
  p_corrective_action text default '',
  p_defects jsonb default '[]'::jsonb
)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_company_id uuid;
  v_batch public.production_batches%rowtype;
  v_inspection_id uuid;
  v_defect jsonb;
begin
  select up.company_id into v_company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active';
  if v_company_id is null or not app_private.can_produce(v_company_id) then raise exception 'Only Production or Owner can record a quality inspection'; end if;
  select * into v_batch from public.production_batches pb where pb.id=p_production_batch_id and pb.company_id=v_company_id for update;
  if not found or not app_private.can_access_product(v_company_id,v_batch.product_id) then raise exception 'Batch not found or product access denied'; end if;
  if p_result not in ('passed','conditional','failed') then raise exception 'Choose a valid inspection result'; end if;
  if coalesce(p_sample_size,0)<0 or p_sample_size>v_batch.quantity_produced then raise exception 'Inspection sample size is outside the batch quantity'; end if;
  if jsonb_typeof(coalesce(p_defects,'[]'::jsonb))<>'array' then raise exception 'Defects must be a list'; end if;
  insert into public.quality_inspections(company_id,product_id,production_batch_id,inspector_user_id,result,sample_size,notes,corrective_action)
  values(v_company_id,v_batch.product_id,v_batch.id,auth.uid(),p_result,coalesce(p_sample_size,0),coalesce(trim(p_notes),''),coalesce(trim(p_corrective_action),''))
  returning id into v_inspection_id;
  for v_defect in select value from jsonb_array_elements(coalesce(p_defects,'[]'::jsonb)) loop
    if nullif(trim(v_defect->>'defect_type'),'') is null then raise exception 'Each defect needs a type'; end if;
    insert into public.quality_defects(company_id,product_id,quality_inspection_id,defect_type,quantity,severity,corrective_action)
    values(v_company_id,v_batch.product_id,v_inspection_id,trim(v_defect->>'defect_type'),coalesce(nullif(v_defect->>'quantity','')::numeric,1),coalesce(nullif(v_defect->>'severity',''),'minor'),coalesce(trim(v_defect->>'corrective_action'),''));
  end loop;
  return v_inspection_id;
end;
$$;

create or replace function public.record_equipment_maintenance(
  p_equipment_asset_id uuid,
  p_service_type text,
  p_performed_at date,
  p_next_due date,
  p_maintenance_cost numeric,
  p_downtime_minutes integer,
  p_notes text default ''
)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_company_id uuid;
  v_asset public.equipment_assets%rowtype;
  v_maintenance_id uuid;
begin
  select up.company_id into v_company_id from public.user_profiles up where up.user_id=auth.uid() and up.status='active';
  if v_company_id is null or not app_private.can_produce(v_company_id) then raise exception 'Only Production or Owner can record maintenance'; end if;
  select * into v_asset from public.equipment_assets ea where ea.id=p_equipment_asset_id and ea.company_id=v_company_id for update;
  if not found or not app_private.can_access_product(v_company_id,v_asset.product_id) then raise exception 'Equipment not found or product access denied'; end if;
  if nullif(trim(p_service_type),'') is null or coalesce(p_maintenance_cost,0)<0 or coalesce(p_downtime_minutes,0)<0 then raise exception 'Maintenance details are invalid'; end if;
  insert into public.equipment_maintenance(company_id,product_id,equipment_asset_id,service_type,performed_at,next_due,maintenance_cost,downtime_minutes,notes,performed_by)
  values(v_company_id,v_asset.product_id,v_asset.id,trim(p_service_type),coalesce(p_performed_at,current_date),p_next_due,coalesce(p_maintenance_cost,0),coalesce(p_downtime_minutes,0),coalesce(trim(p_notes),''),auth.uid())
  returning id into v_maintenance_id;
  update public.equipment_assets set last_maintenance_at=coalesce(p_performed_at,current_date),next_maintenance_due=p_next_due,
    status=case when p_next_due is not null and p_next_due<current_date then 'maintenance_due' else 'operational' end,updated_at=now()
  where id=v_asset.id;
  return v_maintenance_id;
end;
$$;

revoke all on function public.record_quality_inspection(uuid,text,numeric,text,text,jsonb) from public,anon;
revoke all on function public.record_equipment_maintenance(uuid,text,date,date,numeric,integer,text) from public,anon;
grant execute on function public.record_quality_inspection(uuid,text,numeric,text,text,jsonb) to authenticated;
grant execute on function public.record_equipment_maintenance(uuid,text,date,date,numeric,integer,text) to authenticated;

revoke update,delete on public.quality_inspections from authenticated;
revoke update,delete on public.quality_defects from authenticated;
grant insert on public.quality_inspections,public.quality_defects to authenticated;

