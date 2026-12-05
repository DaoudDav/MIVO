-- MIVO profile foundation hardening
-- Extends the existing canonical profile/store schema without adding seed data.

create index if not exists room_members_user_joined_idx
  on public.room_members (user_id, joined_at desc);

create index if not exists voice_rooms_host_created_idx
  on public.voice_rooms (host_id, created_at desc);

create index if not exists user_avatar_items_user_acquired_idx
  on public.user_avatar_items (user_id, acquired_at desc);

create index if not exists avatar_equipment_user_category_idx
  on public.avatar_equipment (user_id, category);

create or replace function public.mivo_profile_stats(
  p_user uuid default auth.uid()
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_result jsonb;
begin
  if v_uid is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;

  if p_user is distinct from v_uid then
    raise exception 'not allowed' using errcode = '42501';
  end if;

  perform public.mivo_assert_not_banned();

  select jsonb_build_object(
    'rooms', (
      select count(distinct rm.room_id)::integer
      from public.room_members rm
      where rm.user_id = v_uid
    ),
    'rooms_joined', (
      select count(distinct rm.room_id)::integer
      from public.room_members rm
      where rm.user_id = v_uid and rm.role <> 'host'
    ),
    'rooms_hosted', (
      select count(*)::integer
      from public.voice_rooms r
      where r.host_id = v_uid
    ),
    'friends', (
      select count(*)::integer
      from (
        select distinct
          case when fr.sender_id = v_uid then fr.receiver_id else fr.sender_id end as peer_id
        from public.friend_requests fr
        where fr.status = 'accepted'
          and (fr.sender_id = v_uid or fr.receiver_id = v_uid)
      ) peers
    ),
    'channels', (
      select count(distinct cm.channel_id)::integer
      from public.mivo_ptt_channel_members cm
      where cm.user_id = v_uid
    ),
    'servers', (
      select count(distinct sm.server_id)::integer
      from public.mivo_server_members sm
      where sm.user_id = v_uid
    ),
    'messages_sent', (
      select count(*)::integer
      from public.messages m
      where m.sender_id = v_uid and m.deleted_at is null
    ),
    'room_messages_sent', (
      select count(*)::integer
      from public.room_chat_messages m
      where m.sender_id = v_uid
    ),
    'items_owned', (
      select count(*)::integer
      from public.user_avatar_items uai
      where uai.user_id = v_uid
    ),
    'speaking_seconds', null,
    'speaking_seconds_available', false
  ) into v_result;

  return coalesce(v_result, '{}'::jsonb);
end;
$$;

revoke all on function public.mivo_profile_stats(uuid) from public;
grant execute on function public.mivo_profile_stats(uuid) to authenticated;

create or replace function public.mivo_profile_equipment()
returns table (
  category text,
  item_id uuid,
  item_name text,
  asset_key text,
  is_owned boolean
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;

  perform public.mivo_assert_not_banned();

  return query
  select
    ae.category,
    ai.id as item_id,
    ai.name as item_name,
    ai.asset_key,
    exists (
      select 1
      from public.user_avatar_items owned
      where owned.user_id = v_uid and owned.item_id = ai.id
    ) as is_owned
  from public.avatar_equipment ae
  join public.avatar_items ai on ai.id = ae.item_id
  where ae.user_id = v_uid
  order by ae.category;
end;
$$;

revoke all on function public.mivo_profile_equipment() from public;
grant execute on function public.mivo_profile_equipment() to authenticated;

create or replace function public.mivo_equip_avatar_item(p_item_id uuid)
returns public.avatar_equipment
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_item public.avatar_items;
  v_equipment public.avatar_equipment;
begin
  if v_uid is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;

  perform public.mivo_assert_not_banned();

  select ai.* into v_item
  from public.avatar_items ai
  where ai.id = p_item_id;

  if not found then
    raise exception 'Avatar item not found' using errcode = 'P0002';
  end if;

  if not exists (
    select 1
    from public.user_avatar_items owned
    where owned.user_id = v_uid and owned.item_id = p_item_id
  ) then
    raise exception 'Avatar item is not owned' using errcode = '42501';
  end if;

  insert into public.avatar_equipment(user_id, category, item_id)
  values (v_uid, v_item.category, v_item.id)
  on conflict (user_id, category) do update
    set item_id = excluded.item_id
  returning * into v_equipment;

  return v_equipment;
end;
$$;

revoke all on function public.mivo_equip_avatar_item(uuid) from public;
grant execute on function public.mivo_equip_avatar_item(uuid) to authenticated;

create or replace function public.mivo_unequip_avatar_category(p_category text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;

  perform public.mivo_assert_not_banned();

  delete from public.avatar_equipment
  where user_id = v_uid and category = p_category;
end;
$$;

revoke all on function public.mivo_unequip_avatar_category(text) from public;
grant execute on function public.mivo_unequip_avatar_category(text) to authenticated;

comment on function public.mivo_profile_stats(uuid)
is 'Returns self-scoped real profile counters from memberships, friends, messages, rooms, and owned avatar items.';

comment on function public.mivo_profile_equipment()
is 'Returns the authenticated user''s currently equipped canonical avatar items.';

comment on function public.mivo_equip_avatar_item(uuid)
is 'Equips an avatar item only when it is owned by the authenticated user.';
