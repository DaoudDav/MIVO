-- MIVO private chat: real user-to-user messages only.
create table if not exists public.direct_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 2000),
  created_at timestamptz not null default now(),
  read_at timestamptz,
  constraint direct_messages_no_self_message check (sender_id <> recipient_id)
);

create index if not exists direct_messages_pair_created_idx
  on public.direct_messages (sender_id, recipient_id, created_at desc);
create index if not exists direct_messages_recipient_unread_idx
  on public.direct_messages (recipient_id, read_at, created_at desc);

alter table public.direct_messages enable row level security;
drop policy if exists "direct messages read own" on public.direct_messages;
drop policy if exists "direct messages insert own" on public.direct_messages;
drop policy if exists "direct messages mark read" on public.direct_messages;
create policy "direct messages read own" on public.direct_messages
  for select to authenticated
  using (auth.uid() = sender_id or auth.uid() = recipient_id);
create policy "direct messages insert own" on public.direct_messages
  for insert to authenticated
  with check (auth.uid() = sender_id);
create policy "direct messages mark read" on public.direct_messages
  for update to authenticated
  using (auth.uid() = recipient_id)
  with check (auth.uid() = recipient_id);

-- Realtime is best-effort: the table may already be in the publication.
do $$
begin
  alter publication supabase_realtime add table public.direct_messages;
exception when duplicate_object then
  null;
end $$;
