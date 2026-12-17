-- Already applied to the hussainmadan07 Project on 2026-12-17. Keep for reference / a new project.
-- Dune Town – run this once in Supabase: SQL Editor → New query → paste → Run

create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  username text unique not null check (username ~ '^[A-Za-z0-9_]{3,20}$'),
  created_at timestamptz default now()
);

create table if not exists public.saves (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  data jsonb not null,
  ts bigint default 0,
  level int default 1,
  rating numeric default 1,
  cash bigint default 0,
  day int default 1,
  visitors int default 0,
  buildings int default 0,
  updated_at timestamptz default now()
);

create index if not exists saves_rank on public.saves (level desc, rating desc, visitors desc);

alter table public.profiles enable row level security;
alter table public.saves enable row level security;

-- Usernames are public (needed for the leaderboard and the "username taken" check)
create policy "profiles are readable" on public.profiles for select using (true);
create policy "players update own profile" on public.profiles for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

-- Signed-in players can see every city (leaderboard + visiting) but only write their own
create policy "players read cities" on public.saves for select to authenticated using (true);
create policy "players create own save" on public.saves for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "players update own save" on public.saves for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Create a profile automatically when someone signs up
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, username)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'username', ''), 'player_' || substr(new.id::text, 1, 6)));
  return new;
end; $$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute procedure public.handle_new_user();
