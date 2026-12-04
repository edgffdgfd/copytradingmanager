-- ===== ENTRY SHEET (Trading Journal v2) =====
-- Purana data bilkul safe: koi purani table change ya delete nahi hoti.
-- Supabase > SQL Editor mein paste karke Run karo. Dobara run karoge to bhi koi dikkat nahi.

create table if not exists sheet_trades(
  id uuid primary key default gen_random_uuid(),
  trade_date date not null default current_date,
  trade_time text,
  coin text default 'BTC',
  direction text check(direction in('Long','Short')),
  entry_basis text check(entry_basis in('Renko','Candle','Both')),
  renko_tf text, renko_ema text,
  candle_tf text, candle_ema text,
  htf_direction text check(htf_direction in('Bullish','Bearish','Sideways')),
  with_htf text check(with_htf in('With','Against')),
  checklist text check(checklist in('Yes','No')),
  start_balance numeric not null,
  end_balance numeric not null,
  risk_amount numeric not null check(risk_amount>0),
  reason text,
  created_at timestamptz default now());

create table if not exists sheet_cash(
  id uuid primary key default gen_random_uuid(),
  tx_date date not null default current_date,
  kind text not null check(kind in('Withdrawal','Deposit')),
  amount numeric not null check(amount>0),
  note text,
  created_at timestamptz default now());

alter table sheet_trades enable row level security;
alter table sheet_cash enable row level security;
do $$ declare t text; begin
  foreach t in array array['sheet_trades','sheet_cash'] loop
    execute format('drop policy if exists admin_all on %I', t);
    execute format('create policy admin_all on %I for all to authenticated using(is_admin()) with check(is_admin())', t);
  end loop; end $$;
