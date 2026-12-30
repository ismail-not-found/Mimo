-- Ensure existing Supabase projects publish relationship changes to Realtime.
-- Idempotent so it is safe when the table was already added by migration 005.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'relationships'
  ) then
    alter publication supabase_realtime add table public.relationships;
  end if;
end;
$$;
