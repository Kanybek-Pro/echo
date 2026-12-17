-- ECHO online synchronization transport (phase 1).
-- Run after supabase/setup.sql and room-status-migration.sql.

alter table public.echo_rooms
  add column if not exists game_state jsonb,
  add column if not exists host_input jsonb not null default '{"x":0,"y":0}'::jsonb,
  add column if not exists guest_input jsonb not null default '{"x":0,"y":0}'::jsonb,
  add column if not exists updated_at timestamptz not null default now();

create or replace function public.echo_sync_room(
  p_code text,
  p_token uuid,
  p_input jsonb default null,
  p_state jsonb default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare r public.echo_rooms%rowtype; is_host boolean;
begin
  select * into r from public.echo_rooms
  where room_code = upper(p_code) and expires_at > now()
  for update;
  if not found then raise exception 'Room not found or expired'; end if;

  is_host := p_token = r.host_token;
  if not is_host and (r.guest_token is null or p_token <> r.guest_token) then
    raise exception 'Not a member of this room';
  end if;

  if p_input is not null then
    if jsonb_typeof(p_input) <> 'object' or length(p_input::text) > 256
       or coalesce((p_input->>'x')::numeric, 999) not between -1 and 1
       or coalesce((p_input->>'y')::numeric, 999) not between -1 and 1 then
      raise exception 'Invalid player input';
    end if;
    if is_host then
      update public.echo_rooms set host_input=p_input, updated_at=now() where room_code=upper(p_code);
    else
      update public.echo_rooms set guest_input=p_input, updated_at=now() where room_code=upper(p_code);
    end if;
  end if;

  if p_state is not null then
    if not is_host then raise exception 'Only host may publish game state'; end if;
    if jsonb_typeof(p_state) <> 'object' or length(p_state::text) > 64000 then
      raise exception 'Invalid game state payload';
    end if;
    update public.echo_rooms set game_state=p_state, status='playing', updated_at=now()
    where room_code=upper(p_code);
  end if;

  select * into r from public.echo_rooms where room_code=upper(p_code);
  return jsonb_build_object('room_code',r.room_code,'status',r.status,
    'game_state',r.game_state,'host_input',r.host_input,
    'guest_input',r.guest_input,'updated_at',r.updated_at);
end;
$$;

grant execute on function public.echo_sync_room(text, uuid, jsonb, jsonb) to anon, authenticated;
