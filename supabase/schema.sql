-- =============================================================================
-- MotoKm - Esquema inicial para Supabase (PostgreSQL + Auth + RLS)
-- Ejecutar en el SQL Editor de tu proyecto en Supabase.
-- =============================================================================

create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. Perfiles de usuario (vinculados a auth.users)
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  account_type text not null default 'Motociclista'
    check (account_type in ('Motociclista', 'Taller')),
  role text not null default 'user'
    check (role in ('user', 'admin')),
  status text not null default 'Activo'
    check (status in ('Activo', 'Inactivo')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Función auxiliar para evitar recursión en RLS al verificar rol admin
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

-- Trigger para crear perfil automáticamente al registrarse en auth.users
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, account_type)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'account_type', 'Motociclista')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- -----------------------------------------------------------------------------
-- 2. Motocicletas (Garage)
-- -----------------------------------------------------------------------------
create table if not exists public.motorcycles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  brand text not null,
  model text not null,
  year integer not null check (year >= 1950 and year <= 2100),
  plate text not null,
  current_km integer not null default 0 check (current_km >= 0),
  status text not null default 'Al día'
    check (status in ('Al día', 'Revisión cercana', 'Vencido')),
  photo_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_motorcycles_user_id on public.motorcycles(user_id);

-- -----------------------------------------------------------------------------
-- 3. Servicios y mantenimientos
-- -----------------------------------------------------------------------------
create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  motorcycle_id uuid not null references public.motorcycles(id) on delete cascade,
  title text not null,
  category text not null default 'General',
  status text not null default 'Completado'
    check (status in ('Al día', 'Revisión cercana', 'Vencido', 'Completado')),
  due_km integer not null default 0 check (due_km >= 0),
  recorded_km integer not null default 0 check (recorded_km >= 0),
  cost numeric(10, 2) not null default 0,
  service_date date not null default current_date,
  notes text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists idx_services_user_id on public.services(user_id);
create index if not exists idx_services_motorcycle_id on public.services(motorcycle_id);

-- -----------------------------------------------------------------------------
-- 4. Notificaciones / Alertas
-- -----------------------------------------------------------------------------
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  motorcycle_id uuid references public.motorcycles(id) on delete set null,
  title text not null,
  description text not null,
  type text not null default 'info'
    check (type in ('warning', 'alert', 'success', 'info')),
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_notifications_user_id on public.notifications(user_id);

-- -----------------------------------------------------------------------------
-- 5. Talleres (Fase 2)
-- -----------------------------------------------------------------------------
create table if not exists public.workshops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete set null,
  name text not null,
  city text not null default '',
  category text not null,
  address text not null,
  phone text not null default '',
  rating numeric(2, 1) not null default 4.5,
  has_parts boolean not null default false,
  open_now boolean not null default true,
  status text not null default 'Verificado'
    check (status in ('Verificado', 'Pendiente')),
  lat double precision,
  lng double precision,
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 6. Repuestos, ofertas de tiendas y cotizaciones (Fase 2)
-- -----------------------------------------------------------------------------
create table if not exists public.spare_parts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  compatibility text not null,
  stock text not null default 'En stock'
    check (stock in ('En stock', 'Bajo pedido')),
  created_at timestamptz not null default now()
);

create table if not exists public.store_offers (
  id uuid primary key default gen_random_uuid(),
  part_id uuid not null references public.spare_parts(id) on delete cascade,
  workshop_id uuid references public.workshops(id) on delete set null,
  store_name text not null,
  price numeric(10, 2) not null,
  distance text not null default '',
  in_stock boolean not null default true,
  rating numeric(2, 1) not null default 4.5,
  created_at timestamptz not null default now()
);

create table if not exists public.quotes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  part_id uuid references public.spare_parts(id) on delete set null,
  part_name text not null,
  stores_count integer not null default 0,
  best_price numeric(10, 2) not null default 0,
  status text not null default 'Nueva'
    check (status in ('Nueva', 'Enviada', 'Cerrada')),
  created_at timestamptz not null default now()
);

-- =============================================================================
-- Row Level Security (RLS)
-- =============================================================================
alter table public.profiles enable row level security;
alter table public.motorcycles enable row level security;
alter table public.services enable row level security;
alter table public.notifications enable row level security;
alter table public.workshops enable row level security;
alter table public.spare_parts enable row level security;
alter table public.store_offers enable row level security;
alter table public.quotes enable row level security;

-- Profiles
create policy "Users view own profile or admin views all"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());

create policy "Users update own profile or admin updates all"
  on public.profiles for update
  using (auth.uid() = id or public.is_admin())
  with check (auth.uid() = id or public.is_admin());

-- Motorcycles
create policy "Users manage own motorcycles or admin all"
  on public.motorcycles for all
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());

-- Services
create policy "Users manage own services or admin all"
  on public.services for all
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());

-- Notifications
create policy "Users manage own notifications or admin all"
  on public.notifications for all
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());

-- Workshops (lectura pública de verificados; gestión para admins o dueños)
create policy "Anyone can view verified workshops or admin all"
  on public.workshops for select
  using (status = 'Verificado' or auth.uid() = owner_id or public.is_admin());

create policy "Admins manage workshops"
  on public.workshops for all
  using (public.is_admin())
  with check (public.is_admin());

-- Spare parts & store offers (lectura pública; escritura admin)
create policy "Anyone can view spare parts"
  on public.spare_parts for select
  using (true);

create policy "Admins manage spare parts"
  on public.spare_parts for all
  using (public.is_admin())
  with check (public.is_admin());

create policy "Anyone can view store offers"
  on public.store_offers for select
  using (true);

create policy "Admins manage store offers"
  on public.store_offers for all
  using (public.is_admin())
  with check (public.is_admin());

-- Quotes
create policy "Users manage own quotes or admin all"
  on public.quotes for all
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());
