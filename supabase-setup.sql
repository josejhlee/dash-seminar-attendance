-- DASH Lab 출석부 — shared storage with admin-only writes.
-- Run this once in the Supabase dashboard: SQL Editor → New query → Run.

-- 1. One row per blob of state. 'attendance' holds the checkmarks,
--    'schedule' holds the dates/presenters.
create table if not exists public.board_state (
  id         text primary key,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

insert into public.board_state (id, data) values
  ('attendance', '{}'::jsonb),
  ('schedule',   '{}'::jsonb)
on conflict (id) do nothing;

-- 2. Row Level Security: this is what actually enforces "admins only".
--    It runs on Supabase's server, so it cannot be bypassed from the browser.
alter table public.board_state enable row level security;

drop policy if exists "anyone can read"        on public.board_state;
drop policy if exists "signed-in can update"   on public.board_state;
drop policy if exists "signed-in can insert"   on public.board_state;

-- Everyone (including logged-out visitors) may read the board.
create policy "anyone can read"
  on public.board_state for select
  to anon, authenticated
  using (true);

-- Only a logged-in account may change it. Since you create accounts by hand
-- and disable public signup, "logged in" == "admin".
create policy "signed-in can update"
  on public.board_state for update
  to authenticated
  using (true) with check (true);

create policy "signed-in can insert"
  on public.board_state for insert
  to authenticated
  with check (true);

-- 3. Keep updated_at honest.
create or replace function public.touch_board_state()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

drop trigger if exists board_state_touch on public.board_state;
create trigger board_state_touch before update on public.board_state
  for each row execute function public.touch_board_state();

-- 4. Let open tabs see each other's changes live.
alter publication supabase_realtime add table public.board_state;
