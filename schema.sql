-- ============================================================
-- KB STATUS SOCIAL MEDIA · Krab-e — Schema Supabase
-- Ejecutar en: SQL Editor de tu proyecto Supabase (una sola vez)
-- Prefijo kb_ para no chocar con tus otras tablas.
-- ============================================================

-- 1) Miembros (lista blanca). rol: 'admin' | 'editor' | 'lector'
create table if not exists kb_members (
  email text primary key,
  nombre text default '',
  rol text not null default 'editor' check (rol in ('admin','editor','lector')),
  created_at timestamptz default now()
);

-- 2) Meses. id formato 'YYYY-MM'
create table if not exists kb_months (
  id text primary key,
  nombre text not null,
  semana int not null default 1,
  fecha text default '',
  er_base numeric not null default 0.009,
  cerrado boolean not null default false,
  updated_at timestamptz default now()
);

-- 3) Clientes por mes (una fila = un cliente en un mes)
create table if not exists kb_clients (
  id uuid primary key default gen_random_uuid(),
  month_id text not null references kb_months(id) on delete cascade,
  cuenta text not null,
  ingreso text default '',
  mes_servicio text default '',
  onboarding boolean default false,
  ig_real numeric, ig_obj numeric,
  fb_real numeric, fb_obj numeric,
  st_real numeric, st_obj numeric,
  promo_real numeric, promo_pres numeric, moneda text default 'AR$',
  seg_real numeric, seg_obj numeric,
  er numeric,
  fact_social text default '',
  semaforo text not null default 'OK' check (semaforo in ('OK','WA','RU','FLAT')),
  com_sit text default '', com_acc text default '', com_imp text default '',
  dis_sit text default '', dis_acc text default '', dis_imp text default '',
  orden int default 0,
  updated_at timestamptz default now(),
  updated_by text default ''
);
create index if not exists kb_clients_month on kb_clients(month_id);

-- 4) Semáforo de equipo por mes
create table if not exists kb_team (
  id uuid primary key default gen_random_uuid(),
  month_id text not null references kb_months(id) on delete cascade,
  nombre text not null,
  personal int, laboral int,
  updated_at timestamptz default now()
);
create index if not exists kb_team_month on kb_team(month_id);

-- ============================================================
-- SEGURIDAD (RLS): solo emails en kb_members pueden leer;
-- editar solo 'editor' y 'admin'; kb_members la administra 'admin'.
-- ============================================================
create or replace function kb_email() returns text language sql stable as
$$ select coalesce(auth.jwt() ->> 'email', '') $$;

create or replace function kb_is_member() returns boolean language sql stable security definer as
$$ select exists(select 1 from kb_members where email = kb_email()) $$;

create or replace function kb_can_edit() returns boolean language sql stable security definer as
$$ select exists(select 1 from kb_members where email = kb_email() and rol in ('admin','editor')) $$;

create or replace function kb_is_admin() returns boolean language sql stable security definer as
$$ select exists(select 1 from kb_members where email = kb_email() and rol = 'admin') $$;

alter table kb_members enable row level security;
alter table kb_months  enable row level security;
alter table kb_clients enable row level security;
alter table kb_team    enable row level security;

drop policy if exists kb_members_sel on kb_members;
create policy kb_members_sel on kb_members for select using (kb_is_member());
drop policy if exists kb_members_all on kb_members;
create policy kb_members_all on kb_members for all using (kb_is_admin()) with check (kb_is_admin());

drop policy if exists kb_months_sel on kb_months;
create policy kb_months_sel on kb_months for select using (kb_is_member());
drop policy if exists kb_months_mod on kb_months;
create policy kb_months_mod on kb_months for all using (kb_can_edit()) with check (kb_can_edit());

drop policy if exists kb_clients_sel on kb_clients;
create policy kb_clients_sel on kb_clients for select using (kb_is_member());
drop policy if exists kb_clients_mod on kb_clients;
create policy kb_clients_mod on kb_clients for all using (kb_can_edit()) with check (kb_can_edit());

drop policy if exists kb_team_sel on kb_team;
create policy kb_team_sel on kb_team for select using (kb_is_member());
drop policy if exists kb_team_mod on kb_team;
create policy kb_team_mod on kb_team for all using (kb_can_edit()) with check (kb_can_edit());

-- ============================================================
-- TIEMPO REAL: publicar cambios de las tablas kb_*
-- ============================================================
do $$ begin
  alter publication supabase_realtime add table kb_months;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table kb_clients;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table kb_team;
exception when duplicate_object then null; end $$;

-- ============================================================
-- PRIMER ADMIN (vos). Después agregás al resto desde la app.
-- ============================================================
insert into kb_members(email,nombre,rol) values ('erick@krab-e.com','Erick','admin')
on conflict (email) do update set rol='admin';
