-- Restore the private storage bucket used by drawing uploads.
insert into storage.buckets (id, name, public)
values ('note-images', 'note-images', false)
on conflict (id) do update set public = false;

drop policy if exists "Users can upload their own note images" on storage.objects;
create policy "Users can upload their own note images"
on storage.objects
for insert to authenticated
with check (
  bucket_id = 'note-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Connected users can view note images" on storage.objects;
create policy "Connected users can view note images"
on storage.objects
for select to authenticated
using (
  bucket_id = 'note-images'
  and exists (
    select 1
    from public.notes n
    where n.image_url = storage.objects.name
      and auth.uid() in (n.sender_id, n.recipient_id)
  )
);
