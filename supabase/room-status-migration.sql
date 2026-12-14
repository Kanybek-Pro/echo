-- ECHO room presence status. Run this migration in Supabase SQL Editor.
create or replace function public.echo_room_status(
  p_code text,
  p_token uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare r public.echo_rooms%rowtype;
begin
  select * into r
  from public.echo_rooms
  where room_code = upper(p_code)
    and expires_at > now();

  if not found then
    raise exception 'Room not found or expired';
  end if;

  if p_token = r.host_token then
    return jsonb_build_object(
      'room_code', r.room_code,
      'role', 'host',
      'opponent_connected', r.guest_token is not null,
      'status', r.status
    );
  elsif p_token = r.guest_token then
    return jsonb_build_object(
      'room_code', r.room_code,
      'role', 'guest',
      'opponent_connected', true,
      'status', r.status
    );
  else
    raise exception 'Not a member of this room';
  end if;
end;
$$;

grant execute on function public.echo_room_status(text, uuid)
to anon, authenticated;
