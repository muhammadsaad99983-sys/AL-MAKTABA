-- رجال الفجر - اپڈیٹ: ہوم اسکرین کی گردش کرنے والی لائنیں
-- Supabase > SQL Editor میں پورا چسپاں کر کے Run دبائیں (ایک ہی بار)

create table if not exists public.home_lines (
  id uuid primary key default gen_random_uuid(),
  text text not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.home_lines enable row level security;

drop policy if exists "read home_lines" on public.home_lines;
create policy "read home_lines" on public.home_lines
  for select to anon, authenticated using (true);

drop policy if exists "write home_lines" on public.home_lines;
create policy "write home_lines" on public.home_lines
  for all to authenticated using (true) with check (true);
