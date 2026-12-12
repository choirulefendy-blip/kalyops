-- 2.24 · Daftar transaksi: nama reservasi ikut tampil dan bisa dicari; bank EDC (ref) ikut dikirim.
do $mig$
declare d text;
begin
  select pg_get_functiondef('public.trx_list(text, date, date, text, text, text, text, int, timestamptz)'::regprocedure) into d;
  if position('res_name' in d) > 0 then return; end if;
  if position('''customer'', o.customer_name,' in d) = 0 or position('''card'', p.card_id)' in d) = 0
     or position('or o.customer_name ilike ''%'' || v_q || ''%''' in d) = 0 then raise exception 'trx_list tidak sesuai pola'; end if;
  d := replace(d, '''customer'', o.customer_name,', '''customer'', o.customer_name, ''res_name'', (select r.name from reservations r where r.id = o.reservation_id or r.order_id = o.id limit 1),');
  d := replace(d, '''card'', p.card_id)', '''card'', p.card_id, ''ref'', nullif(p.ref, ''''))');
  d := replace(d, 'or o.customer_name ilike ''%'' || v_q || ''%''', 'or o.customer_name ilike ''%'' || v_q || ''%'' or exists (select 1 from reservations r where (r.id = o.reservation_id or r.order_id = o.id) and r.name ilike ''%'' || v_q || ''%'')');
  execute d;
end $mig$;

-- Invoice yang dibuat otomatis dari bill reservasi tetap menampilkan waktu DP
do $mig$
declare d text;
begin
  select pg_get_functiondef('public.public_invoice(uuid)'::regprocedure) into d;
  if position('from reservations where id = v.reservation_id)' in d) = 0 then return; end if;
  d := replace(d, 'from reservations where id = v.reservation_id)', 'from reservations where id = coalesce(v.reservation_id, (select reservation_id from orders where id = v.order_id)))');
  execute d;
end $mig$;
