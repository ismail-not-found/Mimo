-- Mimo — Auth & Onboarding schema hardening
-- FAZE 1: profiles onboarding flag + invitation code hash + avatars bucket

-- 1. profiles: onboarding completed flag (splash screen routing için)
alter table profiles
  add column if not exists onboarding_completed boolean default false not null;

-- 2. invitations: kodun hash'ini sakla, plaintext'i deep-link anında çöz
alter table invitations
  add column if not exists code_hash text;

create index if not exists idx_invitations_code_hash on invitations(code_hash);

-- 3. storage bucket: profil avatarları (public read, authenticated write)
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- Avatar RLS politikaları
drop policy if exists "Avatar public read" on storage.objects;
create policy "Avatar public read"
  on storage.objects for select
  using (bucket_id = 'avatars');

drop policy if exists "Users can upload own avatar" on storage.objects;
create policy "Users can upload own avatar"
  on storage.objects for insert
  with check (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);

drop policy if exists "Users can update own avatar" on storage.objects;
create policy "Users can update own avatar"
  on storage.objects for update
  using (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);

drop policy if exists "Users can delete own avatar" on storage.objects;
create policy "Users can delete own avatar"
  on storage.objects for delete
  using (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
