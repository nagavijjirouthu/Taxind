-- Run in Supabase SQL Editor AFTER setup.sql
alter table public.admin_team add column if not exists role text not null default 'member' check (role in ('master','member'));
update public.admin_team set role='master' where email='mrconsultancy55655@gmail.com';
create or replace function public.is_master() returns boolean language sql security definer set search_path='' stable as
$$ select exists(select 1 from public.admin_team where email=auth.jwt()->>'email' and role='master') $$;
drop policy if exists "master manages team" on public.admin_team;
create policy "master manages team" on public.admin_team for all to authenticated using (public.is_master()) with check (public.is_master());
drop policy if exists "master deletes enquiries" on public.enquiries;
create policy "master deletes enquiries" on public.enquiries for delete to authenticated using (public.is_master());
