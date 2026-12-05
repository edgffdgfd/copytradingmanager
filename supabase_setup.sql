-- Run this ONCE in Supabase > SQL Editor

-- 1) Strategies table
create table if not exists public.strategies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  video_path text,
  video_url text,
  created_at timestamptz default now()
);
alter table public.strategies enable row level security;
drop policy if exists "strategies_all" on public.strategies;
create policy "strategies_all" on public.strategies for all to authenticated using (true) with check (true);

-- 2) New columns in journal (sheet_trades)
alter table public.sheet_trades
  add column if not exists strategy_id uuid references public.strategies(id) on delete set null,
  add column if not exists rr_plan text,
  add column if not exists ema50_5m text,
  add column if not exists ema100_5m text,
  add column if not exists ema50_15m text,
  add column if not exists ema100_15m text,
  add column if not exists ema50_30m text,
  add column if not exists ema100_30m text;

-- 3) Private storage bucket for strategy videos (no size limit set here; see your plan's max upload size)
insert into storage.buckets (id, name, public) values ('strategy-videos','strategy-videos', false)
on conflict (id) do nothing;
drop policy if exists "stgvid_all" on storage.objects;
create policy "stgvid_all" on storage.objects for all to authenticated
  using (bucket_id = 'strategy-videos') with check (bucket_id = 'strategy-videos');
