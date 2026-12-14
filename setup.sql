-- Radar Pro IA v1.0 — execute em projeto dedicado. Não apaga dados existentes.
begin;
create table if not exists public.radar_personal_backup (
 user_id uuid primary key references auth.users(id) on delete cascade,
 payload jsonb not null check (jsonb_typeof(payload) = 'object'),
 revision integer not null default 1 check (revision > 0),
 updated_at timestamptz not null default now()
);
alter table public.radar_personal_backup enable row level security;
revoke all on public.radar_personal_backup from public, anon, authenticated;
grant select, insert, update on public.radar_personal_backup to authenticated;
drop policy if exists radar_own_select on public.radar_personal_backup;
create policy radar_own_select on public.radar_personal_backup for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists radar_own_insert on public.radar_personal_backup;
create policy radar_own_insert on public.radar_personal_backup for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists radar_own_update on public.radar_personal_backup;
create policy radar_own_update on public.radar_personal_backup for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create or replace function public.radar_backup_revision_guard() returns trigger language plpgsql set search_path = '' as $$
begin
 if tg_op = 'INSERT' then
   if new.revision <> 1 then raise exception 'Initial revision must be 1'; end if;
 else
   if new.user_id <> old.user_id or new.revision <> old.revision + 1 then raise exception 'Invalid revision'; end if;
 end if;
 new.updated_at = now();
 return new;
end;
$$;
drop trigger if exists radar_backup_revision_guard on public.radar_personal_backup;
create trigger radar_backup_revision_guard before insert or update on public.radar_personal_backup for each row execute function public.radar_backup_revision_guard();
commit;
