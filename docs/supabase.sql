-- Run in the Supabase SQL editor (one project per flavor).
-- Enable Authentication > Providers > Anonymous sign-ins first.
create table public.applications (
  id text primary key,
  user_id uuid not null default auth.uid(),
  company text not null,
  position text not null,
  status int not null,
  applied_at timestamptz not null,
  notes text not null default '',
  follow_up_at timestamptz,
  updated_at timestamptz not null,
  deleted boolean not null default false
);

alter table public.applications enable row level security;

create policy "own rows" on public.applications
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
