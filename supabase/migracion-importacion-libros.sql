alter table public.libros add column if not exists area text, add column if not exists tipo text, add column if not exists origen text;
create table if not exists public.prestamos_previos (
  libro_id uuid primary key references public.libros(id) on delete cascade,
  detalle text not null
);
alter table public.prestamos_previos enable row level security;
drop policy if exists "prestamos_previos: solo gestion" on public.prestamos_previos;
create policy "prestamos_previos: solo gestion" on public.prestamos_previos for all
  using (public.rol_actual() in ('admin','gestion')) with check (public.rol_actual() in ('admin','gestion'));
grant select, insert, update, delete on public.prestamos_previos to authenticated;
