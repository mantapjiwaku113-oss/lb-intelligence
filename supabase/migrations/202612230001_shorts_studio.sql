-- LB INTELLIGENCE · AI Shorts Studio production queue
create table if not exists public.shorts_projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 3 and 160),
  topic text not null default '',
  status text not null default 'queued'
    check (status in ('queued','research','script','production','quality_check','owner_review','approved','published','blocked')),
  script text not null default '',
  description text not null default '',
  workflow jsonb not null default '[
    {"stage":"research","worker":"Researcher Virtual","status":"queued"},
    {"stage":"script","worker":"Scriptwriter Virtual","status":"waiting"},
    {"stage":"production","worker":"Producer Virtual","status":"waiting"},
    {"stage":"editing","worker":"Video Editor Virtual","status":"waiting"},
    {"stage":"quality_check","worker":"Quality Control Virtual","status":"waiting"},
    {"stage":"owner_review","worker":"OWNER","status":"locked"}
  ]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.shorts_projects enable row level security;

drop policy if exists "Owner can read own shorts projects" on public.shorts_projects;
create policy "Owner can read own shorts projects"
  on public.shorts_projects for select
  to authenticated using (auth.uid() = owner_id);

drop policy if exists "Owner can create own shorts projects" on public.shorts_projects;
create policy "Owner can create own shorts projects"
  on public.shorts_projects for insert
  to authenticated with check (auth.uid() = owner_id);

drop policy if exists "Owner can update own shorts projects" on public.shorts_projects;
create policy "Owner can update own shorts projects"
  on public.shorts_projects for update
  to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "Owner can delete own shorts projects" on public.shorts_projects;
create policy "Owner can delete own shorts projects"
  on public.shorts_projects for delete
  to authenticated using (auth.uid() = owner_id);

grant select, insert, update, delete on public.shorts_projects to authenticated;
