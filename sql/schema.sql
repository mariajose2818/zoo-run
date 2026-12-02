-- Zoo Run - Esquema de la base de datos (Supabase / PostgreSQL)
-- Ejecutar completo en Supabase: SQL Editor -> New query -> pegar -> Run.

create table public.jugadores (
  id_jugador uuid primary key,
  alias text not null check (char_length(alias) between 3 and 12),
  fecha_registro timestamptz not null default now()
);

create table public.partidas (
  id_partida uuid primary key,
  id_jugador uuid not null references public.jugadores(id_jugador),
  id_jugador_2 uuid references public.jugadores(id_jugador),
  modo smallint not null check (modo in (1, 2)),
  animal_1 text not null check (animal_1 in ('gato','pinguino','vaca','abeja','cerdo')),
  animal_2 text check (animal_2 in ('gato','pinguino','vaca','abeja','cerdo')),
  distancia_1 integer not null check (distancia_1 between 0 and 99999),
  distancia_2 integer check (distancia_2 between 0 and 99999),
  bonos integer not null default 0 check (bonos between 0 and 5000 and bonos % 50 = 0),
  puntuacion_total integer generated always as
    (distancia_1 + coalesce(distancia_2, 0) + bonos) stored,
  nivel_alcanzado integer not null default 0 check (nivel_alcanzado between 0 and 400),
  semilla bigint,
  duracion_s numeric(8,2) not null check (duracion_s > 0),
  fecha_partida timestamptz not null default now(),
  constraint jugadores_distintos check (id_jugador_2 is null or id_jugador_2 <> id_jugador),
  constraint modo_coherente check (
    (modo = 1 and id_jugador_2 is null and distancia_2 is null and animal_2 is null)
    or (modo = 2 and id_jugador_2 is not null and distancia_2 is not null and animal_2 is not null)),
  constraint velocidad_posible check (
    distancia_1 <= 12 * duracion_s + 5
    and (distancia_2 is null or distancia_2 <= 12 * duracion_s + 5))
);

create or replace view public.ranking with (security_invoker = true) as
select distinct on (p.modo, lower(j1.alias), lower(coalesce(j2.alias, '')))
  p.id_partida, p.modo, j1.alias as alias_1, j2.alias as alias_2,
  p.distancia_1, p.distancia_2, p.bonos, p.puntuacion_total, p.fecha_partida
from public.partidas p
join public.jugadores j1 on j1.id_jugador = p.id_jugador
left join public.jugadores j2 on j2.id_jugador = p.id_jugador_2
order by p.modo, lower(j1.alias), lower(coalesce(j2.alias, '')),
  p.puntuacion_total desc, p.fecha_partida asc;

alter table public.jugadores enable row level security;
alter table public.partidas enable row level security;

create policy insertar_jugadores on public.jugadores for insert to anon with check (true);
create policy leer_jugadores on public.jugadores for select to anon using (true);
create policy insertar_partidas on public.partidas for insert to anon with check (true);
create policy leer_partidas on public.partidas for select to anon using (true);

revoke update, delete on public.jugadores, public.partidas from anon, authenticated;
grant select on public.ranking to anon;
