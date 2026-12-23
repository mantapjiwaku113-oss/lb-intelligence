-- LB INTELLIGENCE · Assistant AI Owner persistence
create extension if not exists pgcrypto;

create table if not exists public.owner_ai_threads (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Percakapan baru',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.owner_ai_messages (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.owner_ai_threads(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('user','assistant')),
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists owner_ai_threads_owner_updated_idx
  on public.owner_ai_threads(owner_id, updated_at desc);
create index if not exists owner_ai_messages_thread_created_idx
  on public.owner_ai_messages(thread_id, created_at asc);

alter table public.owner_ai_threads enable row level security;
alter table public.owner_ai_messages enable row level security;

drop policy if exists "Owners read own AI threads" on public.owner_ai_threads;
create policy "Owners read own AI threads" on public.owner_ai_threads
  for select to authenticated using (auth.uid() = owner_id);
drop policy if exists "Owners create own AI threads" on public.owner_ai_threads;
create policy "Owners create own AI threads" on public.owner_ai_threads
  for insert to authenticated with check (auth.uid() = owner_id);
drop policy if exists "Owners update own AI threads" on public.owner_ai_threads;
create policy "Owners update own AI threads" on public.owner_ai_threads
  for update to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "Owners read own AI messages" on public.owner_ai_messages;
create policy "Owners read own AI messages" on public.owner_ai_messages
  for select to authenticated using (auth.uid() = owner_id);
drop policy if exists "Owners create own AI messages" on public.owner_ai_messages;
create policy "Owners create own AI messages" on public.owner_ai_messages
  for insert to authenticated with check (auth.uid() = owner_id);
