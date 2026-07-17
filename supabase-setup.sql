-- ═══════════════════════════════════════════════════════════════
-- RECO+ — Configuración de Supabase para puntos sugeridos
-- ═══════════════════════════════════════════════════════════════
-- Instrucciones:
-- 1. Entra a tu proyecto en supabase.com/dashboard
-- 2. Ve a "SQL Editor" en el menú lateral
-- 3. Pega TODO este archivo y dale a "Run"
-- 4. Listo: la tabla, seguridad y permisos quedan configurados.
-- ═══════════════════════════════════════════════════════════════

-- Tabla de puntos sugeridos por la comunidad
create table if not exists puntos_sugeridos (
  id bigint generated always as identity primary key,
  name text not null,
  type text not null check (type in ('reciclaje', 'donacion', 'acopio')),
  address text not null,
  lat double precision not null,
  lng double precision not null,
  materials text[] not null default '{}',
  material_icons text[] not null default '{}',
  comments text default '',
  approx_location boolean default false,
  rating numeric default 0,
  review_count integer default 0,
  created_at timestamptz not null default now()
);

-- Habilitar Row Level Security (RLS): control fino de qué puede
-- hacer cada visitante del sitio (que usa la "anon key" pública).
alter table puntos_sugeridos enable row level security;

-- Permitir que CUALQUIERA pueda LEER los puntos (para que se vean
-- en el mapa de todos los visitantes, sin necesitar login).
create policy "Cualquiera puede leer puntos"
  on puntos_sugeridos for select
  to anon
  using (true);

-- Permitir que CUALQUIERA pueda INSERTAR nuevos puntos (para que el
-- modal "Sugerir un punto" funcione sin necesitar login). Nota: esto
-- significa que cualquier visitante puede añadir puntos directamente,
-- igual que en el diseño actual del sitio (no hay panel de admin ni
-- moderación previa). Si más adelante quieres revisar antes de
-- publicar, se puede añadir una columna "aprobado boolean default false"
-- y cambiar la policy de lectura para filtrar por "aprobado = true".
create policy "Cualquiera puede sugerir puntos"
  on puntos_sugeridos for insert
  to anon
  with check (true);

-- Índice para ordenar por fecha de sugerencia rápidamente
create index if not exists idx_puntos_created_at on puntos_sugeridos (created_at desc);