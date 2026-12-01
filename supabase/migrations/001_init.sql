-- Migrasi awal KosFinder V1: tabel kos, trigger updated_at, dan policy RLS

create extension if not exists pgcrypto;

create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  type text not null check (type in ('Putra', 'Putri', 'Campur')),
  area text not null,
  address text not null,
  price_per_month integer not null check (price_per_month >= 0),
  total_rooms integer not null check (total_rooms >= 0),
  available_rooms integer not null check (available_rooms >= 0 and available_rooms <= total_rooms),
  facilities text[] not null default '{}',
  description text not null default '',
  owner_name text not null,
  owner_whatsapp text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indeks untuk pengurutan beranda (updated_at terbaru) dan daftar kos milik pemilik
create index if not exists idx_kos_updated_at on public.kos (updated_at desc);
create index if not exists idx_kos_owner_id on public.kos (owner_id);

-- Trigger untuk memperbarui kolom updated_at otomatis setiap UPDATE
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_kos_set_updated_at on public.kos;
create trigger trg_kos_set_updated_at
before update on public.kos
for each row
execute function public.set_updated_at();

-- Aktifkan Row Level Security (RLS)
alter table public.kos enable row level security;

-- Policy SELECT: publik (pencari kos tanpa login maupun pemilik) dapat melihat semua kos
drop policy if exists "Publik dapat melihat daftar kos" on public.kos;
create policy "Publik dapat melihat daftar kos"
on public.kos
for select
to anon, authenticated
using (true);

-- Policy INSERT: hanya pemilik terautentikasi yang owner_id-nya sesuai auth.uid()
drop policy if exists "Pemilik dapat menambah kos sendiri" on public.kos;
create policy "Pemilik dapat menambah kos sendiri"
on public.kos
for insert
to authenticated
with check (auth.uid() = owner_id);

-- Policy UPDATE: hanya pemilik yang sesuai auth.uid() dapat mengubah kos miliknya
drop policy if exists "Pemilik dapat mengubah kos sendiri" on public.kos;
create policy "Pemilik dapat mengubah kos sendiri"
on public.kos
for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

-- Policy DELETE: hanya pemilik yang sesuai auth.uid() dapat menghapus kos miliknya
drop policy if exists "Pemilik dapat menghapus kos sendiri" on public.kos;
create policy "Pemilik dapat menghapus kos sendiri"
on public.kos
for delete
to authenticated
using (auth.uid() = owner_id);

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON TABLE public.kos TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.kos TO authenticated;
