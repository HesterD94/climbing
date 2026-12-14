-- Run once in Supabase SQL Editor for an existing climbing tracker.

alter table public.sends
  add column if not exists environment text;

-- Before continuing, add UPDATE statements here to classify every existing
-- location as 'indoor' or 'outdoor'. For example:
-- update public.sends set environment = 'indoor'
-- where gym_crag in ('Example gym');
-- update public.sends set environment = 'outdoor'
-- where gym_crag in ('Example crag');

do $$
begin
  if exists (
    select 1
    from public.sends
    where environment is null
  ) then
    raise exception
      'Classify every existing send as indoor or outdoor, then rerun this migration.';
  end if;
end
$$;

alter table public.sends
  alter column environment set not null;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'sends_environment_check'
      and conrelid = 'public.sends'::regclass
  ) then
    alter table public.sends
      add constraint sends_environment_check
      check (environment in ('indoor', 'outdoor'));
  end if;
end
$$;

-- Keep the public dashboard view in sync without exposing user_id.
create or replace view public.public_sends
with (security_invoker = false) as
select
  id,
  gym_crag,
  sent_on,
  route,
  grade,
  ascent_type,
  style,
  environment
from public.sends;

grant select on public.public_sends to anon, authenticated;
