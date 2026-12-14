-- Align the sends grade constraint with the grades accepted by assets/app.js.
-- Run once in Supabase SQL Editor for an existing tracker database.

begin;

do $$
begin
  if exists (
    select 1
    from public.sends
    where grade is null
      or grade not in (
        '5a', '5a+', '5b', '5b+', '5c', '5c+',
        '6a', '6a+', '6b', '6b+', '6c', '6c+',
        '7a', '7a+', '7b', '7b+', '7c', '7c+',
        '8a', '8a+', '8b', '8b+', '8c', '8c+',
        '9a', '9a+', '9b', '9b+', '9c', '9c+'
      )
  ) then
    raise exception
      'Existing sends contain grades not supported by this dashboard; inspect them before applying this migration.';
  end if;
end
$$;

alter table public.sends
  drop constraint if exists sends_grade_check;

alter table public.sends
  add constraint sends_grade_check
  check (
    grade in (
      '5a', '5a+', '5b', '5b+', '5c', '5c+',
      '6a', '6a+', '6b', '6b+', '6c', '6c+',
      '7a', '7a+', '7b', '7b+', '7c', '7c+',
      '8a', '8a+', '8b', '8b+', '8c', '8c+',
      '9a', '9a+', '9b', '9b+', '9c', '9c+'
    )
  );

commit;
