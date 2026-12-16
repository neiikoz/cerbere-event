-- Cerbère Event : schéma multi-sociétés avec RLS
create table companies(id uuid primary key default gen_random_uuid(), name text not null, logo_url text, tva numeric default 20,
  plan_status text default 'trial', stripe_customer text, created_at timestamptz default now());
create table members(company_id uuid references companies on delete cascade, user_id uuid references auth.users on delete cascade,
  role text check (role in ('admin','benevole')) not null, primary key(company_id,user_id));
create or replace function my_role(c uuid) returns text language sql stable security definer as
 $$ select role from members where company_id=c and user_id=auth.uid() $$;
create table items(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade,
  ref text, name text not null, cat text, qty int default 1, out int default 0, maint int default 0, price numeric default 0, note text, photo_url text, public boolean default true);
create table moves(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade,
  item_id uuid references items, type text, qty int, who text, by uuid default auth.uid(), ts timestamptz default now());
create table quotes(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade,
  number text, client text, event text, start date, "end" date, lines jsonb, discount numeric default 0, tva boolean default true, status text default 'brouillon', ts timestamptz default now());
create table packs(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade,
  name text, audience text, price numeric, includes text[], photo_url text);
create table events(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade,
  title text, date date, time text, place text, ticket numeric default 0, capacity int default 0, lineup text, note text);
create table shifts(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade,
  event_id uuid references events on delete cascade, role text, start text, "end" text, needed int default 1);
create table signups(shift_id uuid references shifts on delete cascade, user_id uuid default auth.uid(), primary key(shift_id,user_id));
create table counts(event_id uuid references events on delete cascade, user_id uuid default auth.uid(), n int default 0, primary key(event_id,user_id));
create table bar_products(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade, name text, price numeric, stock int default 0);
create table bar_sales(day date, product_id uuid references bar_products on delete cascade, user_id uuid default auth.uid(), n int default 0, primary key(day,product_id,user_id));
create table messages(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade, channel text, user_id uuid default auth.uid(), text text, ts timestamptz default now());
create table requests(id uuid primary key default gen_random_uuid(), company_id uuid not null references companies on delete cascade, name text, contact text, payload jsonb, ts timestamptz default now()); -- demandes clients
create table audit_log(id bigserial primary key, company_id uuid not null, user_id uuid default auth.uid(), action text, detail jsonb, ts timestamptz default now()); -- visible admin seulement

do $$ declare t text; begin
 foreach t in array array['companies','members','items','moves','quotes','packs','events','shifts','signups','counts','bar_products','bar_sales','messages','requests','audit_log'] loop
  execute format('alter table %I enable row level security',t); end loop; end $$;

-- admin : tout dans sa société
do $$ declare t text; begin
 foreach t in array array['items','moves','quotes','packs','events','shifts','bar_products','messages','requests','audit_log'] loop
  execute format('create policy admin_all on %I for all using (my_role(company_id)=''admin'') with check (my_role(company_id)=''admin'')',t); end loop; end $$;
-- bénévole : lecture agenda, bar, chat ; écriture de ses propres lignes
create policy b_events on events for select using (my_role(company_id) in ('admin','benevole'));
create policy b_shifts on shifts for select using (my_role(company_id) in ('admin','benevole'));
create policy b_bar on bar_products for select using (my_role(company_id) in ('admin','benevole'));
create policy b_msg_r on messages for select using (my_role(company_id) in ('admin','benevole'));
create policy b_msg_w on messages for insert with check (my_role(company_id) in ('admin','benevole') and user_id=auth.uid());
-- client (anonyme) : catalogue public, packs, événements
create policy pub_items on items for select using (public);
create policy pub_packs on packs for select using (true);
create policy pub_events on events for select using (true);
create policy pub_req on requests for insert with check (true);
-- membres
create policy m_self on members for select using (user_id=auth.uid() or my_role(company_id)='admin');
create policy c_member on companies for select using (my_role(id) is not null);
