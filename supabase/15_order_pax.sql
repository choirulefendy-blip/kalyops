-- 2.24 · Jumlah tamu (pax) per bill
alter table public.orders add column if not exists pax int check (pax is null or pax between 1 and 99);
