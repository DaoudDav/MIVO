-- MIVO profile activity RPC
-- مصدر النشاط: عضوية السيرفرات والقنوات والغرف، وإنشاء الكيانات.
-- لا ينشئ أي بيانات ولا يعتمد على جدول Activity إضافي.

create or replace function public.mivo_profile_activity(
  p_user uuid default null,
  p_limit integer default 20
)
returns table (
  activity_type text,
  entity_type text,
  entity_id uuid,
  title text,
  subtitle text,
  occurred_at timestamptz,
  metadata jsonb
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_limit integer := least(greatest(coalesce(p_limit, 20), 1), 50);
begin
  if v_user is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;

  -- The RPC is intentionally self-scoped. A client cannot ask for another
  -- user's activity even when it supplies p_user explicitly.
  if p_user is not null and p_user <> v_user then
    raise exception 'profile activity is self-scoped' using errcode = '42501';
  end if;

  return query
  with activity as (
    -- Joined PTT channels.
    select
      'channel_joined'::text as activity_type,
      'channel'::text as entity_type,
      c.id as entity_id,
      c.name as title,
      case
        when s.name is null then 'Joined channel'
        else 'Joined channel · ' || s.name
      end as subtitle,
      cm.joined_at as occurred_at,
      jsonb_build_object(
        'channel_id', c.id,
        'server_id', c.server_id,
        'server_name', s.name,
        'role', cm.role
      ) as metadata
    from public.mivo_ptt_channel_members cm
    join public.mivo_ptt_channels c on c.id = cm.channel_id
    left join public.mivo_servers s on s.id = c.server_id
    where cm.user_id = v_user

    union all

    -- Joined servers.
    select
      'server_joined'::text,
      'server'::text,
      s.id,
      s.name,
      'Joined server',
      sm.joined_at,
      jsonb_build_object(
        'server_id', s.id,
        'frequency_id', s.frequency_id,
        'role', sm.role
      )
    from public.mivo_server_members sm
    join public.mivo_servers s on s.id = sm.server_id
    where sm.user_id = v_user

    union all

    -- Joined voice rooms.
    select
      'voice_room_joined'::text,
      'voice_room'::text,
      r.id,
      r.title,
      'Joined voice room',
      rm.joined_at,
      jsonb_build_object(
        'room_id', r.id,
        'server_id', r.server_id,
        'role', rm.role,
        'status', r.status
      )
    from public.room_members rm
    join public.voice_rooms r on r.id = rm.room_id
    where rm.user_id = v_user

    union all

    -- Voice rooms created by the user. This remains useful even if the host
    -- row is not inserted into room_members by the create-room RPC.
    select
      'voice_room_created'::text,
      'voice_room'::text,
      r.id,
      r.title,
      'Created voice room',
      r.created_at,
      jsonb_build_object(
        'room_id', r.id,
        'server_id', r.server_id,
        'visibility', r.visibility,
        'status', r.status
      )
    from public.voice_rooms r
    where r.host_id = v_user

    union all

    -- PTT channels created by the user.
    select
      'channel_created'::text,
      'channel'::text,
      c.id,
      c.name,
      'Created channel',
      c.created_at,
      jsonb_build_object(
        'channel_id', c.id,
        'server_id', c.server_id,
        'visibility', c.visibility,
        'status', c.status
      )
    from public.mivo_ptt_channels c
    where c.created_by = v_user

    union all

    -- Servers created by the user.
    select
      'server_created'::text,
      'server'::text,
      s.id,
      s.name,
      'Created server',
      s.created_at,
      jsonb_build_object(
        'server_id', s.id,
        'frequency_id', s.frequency_id,
        'visibility', s.visibility,
        'is_active', s.is_active
      )
    from public.mivo_servers s
    where s.created_by = v_user
  )
  select
    a.activity_type,
    a.entity_type,
    a.entity_id,
    a.title,
    a.subtitle,
    a.occurred_at,
    a.metadata
  from activity a
  where a.occurred_at is not null
  order by a.occurred_at desc, a.entity_id desc
  limit v_limit;
end;
$$;

revoke all on function public.mivo_profile_activity(uuid, integer) from public;
grant execute on function public.mivo_profile_activity(uuid, integer) to authenticated;

comment on function public.mivo_profile_activity(uuid, integer)
is 'Returns the authenticated user''s latest real server, channel, and voice-room activity; self-scoped and capped at 50 rows.';
