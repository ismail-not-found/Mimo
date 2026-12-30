-- Allow a user to save a note for themselves without creating a relationship.
alter table public.notes drop constraint if exists valid_recipient;

drop policy if exists "Relationship parties can view notes" on public.notes;
create policy "Users can view personal and connected notes" on public.notes
  for select to authenticated
  using (
    (sender_id = auth.uid() and recipient_id = auth.uid())
    or exists (
      select 1 from public.relationships r
      where r.status = 'active'
        and auth.uid() in (r.user_a_id, r.user_b_id)
        and sender_id in (r.user_a_id, r.user_b_id)
        and recipient_id in (r.user_a_id, r.user_b_id)
    )
  );

drop policy if exists "Connected sender can insert notes" on public.notes;
create policy "Sender can save personal or connected notes" on public.notes
  for insert to authenticated
  with check (
    auth.uid() = sender_id
    and (
      recipient_id = auth.uid()
      or exists (
        select 1 from public.relationships r
        where r.status = 'active'
          and sender_id in (r.user_a_id, r.user_b_id)
          and recipient_id in (r.user_a_id, r.user_b_id)
      )
    )
  );

drop policy if exists "Note viewers can view assets" on public.note_assets;
create policy "Note viewers can view assets" on public.note_assets
  for select to authenticated
  using (
    exists (
      select 1 from public.notes n
      where n.id = note_id
        and (
          (n.sender_id = auth.uid() and n.recipient_id = auth.uid())
          or exists (
            select 1 from public.relationships r
            where r.status = 'active'
              and auth.uid() in (r.user_a_id, r.user_b_id)
              and n.sender_id in (r.user_a_id, r.user_b_id)
              and n.recipient_id in (r.user_a_id, r.user_b_id)
          )
        )
    )
  );
