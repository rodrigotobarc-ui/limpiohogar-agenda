-- LimpioHogar Agenda: esquema consolidado (14-12-2026)
create table public.trabajadoras (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id),
  nombre text not null,
  apellido text not null,
  telefono text not null,
  estado_migratorio text not null default 'no_informado',
  activa boolean not null default true,
  notas text,
  metro_cercano text,
  banco_nombre_titular text,
  banco_rut text,
  banco text,
  banco_tipo_cuenta text,
  banco_numero_cuenta text,
  banco_correo text,
  created_at timestamptz not null default now()
);

create table public.clientes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id),
  nombre text not null,
  apellido text not null,
  telefono text not null,
  email text,
  direccion text not null,
  comuna text not null,
  tipo text not null default 'casa',
  notas text,
  activo boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.servicios (
  id uuid primary key default gen_random_uuid(),
  trabajadora_id uuid not null references public.trabajadoras(id) on delete restrict,
  cliente_id uuid not null references public.clientes(id) on delete restrict,
  fecha date not null,
  hora time not null,
  plan text not null default 'basico',
  estado text not null default 'pendiente',
  monto_total integer not null,
  monto_trabajadora integer not null,
  monto_agencia integer not null,
  notas text,
  created_at timestamptz not null default now()
);

create table public.pagos (
  id uuid primary key default gen_random_uuid(),
  servicio_id uuid not null references public.servicios(id) on delete cascade,
  fecha_pago date not null,
  monto integer not null,
  tipo text not null,
  confirmado boolean not null default false,
  notas text,
  created_at timestamptz not null default now()
);

create index idx_servicios_fecha on public.servicios(fecha);
create index idx_servicios_trabajadora on public.servicios(trabajadora_id);
create index idx_servicios_cliente on public.servicios(cliente_id);
create index idx_pagos_servicio on public.pagos(servicio_id);
create index idx_pagos_fecha on public.pagos(fecha_pago);
create index idx_trabajadoras_user_id on public.trabajadoras(user_id);
create index idx_clientes_user_id on public.clientes(user_id);

create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin', false);
$$;

alter table public.trabajadoras enable row level security;
alter table public.clientes enable row level security;
alter table public.servicios enable row level security;
alter table public.pagos enable row level security;

create policy "trabajadoras_admin" on public.trabajadoras for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "clientes_admin" on public.clientes for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "servicios_admin" on public.servicios for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "pagos_admin" on public.pagos for all to authenticated using (public.is_admin()) with check (public.is_admin());

revoke all on public.trabajadoras, public.clientes, public.servicios, public.pagos from anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.trabajadoras, public.clientes, public.servicios, public.pagos to authenticated;
