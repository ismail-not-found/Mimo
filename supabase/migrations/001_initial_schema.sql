-- Mimo — Supabase initial schema
-- FAZE 1: profiles, relationships, invitations

-- 1. profiles — Kullanıcı profilleri
create table profiles (
  id uuid references auth.users not null primary key,
  nickname text not null check (char_length(nickname) >= 2 and char_length(nickname) <= 30),
  avatar_url text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. relationships — Tek-tek bağlantılar (iki kullanıcı arasında)
create table relationships (
  id uuid default gen_random_uuid() primary key,
  user_a_id uuid references profiles(id) not null,
  user_b_id uuid references profiles(id) not null,
  status text not null default 'pending' check (status in ('pending', 'active', 'disconnected', 'blocked')),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null,
  constraint not_self_connection check (user_a_id <> user_b_id)
);

-- Aynı iki kullanıcı arasında, sırasından bağımsız tek ilişki bulunabilir.
create unique index unique_relationship
  on relationships (least(user_a_id, user_b_id), greatest(user_a_id, user_b_id));

-- 3. invitations — Davet kodları / bağlantıları
create table invitations (
  id uuid default gen_random_uuid() primary key,
  code text not null unique,
  inviter_id uuid references profiles(id) not null,
  invitee_id uuid references profiles(id), -- null ise henüz kabul edilmemiş
  status text not null default 'pending' check (status in ('pending', 'accepted', 'rejected', 'expired')),
  expires_at timestamp with time zone not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  accepted_at timestamp with time zone,
  relationship_id uuid references relationships(id)
);

-- Indexler
create index idx_profiles_nickname on profiles(nickname);
create index idx_relationships_user_a on relationships(user_a_id);
create index idx_relationships_user_b on relationships(user_b_id);
create index idx_relationships_status on relationships(status);
create index idx_invitations_code on invitations(code);
create index idx_invitations_inviter on invitations(inviter_id);
create index idx_invitations_status on invitations(status);

-- RLS Etkinleştir
alter table profiles enable row level security;
alter table relationships enable row level security;
alter table invitations enable row level security;

-- RLS Politikaları: profiles
-- Kullanıcı kendi profilini okuyup yazabilir, diğerlerini sadece okuyabilir
create policy "Users can view own profile" on profiles
  for select using (auth.uid() = id);

create policy "Users can update own profile" on profiles
  for update using (auth.uid() = id);

create policy "Users can insert own profile" on profiles
  for insert with check (auth.uid() = id);

-- RLS Politikaları: relationships
-- Sadece ilişkinin tarafları okuyabilir/güncelleyebilir
create policy "Relationship parties can view" on relationships
  for select using (auth.uid() = user_a_id or auth.uid() = user_b_id);

create policy "Relationship parties can update" on relationships
  for update using (auth.uid() = user_a_id or auth.uid() = user_b_id);

create policy "Users can create relationships" on relationships
  for insert with check (auth.uid() = user_a_id);

-- RLS Politikaları: invitations
-- Oluşturan okuyabilir/güncelleyebilir; davetli de okuyabilir
create policy "Inviter can view own invitations" on invitations
  for select using (auth.uid() = inviter_id);

create policy "Invitee can view invitation" on invitations
  for select using (auth.uid() = invitee_id);

create policy "Users can create invitations" on invitations
  for insert with check (auth.uid() = inviter_id);

create policy "Parties can update invitation status" on invitations
  for update using (auth.uid() = inviter_id or auth.uid() = invitee_id);

-- Timestamp trigger fonksiyonu
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = timezone('utc'::text, now());
  return new;
end;
$$ language 'plpgsql';

-- Updated_at triggerları
create trigger profiles_updated_at
  before update on profiles
  for each row
  execute function update_updated_at_column();

create trigger relationships_updated_at
  before update on relationships
  for each row
  execute function update_updated_at_column();

-- Tablo erişim yetkileri (Supabase RLS ile birlikte gerekli)
grant usage on schema public to authenticated;
grant usage on schema public to anon;

grant select, insert, update on profiles to authenticated;
grant select on profiles to anon;

grant select, insert, update on relationships to authenticated;
grant select on relationships to anon;

grant select, insert, update on invitations to authenticated;
grant select on invitations to anon;
