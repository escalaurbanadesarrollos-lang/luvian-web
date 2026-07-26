-- ============================================================
-- LUVIAN — Esquema inicial de base de datos
-- Ejecutar en el SQL Editor de Supabase, en este orden:
--   0001_schema.sql
--   0002_storage.sql
--   0003_rls_policies.sql
--   0004_seed_data.sql   (opcional, datos reales existentes)
-- ============================================================

create extension if not exists "uuid-ossp";

-- ------------------------------------------------------------
-- ADMIN USERS
-- Vincula usuarios de Supabase Auth con un rol de panel.
-- No se guarda ninguna contraseña acá: la autenticación la
-- resuelve Supabase Auth (auth.users). Esta tabla solo dice
-- "este uid tiene permiso para administrar y con qué rol".
-- ------------------------------------------------------------
create table if not exists public.admin_users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  role text not null default 'editor' check (role in ('administrador','editor')),
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- PROPIEDADES
-- ------------------------------------------------------------
create table if not exists public.properties (
  id uuid primary key default uuid_generate_v4(),
  slug text unique not null,
  titulo text not null,
  categoria text not null check (categoria in ('lote','vivienda','nave')),
  ubicacion text,
  superficie text,
  precio numeric,
  moneda text not null default 'USD' check (moneda in ('USD','ARS')),
  precio_nota text,
  estado text not null default 'disponible'
    check (estado in ('disponible','preventa','reservado','vendido')),
  oferta boolean not null default false,
  descripcion_corta text,
  descripcion_completa text,
  features jsonb not null default '[]',
  imagenes jsonb not null default '[]',       -- [{url, path, orden, portada}]
  video_youtube text,
  tour360 text,
  lat double precision,
  lng double precision,
  publicado boolean not null default false,
  orden int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_properties_publicado on public.properties(publicado);
create index if not exists idx_properties_categoria on public.properties(categoria);
create index if not exists idx_properties_slug on public.properties(slug);

-- ------------------------------------------------------------
-- OPORTUNIDADES (antes hardcodeadas en el HTML)
-- ------------------------------------------------------------
create table if not exists public.oportunidades (
  id uuid primary key default uuid_generate_v4(),
  titulo text not null,
  medidas text,
  precio_lista text,
  precio_oportunidad text,
  financiacion text,
  publicado boolean not null default true,
  orden int not null default 0,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- LANZAMIENTOS (antes hardcodeados, con imágenes de stock)
-- ------------------------------------------------------------
create table if not exists public.lanzamientos (
  id uuid primary key default uuid_generate_v4(),
  titulo text not null,
  descripcion text,
  imagen_url text,
  status text default 'nuevo',
  precio numeric,
  moneda text default 'USD',
  unidades int,
  vendidas int default 0,
  entrega text,
  meta jsonb not null default '[]',
  hero boolean not null default false,
  publicado boolean not null default true,
  orden int not null default 0,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- EVENTOS
-- ------------------------------------------------------------
create table if not exists public.eventos (
  id uuid primary key default uuid_generate_v4(),
  titulo text not null,
  fecha date,
  lugar text,
  descripcion text,
  publicado boolean not null default true,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- TESTIMONIOS
-- ------------------------------------------------------------
create table if not exists public.testimonios (
  id uuid primary key default uuid_generate_v4(),
  nombre text not null,
  texto text not null,
  estrellas int not null default 5 check (estrellas between 1 and 5),
  publicado boolean not null default true,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- CONFIGURACIÓN DEL SITIO (clave/valor — reemplaza
-- luvian_config, luvian_social, luvian_brand)
-- ------------------------------------------------------------
create table if not exists public.site_settings (
  key text primary key,
  value jsonb not null default '{}',
  updated_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- MÓDULOS CRM (admin_luvian.html): mensajes, citas, presupuestos,
-- subcategorías. Antes en localStorage, ahora en Supabase.
-- ------------------------------------------------------------
create table if not exists public.mensajes (
  id uuid primary key default uuid_generate_v4(),
  nombre text,
  email text,
  telefono text,
  interes text,
  mensaje text,
  propiedad_id uuid references public.properties(id) on delete set null,
  leido boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.citas (
  id uuid primary key default uuid_generate_v4(),
  cliente text not null,
  telefono text,
  tipo text,
  propiedad text,
  fecha date,
  hora text,
  estado text not null default 'pendiente' check (estado in ('pendiente','confirmada','cancelada')),
  notas text,
  created_at timestamptz not null default now()
);

create table if not exists public.presupuestos (
  id uuid primary key default uuid_generate_v4(),
  cliente text not null,
  email text,
  concepto text,
  items jsonb not null default '[]',
  total numeric not null default 0,
  moneda text not null default 'USD',
  estado text not null default 'borrador' check (estado in ('borrador','enviado','aceptado','rechazado')),
  created_at timestamptz not null default now()
);

create table if not exists public.subcategorias (
  id uuid primary key default uuid_generate_v4(),
  parent text not null check (parent in ('lote','vivienda','nave')),
  nombre text not null,
  descripcion text,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------
-- Trigger genérico updated_at
-- ------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_properties_updated_at on public.properties;
create trigger trg_properties_updated_at
  before update on public.properties
  for each row execute function public.set_updated_at();
