-- Receipt deletion was added in error. Remove the RPC so it cannot be called
-- directly through Supabase, not just hidden from the interface.
drop function if exists public.delete_goods_receipt(uuid, uuid);

