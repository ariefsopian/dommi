-- Skema database Supabase untuk Aplikasi Catatan Keuangan Keluarga (versi 1)
-- Jalankan di Supabase SQL Editor.

create extension if not exists pgcrypto;

-- 1. Keluarga
create table public.families (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  invite_code  text not null unique default upper(substr(md5(random()::text), 1, 6)),
  created_by   uuid not null references auth.users(id),
  created_at   timestamptz not null default now()
);

-- 2. Profil pengguna (1 baris per akun Supabase Auth)
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  full_name   text not null,
  avatar_url  text,
  created_at  timestamptz not null default now()
);

-- 3. Anggota keluarga
create table public.family_members (
  family_id  uuid not null references public.families(id) on delete cascade,
  user_id    uuid not null references auth.users(id) on delete cascade,
  role       text not null default 'member' check (role in ('owner','member')),
  joined_at  timestamptz not null default now(),
  primary key (family_id, user_id)
);
-- Versi 1: satu akun hanya boleh ikut satu keluarga
create unique index family_members_one_family on public.family_members(user_id);

-- 4. Kategori
create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  family_id   uuid not null references public.families(id) on delete cascade,
  type        text not null check (type in ('income','expense')),
  name        text not null,
  icon        text,
  color       text,
  sort_order  int  not null default 0,
  is_hidden   boolean not null default false,
  created_at  timestamptz not null default now(),
  unique (family_id, type, name)
);

-- 5. Transaksi
create table public.transactions (
  id           uuid primary key default gen_random_uuid(),
  family_id    uuid not null references public.families(id) on delete cascade,
  category_id  uuid not null references public.categories(id),
  type         text not null check (type in ('income','expense')),
  amount       bigint not null check (amount > 0),        -- Rupiah, tanpa desimal
  occurred_on  date   not null default current_date,
  note         text,
  created_by   uuid not null references auth.users(id) default auth.uid(),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index transactions_family_date on public.transactions(family_id, occurred_on desc);

-- ===== Fungsi bantu =====

-- Keluarga milik pengguna yang sedang login
create or replace function public.my_family_id()
returns uuid language sql stable security definer set search_path = public as $$
  select family_id from public.family_members where user_id = auth.uid() limit 1;
$$;

-- Buat keluarga baru + kategori default, kembalikan id keluarga
create or replace function public.create_family(p_name text)
returns uuid language plpgsql security definer set search_path = public as $$
declare fid uuid;
begin
  insert into families(name, created_by) values (p_name, auth.uid()) returning id into fid;
  insert into family_members(family_id, user_id, role) values (fid, auth.uid(), 'owner');
  insert into categories(family_id, type, name, sort_order)
  select fid, t, n, o from (values
    ('income','Gaji',1),('income','Usaha / Sampingan',2),('income','Bonus & THR',3),
    ('income','Hadiah',4),('income','Lainnya',99),
    ('expense','Makan & Minum',1),('expense','Belanja Dapur',2),('expense','Transportasi & Bensin',3),
    ('expense','Tagihan',4),('expense','Cicilan & Kredit',5),('expense','Kesehatan',6),
    ('expense','Pendidikan Anak',7),('expense','Rumah Tangga',8),('expense','Hiburan & Liburan',9),
    ('expense','Pakaian',10),('expense','Sedekah & Zakat',11),('expense','Lainnya',99)
  ) as d(t, n, o);
  return fid;
end $$;

-- Gabung keluarga dengan kode undangan
create or replace function public.join_family(p_code text)
returns uuid language plpgsql security definer set search_path = public as $$
declare fid uuid;
begin
  select id into fid from families where invite_code = upper(trim(p_code));
  if fid is null then raise exception 'Kode undangan tidak ditemukan'; end if;
  insert into family_members(family_id, user_id) values (fid, auth.uid());
  return fid;
end $$;

-- ===== Row Level Security: hanya anggota keluarga yang bisa melihat datanya =====
alter table public.families       enable row level security;
alter table public.profiles       enable row level security;
alter table public.family_members enable row level security;
alter table public.categories     enable row level security;
alter table public.transactions   enable row level security;

create policy "lihat keluarga sendiri" on public.families
  for select using (id = public.my_family_id());
create policy "owner ubah keluarga" on public.families
  for update using (created_by = auth.uid());

create policy "lihat profil sekeluarga" on public.profiles
  for select using (id = auth.uid() or id in
    (select user_id from public.family_members where family_id = public.my_family_id()));
create policy "kelola profil sendiri" on public.profiles
  for all using (id = auth.uid()) with check (id = auth.uid());

create policy "lihat anggota keluarga" on public.family_members
  for select using (family_id = public.my_family_id());

create policy "kategori keluarga" on public.categories
  for all using (family_id = public.my_family_id())
  with check (family_id = public.my_family_id());

create policy "transaksi keluarga" on public.transactions
  for all using (family_id = public.my_family_id())
  with check (family_id = public.my_family_id());

-- ===== View untuk laporan =====
create or replace view public.monthly_summary with (security_invoker = true) as
select family_id,
       date_trunc('month', occurred_on)::date as month,
       sum(amount) filter (where type = 'income')  as total_income,
       sum(amount) filter (where type = 'expense') as total_expense
from public.transactions
group by family_id, date_trunc('month', occurred_on);

-- ===== Tambahan Langkah 2 =====

-- Buat profil otomatis saat akun baru terdaftar (email atau Google)
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, full_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Perbarui updated_at saat transaksi diubah
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;

create trigger transactions_touch before update on public.transactions
  for each row execute function public.touch_updated_at();

-- Sinkron langsung antar HP suami dan istri (Supabase Realtime)
alter publication supabase_realtime add table public.transactions;
