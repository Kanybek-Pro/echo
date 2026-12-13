# ECHO online backend

ECHO is hosted as a static site on GitHub Pages. Supabase is used for online room coordination.

## Setup

1. Create a Supabase project.
2. Open **SQL Editor** and run `supabase/setup.sql`.
3. Copy the project's Project URL and anon/publishable key from **Project Settings → API**.
4. The browser client integration still needs to be connected in `index.html`; do not put a service-role key in the game.

## Current status

- Settings screen: implemented in the game.
- Online duel lobby UI: implemented.
- Room database schema and safe room create/join RPC functions: prepared.
- Actual browser connection, room presence, synchronized game state and online match flow: not connected yet. The lobby intentionally reports that setup is pending; it does not pretend that online play already works.

Never expose a Supabase service-role key in client-side code. Only the public anon/publishable key belongs in a browser app, with appropriate database permissions.
