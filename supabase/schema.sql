-- FDF Pointtavle (rimmen17.github.io/fdf-pointtavle).
-- Lives in the shared Krarim project (rdabjsryzearizqbafpu) beside the other sites.
-- Adds only fdf_* tables and one function; touches nothing the other sites use.
-- Access: everyone (no login) reads the teams; only accounts in fdf_admins (Niklas) add, rename, score and delete teams.
-- Changes are pushed live to open pages through Supabase Realtime.
-- Niklas' login (niklas@fdf.example) is made first in the dashboard: Authentication, Add user.

begin;

do $$ begin
  if not exists (select 1 from auth.users where email = 'niklas@fdf.example') then
    raise exception 'Niklas'' login niklas@fdf.example not found; nothing created';
  end if;
end $$;

create table public.fdf_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create or replace function public.fdf_is_admin() returns boolean
  language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.fdf_admins where user_id = auth.uid()) $$;
revoke all on function public.fdf_is_admin() from public, anon;
grant execute on function public.fdf_is_admin() to authenticated;

create table public.fdf_hold (
  id bigint generated always as identity primary key,
  navn text not null check (length(btrim(navn)) between 1 and 40),
  point integer not null default 0 check (point between -100000 and 100000),
  updated_at timestamptz not null default now()
);

alter table public.fdf_admins enable row level security;
alter table public.fdf_hold enable row level security;

revoke all on public.fdf_admins, public.fdf_hold from anon, authenticated;
grant select on public.fdf_admins to authenticated;
grant select on public.fdf_hold to anon, authenticated;
grant insert (navn, point) on public.fdf_hold to authenticated;
grant update (navn, point, updated_at) on public.fdf_hold to authenticated;
grant delete on public.fdf_hold to authenticated;

create policy "fdf: see own admin row" on public.fdf_admins
  for select to authenticated using (user_id = auth.uid());
create policy "fdf: everyone reads" on public.fdf_hold
  for select to anon, authenticated using (true);
create policy "fdf: admins add" on public.fdf_hold
  for insert to authenticated with check (public.fdf_is_admin());
create policy "fdf: admins change" on public.fdf_hold
  for update to authenticated using (public.fdf_is_admin()) with check (public.fdf_is_admin());
create policy "fdf: admins delete" on public.fdf_hold
  for delete to authenticated using (public.fdf_is_admin());

insert into public.fdf_hold (navn) values ('Hold 1'), ('Hold 2'), ('Hold 3');
alter publication supabase_realtime add table public.fdf_hold;
insert into public.fdf_admins (user_id) select id from auth.users where email = 'niklas@fdf.example';

commit;
