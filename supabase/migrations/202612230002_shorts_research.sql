-- Add storage for verified public-source research results.
alter table public.shorts_projects
  add column if not exists research jsonb not null default '[]'::jsonb;
