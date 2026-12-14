# ECHO online backend

ECHO is hosted as a static site on GitHub Pages. Supabase coordinates online rooms.

## Supabase setup

1. Create a Supabase project.
2. Run `supabase/setup.sql` in the Supabase SQL Editor.
3. Configure the project URL and public publishable key in `index.html`.
4. Never put a Supabase secret or service-role key in browser code.

## Current implementation

- Dedicated Settings screen: implemented.
- Online duel lobby: implemented.
- Browser calls to `echo_create_room` and `echo_join_room`: implemented.
- Room waiting/presence updates, realtime player synchronization, and the actual match lifecycle: not implemented yet.

The room RPC functions are callable using the public publishable key. Keep database access limited to the intended RPC functions; do not grant direct table access to anonymous clients.
