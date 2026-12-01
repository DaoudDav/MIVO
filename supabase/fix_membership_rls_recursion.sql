-- Fix 42P17 infinite recursion in membership RLS policies.
-- Applied to Supabase project gwsfdahngumubvhbqrzp.

create or replace function public.mivo_is_server_member(p_server_id uuid, p_user_id uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.mivo_server_members
    where server_id = p_server_id and user_id = p_user_id
  );
$$;

create or replace function public.mivo_is_channel_member(p_channel_id uuid, p_user_id uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.mivo_ptt_channel_members
    where channel_id = p_channel_id and user_id = p_user_id
  );
$$;

revoke all on function public.mivo_is_server_member(uuid, uuid) from public;
revoke all on function public.mivo_is_channel_member(uuid, uuid) from public;
grant execute on function public.mivo_is_server_member(uuid, uuid) to authenticated;
grant execute on function public.mivo_is_channel_member(uuid, uuid) to authenticated;

drop policy if exists mivo_server_members_read_self_or_server_member on public.mivo_server_members;
create policy mivo_server_members_read_self_or_server_member
on public.mivo_server_members for select to authenticated
using (user_id = auth.uid() or public.mivo_is_server_member(server_id, auth.uid()));

drop policy if exists mivo_ptt_channel_members_read_self_or_member on public.mivo_ptt_channel_members;
create policy mivo_ptt_channel_members_read_self_or_member
on public.mivo_ptt_channel_members for select to authenticated
using (user_id = auth.uid() or public.mivo_is_channel_member(channel_id, auth.uid()));
