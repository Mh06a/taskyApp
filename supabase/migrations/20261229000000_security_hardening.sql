-- Tasky: per-user isolation (RLS), private avatars, size limits, account deletion.
--
-- Assumes the tables public.tasks, public.task_occurrences and public.profiles
-- already exist. It deletes no rows and drops no policy you created yourself:
-- the RESTRICTIVE policies below are ANDed with every other policy, so an
-- older, looser policy can no longer expose another user's rows.
-- Safe to run more than once. Everything is applied, or nothing.

begin;

do $$
declare t text;
begin
  foreach t in array array['tasks', 'task_occurrences', 'profiles'] loop
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = t
        and column_name = 'user_id' and data_type = 'uuid'
    ) then
      raise exception 'public.%.user_id must exist and have type uuid', t;
    end if;
  end loop;
end $$;

-- 1. Row Level Security -----------------------------------------------------

alter table public.tasks enable row level security;
alter table public.task_occurrences enable row level security;
alter table public.profiles enable row level security;

revoke all on public.tasks, public.task_occurrences, public.profiles from anon;
grant select, insert, update, delete
  on public.tasks, public.task_occurrences, public.profiles to authenticated;

drop policy if exists tasky_tasks_own on public.tasks;
create policy tasky_tasks_own on public.tasks
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists tasky_tasks_guard on public.tasks;
create policy tasky_tasks_guard on public.tasks
  as restrictive for all to public
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists tasky_profiles_own on public.profiles;
create policy tasky_profiles_own on public.profiles
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists tasky_profiles_guard on public.profiles;
create policy tasky_profiles_guard on public.profiles
  as restrictive for all to public
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists tasky_occurrences_own on public.task_occurrences;
create policy tasky_occurrences_own on public.task_occurrences
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- An occurrence must also belong to one of the user's own tasks.
drop policy if exists tasky_occurrences_guard on public.task_occurrences;
create policy tasky_occurrences_guard on public.task_occurrences
  as restrictive for all to public
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.tasks t
      where t.id = parent_task_id and t.user_id = (select auth.uid())
    )
  );

-- 2. Avatars: private bucket, one folder per user -----------------------------

insert into storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
values
  ('tasky-avatars', 'tasky-avatars', false, 5242880,
   array['image/png', 'image/jpeg', 'image/webp'])
on conflict (id) do update set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists tasky_avatars_own on storage.objects;
create policy tasky_avatars_own on storage.objects
  for all to authenticated
  using (
    bucket_id = 'tasky-avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'tasky-avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Other buckets are not affected by this policy.
drop policy if exists tasky_avatars_guard on storage.objects;
create policy tasky_avatars_guard on storage.objects
  as restrictive for all to public
  using (
    bucket_id <> 'tasky-avatars'
    or (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id <> 'tasky-avatars'
    or (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- 3. Size limits ---------------------------------------------------------------
-- Wider than the limits in the app: the app counts visible characters, and one
-- emoji can be several code points here. NOT VALID: applies to new writes only,
-- so existing rows cannot make this migration fail.

alter table public.tasks drop constraint if exists tasky_tasks_size;
alter table public.tasks add constraint tasky_tasks_size check (
  char_length(title) between 1 and 800
  and char_length(coalesce(description, '')) <= 3000
  and char_length(coalesce(recurrence_rule::text, '')) <= 1000
) not valid;

alter table public.profiles drop constraint if exists tasky_profiles_size;
alter table public.profiles add constraint tasky_profiles_size check (
  char_length(name) <= 400
  and char_length(coalesce(quote, '')) <= 1200
  and char_length(coalesce(avatar_path, '')) <= 300
) not valid;

-- 4. A device with a wrong clock must not win every sync forever ----------------

create or replace function public.tasky_clamp_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.updated_at > now() then
    new.updated_at := now();
  end if;
  return new;
end $$;

drop trigger if exists tasky_clamp_updated_at on public.tasks;
create trigger tasky_clamp_updated_at before insert or update on public.tasks
  for each row execute function public.tasky_clamp_updated_at();

drop trigger if exists tasky_clamp_updated_at on public.task_occurrences;
create trigger tasky_clamp_updated_at
  before insert or update on public.task_occurrences
  for each row execute function public.tasky_clamp_updated_at();

drop trigger if exists tasky_clamp_updated_at on public.profiles;
create trigger tasky_clamp_updated_at before insert or update on public.profiles
  for each row execute function public.tasky_clamp_updated_at();

-- 5. Account deletion ------------------------------------------------------------
-- Takes no argument on purpose: a user can only ever delete their own account.

create or replace function public.delete_own_account()
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  delete from public.task_occurrences where user_id = uid;
  delete from public.tasks where user_id = uid;
  delete from public.profiles where user_id = uid;
  delete from auth.users where id = uid;
end $$;

revoke all on function public.delete_own_account() from public, anon;
grant execute on function public.delete_own_account() to authenticated;

commit;
