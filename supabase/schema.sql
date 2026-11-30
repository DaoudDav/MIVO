-- شغّل الملف ده في Supabase > SQL Editor
-- لو عندك جداول بنفس الأسماء، عدّل الأسماء هنا وفي Repo.kt حسب جداولك

create table if not exists profiles (
  id uuid primary key references auth.users on delete cascade,
  username text unique not null,
  last_seen timestamptz default now(),
  created_at timestamptz default now()
);
create table if not exists rooms (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  topic text not null,
  created_at timestamptz default now()
);
create table if not exists room_members (
  room_id uuid references rooms on delete cascade,
  user_id uuid references profiles on delete cascade,
  joined_at timestamptz default now(),
  primary key (room_id, user_id)
);
create table if not exists favorites (
  user_id uuid references profiles on delete cascade,
  friend_id uuid references profiles on delete cascade,
  primary key (user_id, friend_id)
);
create table if not exists blocks (
  user_id uuid references profiles on delete cascade,
  blocked_id uuid references profiles on delete cascade,
  primary key (user_id, blocked_id)
);
create table if not exists reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid references profiles on delete cascade,
  reported_id uuid references profiles on delete cascade,
  room_id uuid references rooms on delete set null,
  reason text not null,
  created_at timestamptz default now()
);

create or replace view room_counts as
  select r.id, r.name, r.topic, count(m.user_id)::int as members
  from rooms r left join room_members m on m.room_id = r.id
  group by r.id;

create or replace function handle_new_user() returns trigger as $$
begin
  insert into profiles (id, username)
  values (new.id, coalesce(new.raw_user_meta_data->>'username', 'user_' || substr(new.id::text, 1, 6)));
  return new;
end; $$ language plpgsql security definer;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function handle_new_user();

alter table profiles enable row level security;
alter table rooms enable row level security;
alter table room_members enable row level security;
alter table favorites enable row level security;
alter table blocks enable row level security;
alter table reports enable row level security;

create policy "profiles read" on profiles for select to authenticated using (true);
create policy "profiles update own" on profiles for update to authenticated using (auth.uid() = id);
create policy "rooms read" on rooms for select to authenticated using (true);
create policy "members read" on room_members for select to authenticated using (true);
create policy "members join" on room_members for insert to authenticated with check (auth.uid() = user_id);
create policy "members leave" on room_members for delete to authenticated using (auth.uid() = user_id);
create policy "fav all own" on favorites for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "blocks all own" on blocks for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "reports insert" on reports for insert to authenticated with check (auth.uid() = reporter_id);

insert into rooms (name, topic) values
  ('Gaming Lounge', 'Gaming'), ('Season Finale Debrief', 'TV Shows'),
  ('Match Day', 'Sports'), ('Language Practice', 'Languages'),
  ('Late Night Talk', 'Chill'), ('Movie Night', 'Movies');
