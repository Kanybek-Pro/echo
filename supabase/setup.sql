-- ECHO online rooms: run this script in Supabase SQL Editor.
create table if not exists public.echo_rooms (
  room_code text primary key check (room_code ~ '^[A-Z0-9]{6}$'),
  host_token uuid not null,
  guest_token uuid,
  status text not null default 'waiting' check (status in ('waiting','ready','playing','finished')),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '2 hours'
);
alter table public.echo_rooms enable row level security;
revoke all on public.echo_rooms from anon, authenticated;

create or replace function public.echo_create_room(p_code text, p_token uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  delete from public.echo_rooms where expires_at < now();
  if p_code !~ '^[A-Z0-9]{6}$' then raise exception 'Invalid room code'; end if;
  insert into public.echo_rooms(room_code, host_token) values (p_code, p_token);
  return jsonb_build_object('room_code', p_code, 'player_token', p_token, 'role', 'host');
end; $$;

create or replace function public.echo_join_room(p_code text, p_token uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare r public.echo_rooms%rowtype;
begin
  delete from public.echo_rooms where expires_at < now();
  select * into r from public.echo_rooms where room_code = upper(p_code) for update;
  if not found then raise exception 'Room not found'; end if;
  if r.guest_token is not null then raise exception 'Room is full'; end if;
  if r.host_token = p_token then raise exception 'Cannot join your own room'; end if;
  update public.echo_rooms set guest_token = p_token, status = 'ready' where room_code = upper(p_code);
  return jsonb_build_object('room_code', upper(p_code), 'player_token', p_token, 'role', 'guest');
end; $$;

grant execute on function public.echo_create_room(text, uuid) to anon, authenticated;
grant execute on function public.echo_join_room(text, uuid) to anon, authenticated;
