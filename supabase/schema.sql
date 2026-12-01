-- NOTA: este archivo es el esquema inicial. El estado actual (obras + ejemplares) lo define migracion-obras-ejemplares.sql, que se aplicó encima.
-- Take a Book (TAB): esquema para Supabase (solo libros, proyecto independiente de StockLab)
-- Ejecutar en el SQL Editor del proyecto "take-a-book".
-- Ingreso: @utec.edu.uy (docentes/colaboradores) y @estudiantes.utec.edu.uy (estudiantes).

-- ============================================================
-- 1. Tablas
-- ============================================================

create table if not exists public.perfiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  email       text unique not null,
  nombre      text,
  rol         text not null default 'estudiante'
              check (rol in ('admin', 'gestion', 'docente', 'estudiante')),
  created_at  timestamptz not null default now()
);

create table if not exists public.libros (
  id          uuid primary key default gen_random_uuid(),
  codigo      text unique not null,
  titulo      text not null,
  autor       text,
  estado      text not null default 'disponible'
              check (estado in ('disponible', 'prestado', 'reparacion', 'baja')),
  created_at  timestamptz not null default now()
);

create table if not exists public.peticiones (
  id                   uuid primary key default gen_random_uuid(),
  solicitante_id       uuid not null references public.perfiles(id) on delete cascade,
  libro_id             uuid not null references public.libros(id) on delete cascade,
  motivo               text,
  fecha_retiro         date not null,
  fecha_devolucion     date not null,
  estado               text not null default 'solicitado'
                       check (estado in ('solicitado', 'aprobado', 'rechazado', 'entregado', 'devuelto')),
  comentario_gestion   text,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  check (fecha_devolucion >= fecha_retiro)
);

create table if not exists public.movimientos (
  id              uuid primary key default gen_random_uuid(),
  peticion_id     uuid references public.peticiones(id) on delete set null,
  libro_id        uuid not null references public.libros(id) on delete cascade,
  accion          text not null
                  check (accion in ('aprobado', 'rechazado', 'entregado', 'devuelto', 'reparacion', 'baja')),
  realizado_por   uuid references public.perfiles(id),
  observaciones   text,
  created_at      timestamptz not null default now()
);

-- ============================================================
-- 2. Funciones auxiliares
-- ============================================================

create or replace function public.rol_actual()
returns text
language sql
security definer
set search_path = public
stable
as $$
  select rol from public.perfiles where id = auth.uid();
$$;

create or replace function public.crear_perfil_nuevo()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  correo text := lower(new.email);
  rol_inicial text;
begin
  -- @utec.edu.uy = docentes y colaboradores; @estudiantes.utec.edu.uy = estudiantes.
  -- Gestion (secretaria) y admin se asignan a mano desde la tabla perfiles.
  if correo like '%@estudiantes.utec.edu.uy' then
    rol_inicial := 'estudiante';
  elsif correo like '%@utec.edu.uy' then
    rol_inicial := 'docente';
  else
    raise exception 'Solo se permiten correos institucionales de UTEC';
  end if;

  insert into public.perfiles (id, email, nombre, rol)
  values (new.id, correo, new.raw_user_meta_data->>'full_name', rol_inicial);

  return new;
end;
$$;

drop trigger if exists al_crear_usuario on auth.users;
create trigger al_crear_usuario
  after insert on auth.users
  for each row execute function public.crear_perfil_nuevo();

create or replace function public.tocar_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists peticiones_updated_at on public.peticiones;
create trigger peticiones_updated_at
  before update on public.peticiones
  for each row execute function public.tocar_updated_at();

-- ============================================================
-- 3. Vista de disponibilidad (sin datos personales)
-- ============================================================

create or replace view public.disponibilidad as
  select codigo, titulo, autor, estado
  from public.libros;

grant select on public.disponibilidad to authenticated;

-- ============================================================
-- 4. Row Level Security
-- ============================================================

alter table public.perfiles    enable row level security;
alter table public.libros      enable row level security;
alter table public.peticiones  enable row level security;
alter table public.movimientos enable row level security;

create policy "perfiles: ver propio o gestion"
  on public.perfiles for select to authenticated
  using (id = auth.uid() or public.rol_actual() in ('admin', 'gestion'));

create policy "perfiles: admin cambia roles"
  on public.perfiles for update to authenticated
  using (public.rol_actual() = 'admin')
  with check (public.rol_actual() = 'admin');

create policy "libros: ver"
  on public.libros for select to authenticated
  using (true);

create policy "libros: gestionar"
  on public.libros for all to authenticated
  using (public.rol_actual() in ('admin', 'gestion'))
  with check (public.rol_actual() in ('admin', 'gestion'));

create policy "peticiones: ver propias o gestion"
  on public.peticiones for select to authenticated
  using (solicitante_id = auth.uid() or public.rol_actual() in ('admin', 'gestion'));

create policy "peticiones: crear propias"
  on public.peticiones for insert to authenticated
  with check (
    solicitante_id = auth.uid()
    and estado = 'solicitado'
    and public.rol_actual() in ('docente', 'estudiante')
  );

create policy "peticiones: gestion resuelve"
  on public.peticiones for update to authenticated
  using (public.rol_actual() in ('admin', 'gestion'))
  with check (public.rol_actual() in ('admin', 'gestion'));

create policy "movimientos: gestion"
  on public.movimientos for all to authenticated
  using (public.rol_actual() in ('admin', 'gestion'))
  with check (public.rol_actual() in ('admin', 'gestion'));

-- Permisos de tabla para usuarios con sesión (las políticas RLS acotan el acceso real)
grant usage on schema public to authenticated;
grant select, update on public.perfiles to authenticated;
grant select, insert, update, delete on public.libros to authenticated;
grant select, insert, update on public.peticiones to authenticated;
grant select, insert on public.movimientos to authenticated;
grant select on public.disponibilidad to authenticated;
grant usage, select on all sequences in schema public to authenticated;
