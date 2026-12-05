-- MIVO app foundation compatibility
-- Adds only missing, non-seeded primitives required by the current app.

create table if not exists public.favorites (
  user_id uuid not null references public.profiles(id) on delete cascade,
  friend_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);

create index if not exists favorites_friend_idx
  on public.favorites (friend_id, user_id);

alter table public.favorites enable row level security;

-- Keep favorites private to the owner. Accepted-friend discovery remains owned
-- by friend_requests and mivo_my_friend_requests.
do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'favorites'
      and policyname = 'favorites_owner_all'
  ) then
    create policy favorites_owner_all on public.favorites
      for all to authenticated
      using (user_id = auth.uid())
      with check (user_id = auth.uid());
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'favorites'
      and policyname = 'favorites_ban_restrict_access'
  ) then
    create policy favorites_ban_restrict_access on public.favorites
      as restrictive
      for all to authenticated
      using (not public.mivo_current_user_is_banned())
      with check (not public.mivo_current_user_is_banned());
  end if;
end;
$$;

grant select, insert, update, delete on table public.favorites to authenticated;

create or replace function public.mivo_channel_member_counts(p_channel_ids uuid[])
returns table (
  channel_id uuid,
  member_count bigint
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_ids uuid[] := coalesce(p_channel_ids, '{}'::uuid[]);
begin
  if v_uid is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;

  perform public.mivo_assert_not_banned();

  if coalesce(array_length(v_ids, 1), 0) > 100 then
    raise exception 'At most 100 channel ids are allowed' using errcode = '22023';
  end if;

  return query
  select
    c.id as channel_id,
    count(cm.user_id)::bigint as member_count
  from public.mivo_ptt_channels c
  join public.mivo_servers s on s.id = c.server_id
  left join public.mivo_ptt_channel_members cm on cm.channel_id = c.id
  where c.id = any(v_ids)
    and c.status = 'open'
    and s.is_active
    and (
      s.visibility = 'public'
      or exists (
        select 1
        from public.mivo_server_members sm
        where sm.server_id = s.id and sm.user_id = v_uid
      )
    )
    and (
      c.visibility = 'public'
      or exists (
        select 1
        from public.mivo_ptt_channel_members own_cm
        where own_cm.channel_id = c.id and own_cm.user_id = v_uid
      )
    )
  group by c.id;
end;
$$;

revoke all on function public.mivo_channel_member_counts(uuid[]) from public;
grant execute on function public.mivo_channel_member_counts(uuid[]) to authenticated;

comment on table public.favorites is 'Private user-owned favorites; not a substitute for accepted friend_requests.';
comment on function public.mivo_channel_member_counts(uuid[]) is 'Returns member counts only for channels visible to the authenticated user.';
