create table public._setup_check (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade
);
alter table public._setup_check enable row level security;

revoke all on public._setup_check from public, anon, authenticated;
grant select, insert, delete on public._setup_check to authenticated;
create policy "Read own check" on public._setup_check for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "Create own check" on public._setup_check for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Delete own check" on public._setup_check for delete to authenticated
  using ((select auth.uid()) = user_id);

-- One transaction leaves no stray row, even if the read or delete fails.
create function public.technically_setup_check() returns boolean
language plpgsql security invoker set search_path = ''
as $$
declare
  check_id uuid;
  saved_id uuid;
begin
  insert into public._setup_check (user_id) values (auth.uid()) returning id into check_id;
  select id into strict saved_id from public._setup_check where id = check_id;
  delete from public._setup_check where id = saved_id returning id into strict saved_id;
  return saved_id = check_id;
end;
$$;
revoke all on function public.technically_setup_check() from public, anon;
grant execute on function public.technically_setup_check() to authenticated;
