-- Driver Excellence Rewards: ticket log and driver lists for DLX and DMT.
create table if not exists public.reward_drivers (
  id uuid primary key default gen_random_uuid(),
  company text not null check (company in ('DLX','DMT','WAV')),
  name text not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (company, name)
);
comment on table public.reward_drivers is 'Driver list per company for the Driver Tickets page (driver-tickets.html). DLX and DMT are ranked separately.';

create table if not exists public.reward_tickets (
  id uuid primary key default gen_random_uuid(),
  company text not null check (company in ('DLX','DMT','WAV')),
  driver text not null,
  reason_id text,
  reason text not null,
  category text,
  per integer not null,
  qty integer not null default 1 check (qty between 1 and 20),
  total integer not null,
  earned_on date not null,
  quarter text not null,
  note text,
  source text not null default 'manual',
  import_key text unique,
  created_by uuid default auth.uid(),
  created_by_name text,
  created_at timestamptz not null default now()
);
comment on table public.reward_tickets is 'Driver reward tickets (flyer + calculator reasons, Lytx imports). One row per award; total = per * qty. import_key makes re-running an import an upsert.';
create index if not exists reward_tickets_company_quarter on public.reward_tickets (company, quarter);

alter table public.reward_drivers enable row level security;
alter table public.reward_tickets enable row level security;
create policy reward_drivers_authenticated on public.reward_drivers for all to authenticated using (true) with check (true);
create policy reward_tickets_authenticated on public.reward_tickets for all to authenticated using (true) with check (true);

alter publication supabase_realtime add table public.reward_tickets;
