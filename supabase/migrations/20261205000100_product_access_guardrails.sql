-- Product grants are scoped to existing company users and products.
alter table public.user_product_access
  add constraint user_product_access_member_fkey
    foreign key (user_id, company_id)
    references public.user_profiles(user_id, company_id)
    on delete cascade,
  add constraint user_product_access_product_fkey
    foreign key (product_id, company_id)
    references public.products(id, company_id)
    on delete cascade;

-- Products are paused or retired to preserve their historical relationships.
revoke delete on public.products from authenticated;

