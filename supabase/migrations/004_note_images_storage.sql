-- Store drawing PNGs in a public bucket. Uploads are restricted to each
-- authenticated user's own folder (user-id/<file>.png).
insert into storage.buckets (id, name, public)
values ('note-images', 'note-images', true)
on conflict (id) do update set public = excluded.public;

create policy "Users can upload their own note images"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'note-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);
