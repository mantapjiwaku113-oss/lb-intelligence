-- LB INTELLIGENCE · Executive operating system foundation
-- Apply after 202612230001_owner_ai.sql.

create table if not exists public.owner_ai_company_profile (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  company_name text not null default 'LB INTELLIGENCE',
  vision text not null default 'Membangun perusahaan digital berbasis AI yang menghasilkan pendapatan melalui produk dan layanan digital.',
  primary_goal text not null default 'Memvalidasi dan meluncurkan sumber pendapatan digital pertama yang berkelanjutan.',
  target_market text not null default '',
  monthly_revenue_target numeric(14,2),
  operating_budget numeric(14,2),
  currency text not null default 'IDR',
  constraints text not null default 'Pengeluaran, pembayaran, publikasi eksternal, penghapusan data, perubahan akses, dan komitmen kontraktual memerlukan persetujuan OWNER.',
  updated_at timestamptz not null default now()
);

create table if not exists public.owner_ai_work_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  division_code text not null,
  title text not null,
  description text not null default '',
  priority text not null default 'medium' check (priority in ('low','medium','high','critical')),
  status text not null default 'proposed' check (status in ('proposed','approved','queued','in_progress','blocked','completed','cancelled')),
  requires_approval boolean not null default true,
  due_at timestamptz,
  outcome text,
  created_by text not null default 'assistant_ai_owner',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.owner_ai_approvals (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  work_item_id uuid references public.owner_ai_work_items(id) on delete set null,
  action_type text not null,
  title text not null,
  details text not null default '',
  risk_level text not null default 'medium' check (risk_level in ('low','medium','high','critical')),
  estimated_cost numeric(14,2),
  currency text not null default 'IDR',
  status text not null default 'pending' check (status in ('pending','approved','rejected','expired','executed')),
  decision_note text,
  decided_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists owner_ai_work_items_owner_status_idx
  on public.owner_ai_work_items(owner_id, status, priority, created_at desc);
create index if not exists owner_ai_approvals_owner_status_idx
  on public.owner_ai_approvals(owner_id, status, created_at desc);

alter table public.owner_ai_company_profile enable row level security;
alter table public.owner_ai_work_items enable row level security;
alter table public.owner_ai_approvals enable row level security;

drop policy if exists "Owner manages own company profile" on public.owner_ai_company_profile;
create policy "Owner manages own company profile" on public.owner_ai_company_profile
  for all to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "Owner manages own work items" on public.owner_ai_work_items;
create policy "Owner manages own work items" on public.owner_ai_work_items
  for all to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "Owner manages own approvals" on public.owner_ai_approvals;
create policy "Owner manages own approvals" on public.owner_ai_approvals
  for all to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

comment on table public.owner_ai_company_profile is 'Business context and goals used by Assistant AI Owner.';
comment on table public.owner_ai_work_items is 'Proposed and tracked executive work queue; no external action is executed by merely creating a row.';
comment on table public.owner_ai_approvals is 'OWNER approval gate for external or high-impact actions.';
