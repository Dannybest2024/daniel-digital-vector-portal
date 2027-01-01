-- DANNY TECHVERSE membership profile table
-- Run this in Supabase Dashboard -> SQL Editor.
-- Supabase Auth stores credentials securely; this table stores member profile/role/status.

create table if not exists public.dt_member_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  role text not null default 'member' check (role in ('member','admin')),
  membership_status text not null default 'pending'
    check (membership_status in ('pending','active','suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.dt_member_profiles enable row level security;

-- Members can read only their own profile.
create policy "Members can view own profile"
on public.dt_member_profiles for select
to authenticated
using (auth.uid() = id);

-- A signed-in member can insert only their own profile and cannot self-assign admin.
create policy "Members can create own profile"
on public.dt_member_profiles for insert
to authenticated
with check (auth.uid() = id and role = 'member');

-- Members can update their own basic profile, but not role or membership status.
create policy "Members can update own profile"
on public.dt_member_profiles for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id and role = 'member');

-- Create a profile automatically whenever a user registers.
create or replace function public.dt_handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.dt_member_profiles (id, full_name, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    coalesce(new.raw_user_meta_data ->> 'phone', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists dt_auth_user_created on auth.users;
create trigger dt_auth_user_created
after insert on auth.users
for each row execute procedure public.dt_handle_new_user();

-- IMPORTANT: Promote your own verified account to admin only after registering.
-- Replace YOUR_AUTH_USER_UUID with your actual user UUID from Supabase Authentication -> Users.
-- Run this statement separately in the SQL Editor:
-- update public.dt_member_profiles set role='admin', membership_status='active'
-- where id='YOUR_AUTH_USER_UUID';
