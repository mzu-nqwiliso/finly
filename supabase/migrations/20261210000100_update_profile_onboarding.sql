begin;

-- New profiles must explicitly choose a currency during onboarding.
-- Preserve existing currency values and completed profiles.
alter table public.profiles
    alter column preferred_currency drop default,
    alter column preferred_currency drop not null;

-- Enforce both profile requirements before onboarding can be completed.
alter table public.profiles
    drop constraint if exists profiles_onboarding_check;

alter table public.profiles
    add constraint profiles_onboarding_check
    check (
        not onboarding_completed
        or (username is not null and preferred_currency is not null)
    );

commit;
