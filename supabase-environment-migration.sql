-- Run once in Supabase SQL Editor for an existing climbing tracker.
-- Before running, replace the example below with your exact indoor gym names.
-- Existing locations not listed here will be classified as outdoor.

alter table public.sends
  add column if not exists environment text;

update public.sends
set environment = case
  when gym_crag in (
    'REPLACE WITH YOUR INDOOR GYM NAME'
  ) then 'indoor'
  else 'outdoor'
end
where environment is null;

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

-- Keep the public view in sync without exposing user_id.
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

grant usage on schema public to anon, authenticated;
grant select on public.public_sends to anon, authenticated;
