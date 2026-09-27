-- Cases data foundation (roadmap F-01): private, per-user cases table with RLS.
create table public.cases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);

create index cases_user_id_idx on public.cases (user_id);

alter table public.cases enable row level security;

create policy "cases_select_own" on public.cases
  for select to authenticated
  using (auth.uid() = user_id);

create policy "cases_insert_own" on public.cases
  for insert to authenticated
  with check (auth.uid() = user_id);

create policy "cases_update_own" on public.cases
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "cases_delete_own" on public.cases
  for delete to authenticated
  using (auth.uid() = user_id);
