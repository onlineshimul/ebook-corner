-- Run once in Supabase SQL Editor.
create table if not exists public.shop_orders (
 id uuid primary key default gen_random_uuid(),
 customer text not null, phone text not null, method text not null,
 trx text not null, items jsonb not null, total numeric not null,
 status text not null default 'Pending' check (status in ('Pending','Paid','Cancelled')),
 created_at timestamptz not null default now()
);
alter table public.shop_orders enable row level security;
revoke all on public.shop_orders from anon, authenticated;
grant select, update on public.shop_orders to authenticated;
create policy shop_orders_admin on public.shop_orders for all to authenticated
 using (exists(select 1 from public.admins where user_id=auth.uid()))
 with check (exists(select 1 from public.admins where user_id=auth.uid()));
create or replace function public.place_shop_order(p_customer text,p_phone text,p_method text,p_trx text,p_ids jsonb)
returns uuid language plpgsql security definer set search_path=public,pg_temp as $$
declare v_id uuid; v_items jsonb; v_total numeric; v_count int;
begin
 if p_customer is null or length(trim(p_customer)) not between 1 and 120 or p_phone is null or p_phone !~ '^01[0-9]{9}$' or p_method is null or p_method not in ('bKash','Nagad','Rocket','Upay') or p_trx is null or length(trim(p_trx)) not between 1 and 100 then raise exception 'Invalid order information'; end if;
 if p_ids is null or jsonb_typeof(p_ids) <> 'array' then raise exception 'Invalid cart'; end if;
 if jsonb_array_length(p_ids) not between 1 and 100 then raise exception 'Invalid cart'; end if;
 select count(*),coalesce(sum(p.price),0),jsonb_agg(jsonb_build_object('id',p.id,'name',p.name,'price',p.price))
 into v_count,v_total,v_items from public.products p
 where p.id::text in (select jsonb_array_elements_text(p_ids)) and p.active is true and p.price>0;
 if v_count <> jsonb_array_length(p_ids) then raise exception 'Book unavailable or duplicate'; end if;
 insert into public.shop_orders(customer,phone,method,trx,items,total)
 values(trim(p_customer),p_phone,p_method,trim(p_trx),v_items,v_total) returning id into v_id;
 return v_id;
end; $$;
revoke all on function public.place_shop_order(text,text,text,text,jsonb) from public;
grant execute on function public.place_shop_order(text,text,text,text,jsonb) to anon,authenticated;
