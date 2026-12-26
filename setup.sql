-- Run once in Supabase > SQL Editor
create table if not exists public.admin_team (email text primary key);
alter table public.admin_team enable row level security;
create policy "see own row" on public.admin_team for select to authenticated using (email = auth.jwt()->>'email');
-- add one line per team member (their Supabase login email, lowercase)
insert into public.admin_team values ('mrconsultancy55655@gmail.com') on conflict do nothing;
create table if not exists public.enquiry_work (
  enquiry_id text primary key, status text default 'New',
  assignee text, note text, updated_at timestamptz default now());
alter table public.enquiry_work enable row level security;
create policy "team only" on public.enquiry_work for all to authenticated
  using (exists (select 1 from public.admin_team t where t.email = auth.jwt()->>'email'))
  with check (exists (select 1 from public.admin_team t where t.email = auth.jwt()->>'email'));
create policy "team reads enquiries" on public.enquiries for select to authenticated
  using (exists (select 1 from public.admin_team t where t.email = auth.jwt()->>'email'));
