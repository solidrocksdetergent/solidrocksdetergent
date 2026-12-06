alter table public.equipment_assets drop constraint if exists equipment_assets_company_id_asset_tag_key;
create unique index if not exists equipment_assets_tag_unique_idx
  on public.equipment_assets(company_id,asset_tag) where asset_tag<>'';

