begin;

-- Create profiles table
create table public.profiles (
    id uuid primary key
        references auth.users(id) on delete cascade,

    username text unique,
    full_name text,
    avatar_url text,

    preferred_currency text not null default 'ZAR',
    onboarding_completed boolean not null default false,

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint profiles_username_format
        check (username ~ '^[a-z0-9_]{3,30}$'),

    constraint profiles_currency_format
        check (preferred_currency ~ '^[A-Z]{3}$'),

    constraint profiles_onboarding_check
        check (not onboarding_completed or username is not null)
);


-- Enable Row Level Security
alter table public.profiles enable row level security;


-- Configure table permissions
revoke all on table public.profiles
from public, anon, authenticated;

grant select on table public.profiles
to authenticated;

grant update (
    username,
    full_name,
    avatar_url,
    preferred_currency,
    onboarding_completed
) on table public.profiles
to authenticated;


-- Users can view their own profile
create policy "Users can view their own profile"
on public.profiles
for select
to authenticated
using ((select auth.uid()) = id);


-- Users can update their own profile
create policy "Users can update their own profile"
on public.profiles
for update
to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);


-- Automatically update profile timestamps
create function public.set_profile_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row
execute function public.set_profile_updated_at();


-- Automatically create a profile for new users
create function public.handle_new_finly_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (
        id,
        full_name,
        avatar_url
    )
    values (
        new.id,
        coalesce(
            new.raw_user_meta_data ->> 'full_name',
            new.raw_user_meta_data ->> 'name'
        ),
        new.raw_user_meta_data ->> 'avatar_url'
    )
    on conflict (id) do nothing;

    return new;
end;
$$;


-- Create profile after authentication user registration
create trigger on_finly_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_finly_user();


-- Prevent direct execution of trigger functions
revoke execute on function public.handle_new_finly_user()
from public, anon, authenticated;

revoke execute on function public.set_profile_updated_at()
from public, anon, authenticated;


-- Create profiles for existing authenticated users
insert into public.profiles (
    id,
    full_name,
    avatar_url,
    created_at
)
select
    id,
    coalesce(
        raw_user_meta_data ->> 'full_name',
        raw_user_meta_data ->> 'name'
    ),
    raw_user_meta_data ->> 'avatar_url',
    created_at
from auth.users
on conflict (id) do nothing;

commit;