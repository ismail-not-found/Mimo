-- Let either participant remove a shared note from the conversation.
create policy "Participants can delete notes"
  on public.notes
  for delete to authenticated
  using (auth.uid() in (sender_id, recipient_id));

-- Remove an attached image before deleting its note row.
create policy "Participants can delete note images"
  on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'note-images'
    and exists (
      select 1
      from public.notes n
      where n.image_url = storage.objects.name
        and auth.uid() in (n.sender_id, n.recipient_id)
    )
  );
