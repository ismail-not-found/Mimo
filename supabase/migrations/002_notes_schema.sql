-- Mimo — Supabase schema extension
-- FAZE 3: notes, note_assets

-- 4. notes — Gönderilen/alınan notlar
create table notes (
  id uuid default gen_random_uuid() primary key,
  sender_id uuid references profiles(id) not null,
  recipient_id uuid references profiles(id) not null,
  type text not null default 'drawing' check (type in ('text', 'drawing', 'mixed')),
  content text, -- metin notu içeriği (text/mixed için)
  image_url text, -- çizim/sticker PNG'inin storage yolu (drawing/mixed için)
  expiration_date timestamp with time zone, -- opsiyonel disappearing note
  delivery_status text not null default 'sent' check (delivery_status in ('sent', 'delivered', 'seen')),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  delivered_at timestamp with time zone,
  seen_at timestamp with time zone,
  constraint valid_recipient check (sender_id <> recipient_id)
);

-- 5. note_assets — Notun ek dosyaları (çizim PNG, sticker, vb.)
create table note_assets (
  id uuid default gen_random_uuid() primary key,
  note_id uuid references notes(id) on delete cascade not null,
  asset_url text not null,
  asset_type text not null default 'image' check (asset_type in ('image', 'sticker')),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Indexler
create index idx_notes_sender on notes(sender_id);
create index idx_notes_recipient on notes(recipient_id);
create index idx_notes_recipient_status on notes(recipient_id, delivery_status);
create index idx_notes_created_at on notes(created_at);
create index idx_note_assets_note_id on note_assets(note_id);

-- RLS Etkinleştir
alter table notes enable row level security;
alter table note_assets enable row level security;

-- RLS Politikaları: notes
-- Sadece ilişkinin tarafları notu görebilir
create policy "Relationship parties can view notes" on notes
  for select using (
    exists (
      select 1 from relationships
      where (user_a_id = sender_id or user_b_id = sender_id)
        and (user_a_id = recipient_id or user_b_id = recipient_id)
        and status = 'active'
        and auth.uid() in (user_a_id, user_b_id)
    )
  );

-- Sadece gönderen notu oluşturabilir
create policy "Sender can insert notes" on notes
  for insert with check (auth.uid() = sender_id);

-- Alıcı delivery status'ını güncelleyebilir
create policy "Recipient can update delivery status" on notes
  for update using (auth.uid() = recipient_id)
  check (auth.uid() = recipient_id);

-- RLS Politikaları: note_assets
-- Notu görebilen asset'i de görebilir
create policy "Note viewers can view assets" on note_assets
  for select using (
    exists (
      select 1 from notes n
      join relationships r on (
        (r.user_a_id = n.sender_id or r.user_b_id = n.sender_id)
        and (r.user_a_id = n.recipient_id or r.user_b_id = n.recipient_id)
        and r.status = 'active'
        and auth.uid() in (r.user_a_id, r.user_b_id)
      )
      where n.id = note_id
    )
  );

-- Sadece notun göndereni asset ekleyebilir
create policy "Note sender can insert assets" on note_assets
  for insert with check (
    exists (
      select 1 from notes
      where id = note_id and sender_id = auth.uid()
    )
  );

-- Timestamp trigger
create trigger notes_updated_at
  before update on notes
  for each row
  execute function update_updated_at_column();

-- Tablo erişim yetkileri (Supabase RLS ile birlikte gerekli)
grant usage on schema public to authenticated;
grant usage on schema public to anon;

grant select, insert, update on notes to authenticated;
grant select on notes to anon;

grant select, insert, update on note_assets to authenticated;
grant select on note_assets to anon;
