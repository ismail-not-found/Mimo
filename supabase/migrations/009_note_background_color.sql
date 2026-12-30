-- Persist the selected paper color so it is shown consistently in notes and widgets.
alter table public.notes
  add column if not exists background_color text not null default '#FEFBF4';
