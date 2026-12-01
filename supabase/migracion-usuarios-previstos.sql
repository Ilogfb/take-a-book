-- Usuarios pre-registrados: el admin carga correo + nombre + rol antes del primer ingreso.
-- Al crearse la cuenta (primer ingreso), el trigger aplica ese rol y nombre y borra la fila.
create table if not exists public.usuarios_previstos (
  email text primary key check (email = lower(email)),
  nombre text,
  rol text not null check (rol in ('admin','gestion','docente','estudiante')),
  created_at timestamptz not null default now()
);
alter table public.usuarios_previstos enable row level security;
drop policy if exists "previstos: admin" on public.usuarios_previstos;
create policy "previstos: admin" on public.usuarios_previstos for all to authenticated
  using (public.rol_actual() = 'admin') with check (public.rol_actual() = 'admin');
grant select, insert, update, delete on public.usuarios_previstos to authenticated;

create or replace function public.crear_perfil_nuevo()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  correo text := lower(new.email);
  rol_inicial text;
  nombre_inicial text := new.raw_user_meta_data->>'full_name';
  previo public.usuarios_previstos%rowtype;
begin
  if correo like '%@estudiantes.utec.edu.uy' then rol_inicial := 'estudiante';
  elsif correo like '%@utec.edu.uy' then rol_inicial := 'docente';
  else raise exception 'Solo se permiten correos institucionales de UTEC';
  end if;

  select * into previo from public.usuarios_previstos where email = correo;
  if found then
    rol_inicial := previo.rol;
    nombre_inicial := coalesce(previo.nombre, nombre_inicial);
    delete from public.usuarios_previstos where email = correo;
  end if;

  insert into public.perfiles (id, email, nombre, rol) values (new.id, correo, nombre_inicial, rol_inicial);
  return new;
end;
$$;
select 'ok' as resultado;
