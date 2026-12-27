-- Mimo: allow profile reads only between active connections and make invitation
-- lookup/acceptance atomic without exposing all unclaimed invitation codes.

alter table public.notes
  add column if not exists updated_at timestamptz not null default now();

alter table public.profiles
  add column if not exists avatar_emoji text;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'notes'
  ) then
    alter publication supabase_realtime add table public.notes;
  end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'relationships'
  ) then
    alter publication supabase_realtime add table public.relationships;
  end if;
end;
$$;

drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own and connected profiles" on public.profiles
  for select to authenticated
  using (
    auth.uid() = id
    or exists (
      select 1
      from public.relationships r
      where r.status = 'active'
        and auth.uid() in (r.user_a_id, r.user_b_id)
        and id in (r.user_a_id, r.user_b_id)
    )
  );

drop policy if exists "Sender can insert notes" on public.notes;
create policy "Connected sender can insert notes" on public.notes
  for insert to authenticated
  with check (
    auth.uid() = sender_id
    and exists (
      select 1
      from public.relationships r
      where r.status = 'active'
        and sender_id in (r.user_a_id, r.user_b_id)
        and recipient_id in (r.user_a_id, r.user_b_id)
        and sender_id <> recipient_id
    )
  );

update storage.buckets
set public = false
where id = 'note-images';

drop policy if exists "Connected users can view note images" on storage.objects;
create policy "Connected users can view note images" on storage.objects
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

create or replace function public.lookup_invitation_by_code(p_code text)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'id', i.id,
    'code', i.code,
    'inviter_id', i.inviter_id,
    'invitee_id', i.invitee_id,
    'status', i.status,
    'expires_at', i.expires_at,
    'created_at', i.created_at,
    'accepted_at', i.accepted_at,
    'relationship_id', i.relationship_id,
    'inviter_nickname', p.nickname
  )
  from public.invitations i
  join public.profiles p on p.id = i.inviter_id
  where i.code = upper(trim(p_code))
    and i.status = 'pending'
    and i.invitee_id is null
    and i.expires_at > now()
    and i.inviter_id <> auth.uid()
  limit 1;
$$;

create or replace function public.accept_invitation(p_invitation_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  current_invitation public.invitations%rowtype;
  current_relationship public.relationships%rowtype;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  select * into current_invitation
  from public.invitations
  where id = p_invitation_id
  for update;

  if not found then
    raise exception 'Invitation not found';
  end if;

  if current_invitation.status = 'accepted'
     and current_invitation.invitee_id = auth.uid()
     and current_invitation.relationship_id is not null then
    return current_invitation.relationship_id;
  end if;

  if current_invitation.status <> 'pending'
     or current_invitation.invitee_id is not null
     or current_invitation.expires_at <= now() then
    raise exception 'Invitation is no longer available';
  end if;

  if current_invitation.inviter_id = auth.uid() then
    raise exception 'You cannot accept your own invitation';
  end if;

  select * into current_relationship
  from public.relationships
  where least(user_a_id, user_b_id) = least(current_invitation.inviter_id, auth.uid())
    and greatest(user_a_id, user_b_id) = greatest(current_invitation.inviter_id, auth.uid())
  for update;

  if found and current_relationship.status = 'blocked' then
    raise exception 'This connection is blocked';
  elsif found then
    update public.relationships
    set status = 'active', updated_at = now()
    where id = current_relationship.id;
  else
    insert into public.relationships (user_a_id, user_b_id, status)
    values (current_invitation.inviter_id, auth.uid(), 'active')
    returning * into current_relationship;
  end if;

  update public.invitations
  set invitee_id = auth.uid(),
      status = 'accepted',
      accepted_at = now(),
      relationship_id = current_relationship.id
  where id = p_invitation_id;

  return current_relationship.id;
end;
$$;

revoke all on function public.lookup_invitation_by_code(text) from public, anon;
grant execute on function public.lookup_invitation_by_code(text) to authenticated;
revoke all on function public.accept_invitation(uuid) from public, anon;
grant execute on function public.accept_invitation(uuid) to authenticated;
