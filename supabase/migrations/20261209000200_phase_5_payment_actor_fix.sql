-- Use the recorded_by column on sales_payments (supplier_payments use created_by).
create or replace function app_private.account_sale_payment()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_cash_key text;
begin
  v_cash_key:=case new.payment_method when 'bank' then 'bank' when 'mobile_money' then 'mobile_money' else 'cash' end;
  perform app_private.post_accounting_entry(new.company_id,'sale_payment',new.id,'payment',new.paid_at::date,coalesce(new.reference,''),'Customer payment for sale',
    jsonb_build_array(jsonb_build_object('account_key',v_cash_key,'product_id',new.product_id,'debit',new.amount,'credit',0,'description','Customer payment received'),jsonb_build_object('account_key','accounts_receivable','product_id',new.product_id,'debit',0,'credit',new.amount,'description','Receivable settled')),new.recorded_by);
  return new;
end $$;

-- The migration-time backfill has completed; remove its helper to avoid reusing stale code.
drop function app_private.backfill_accounting_sources();

