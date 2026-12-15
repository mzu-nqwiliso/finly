-- FINLYY | Stage 1: expand profiles, prepare version 2, preserve old clients.
-- Apply once, after backing up the database. No accounts are deleted.
begin;

alter table public.profiles
    add column first_name text,
    add column last_name text,
    add column country_code text,
    add column financial_objectives text[] not null default array[]::text[],
    add column financial_objectives_completed boolean not null default false,
    add column notification_setup_completed boolean not null default false,
    add column onboarding_completed_at timestamptz,
    add column onboarding_version smallint not null default 1;

-- Only copy structured name fields. Keep full_name and username intact.
-- Do not invent a surname, country, past completion date or consent.
update public.profiles as p
set first_name = coalesce(
        nullif(btrim(u.raw_user_meta_data ->> 'given_name'), ''),
        nullif(btrim(u.raw_user_meta_data ->> 'first_name'), '')
    ),
    last_name = coalesce(
        nullif(btrim(u.raw_user_meta_data ->> 'family_name'), ''),
        nullif(btrim(u.raw_user_meta_data ->> 'last_name'), '')
    )
from auth.users as u
where p.id = u.id
  and (coalesce(nullif(btrim(u.raw_user_meta_data ->> 'given_name'), ''),
                nullif(btrim(u.raw_user_meta_data ->> 'first_name'), '')) is not null
       or coalesce(nullif(btrim(u.raw_user_meta_data ->> 'family_name'), ''),
                   nullif(btrim(u.raw_user_meta_data ->> 'last_name'), '')) is not null);

-- Existing format checks are equivalent; retain one. These are format
-- checks only. Product-supported country/currency lists are a later step.
alter table public.profiles
    drop constraint if exists profiles_currency_format,
    drop constraint if exists profiles_preferred_currency_format,
    drop constraint if exists profiles_onboarding_check,
    drop constraint if exists profiles_onboarding_requirements,
    add constraint profiles_preferred_currency_format
        check (preferred_currency is null or preferred_currency ~ '^[A-Z]{3}$'),
    add constraint profiles_onboarding_version_check
        check (onboarding_version in (1, 2)),
    add constraint profiles_first_name_nonblank
        check (first_name is null or btrim(first_name) <> ''),
    add constraint profiles_last_name_nonblank
        check (last_name is null or btrim(last_name) <> ''),
    add constraint profiles_country_code_format
        check (country_code is null or country_code ~ '^[A-Z]{2}$'),
    add constraint profiles_financial_objectives_valid check (
        coalesce(array_ndims(financial_objectives), 1) = 1
        and array_position(financial_objectives, null) is null
        and cardinality(financial_objectives) <= 8
        and financial_objectives <@ array[
            'track_income_expenses', 'understand_spending', 'manage_budget',
            'build_savings', 'reduce_debt', 'financial_goals',
            'consolidate_finances', 'improve_financial_habits'
        ]::text[]
    ),
    add constraint profiles_onboarding_requirements check (
        not onboarding_completed
        or (
            onboarding_version = 1
            and username is not null
            and preferred_currency is not null
        )
        or (
            onboarding_version = 2
            and first_name is not null
            and country_code is not null
            and preferred_currency is not null
            and financial_objectives_completed
            and notification_setup_completed
            and onboarding_completed_at is not null
        )
    ),
    add constraint profiles_onboarding_timestamp_check check (
        onboarding_completed_at is null or onboarding_completed
    );

-- Retain full_name for old clients, stop automatic avatar import.
-- Existing avatar values are deliberately not cleared.
create or replace function public.handle_new_finly_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
    insert into public.profiles (id, full_name, first_name, last_name)
    values (
        new.id,
        coalesce(nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''),
                 nullif(btrim(new.raw_user_meta_data ->> 'name'), '')),
        coalesce(nullif(btrim(new.raw_user_meta_data ->> 'given_name'), ''),
                 nullif(btrim(new.raw_user_meta_data ->> 'first_name'), '')),
        coalesce(nullif(btrim(new.raw_user_meta_data ->> 'family_name'), ''),
                 nullif(btrim(new.raw_user_meta_data ->> 'last_name'), ''))
    ) on conflict (id) do nothing;
    return new;
end;
$function$;

revoke execute on function public.handle_new_finly_user()
from public, anon, authenticated;

-- Preserve RLS policies; narrow effective privileges explicitly.
-- Legacy direct completion is intentionally retained for version 1 only.
alter table public.profiles enable row level security;
revoke all on table public.profiles from public, anon, authenticated;
revoke all (id, username, full_name, avatar_url, preferred_currency,
    onboarding_completed, created_at, updated_at, first_name, last_name,
    country_code, financial_objectives, financial_objectives_completed,
    notification_setup_completed, onboarding_completed_at, onboarding_version)
on public.profiles from public, anon, authenticated;
grant select on table public.profiles to authenticated;
grant update (username, full_name, avatar_url, preferred_currency,
    onboarding_completed, first_name, last_name, country_code)
on public.profiles to authenticated;

-- Prepared v2 RPCs. Keep execution unavailable to app clients until the
-- authentication and routing cutover is implemented and tested.
create function public.save_financial_objectives(p_objectives text[])
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
    v_user_id uuid := auth.uid();
    v_objectives text[];
begin
    if v_user_id is null then
        raise exception 'Authentication required' using errcode = '42501';
    end if;
    if p_objectives is null
        or coalesce(array_ndims(p_objectives), 1) <> 1
        or array_position(p_objectives, null) is not null
        or not (p_objectives <@ array[
            'track_income_expenses', 'understand_spending', 'manage_budget',
            'build_savings', 'reduce_debt', 'financial_goals',
            'consolidate_finances', 'improve_financial_habits'
        ]::text[])
    then
        raise exception 'Invalid financial objectives' using errcode = '22023';
    end if;
    select coalesce(array_agg(distinct objective order by objective), array[]::text[])
    into v_objectives from unnest(p_objectives) as t(objective);
    update public.profiles
    set financial_objectives = v_objectives,
        financial_objectives_completed = true
    where id = v_user_id and onboarding_version = 2 and not onboarding_completed;
    if not found then
        raise exception 'No active version 2 onboarding profile' using errcode = '55000';
    end if;
    return true;
end;
$function$;

create function public.complete_notification_setup()
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
    v_user_id uuid := auth.uid();
begin
    if v_user_id is null then
        raise exception 'Authentication required' using errcode = '42501';
    end if;
    update public.profiles
    set notification_setup_completed = true
    where id = v_user_id and onboarding_version = 2 and not onboarding_completed;
    if not found then
        raise exception 'No active version 2 onboarding profile' using errcode = '55000';
    end if;
    return true;
end;
$function$;

-- Profile validation only at this stage. Before exposing this RPC to
-- authenticated clients, add and test the trusted authentication/password
-- establishment requirements and recovery restrictions.
create function public.complete_onboarding()
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
    v_user_id uuid := auth.uid();
    v_profile public.profiles%rowtype;
begin
    if v_user_id is null then
        raise exception 'Authentication required' using errcode = '42501';
    end if;
    select * into v_profile from public.profiles
    where id = v_user_id for update;
    if not found or v_profile.onboarding_version <> 2 then
        raise exception 'No version 2 onboarding profile' using errcode = '55000';
    end if;
    if v_profile.onboarding_completed then
        return true;
    end if;
    if v_profile.first_name is null or v_profile.country_code is null
        or v_profile.preferred_currency is null
        or not v_profile.financial_objectives_completed
        or not v_profile.notification_setup_completed then
        raise exception 'Complete the remaining onboarding steps first' using errcode = '23514';
    end if;
    update public.profiles set onboarding_completed = true,
        onboarding_completed_at = now()
    where id = v_user_id;
    return true;
end;
$function$;

revoke all on function public.save_financial_objectives(text[]) from public, anon, authenticated;
revoke all on function public.complete_notification_setup() from public, anon, authenticated;
revoke all on function public.complete_onboarding() from public, anon, authenticated;

commit;
