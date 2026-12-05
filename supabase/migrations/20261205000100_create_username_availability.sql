begin;

create or replace function public.check_username_availability(
    p_username text
)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
    -- Require authentication
    if auth.uid() is null then
        raise exception 'Authentication required'
            using errcode = '42501';
    end if;

    -- Validate username format
    if p_username is null
        or p_username !~ '^[a-z0-9_]{3,30}$'
    then
        return false;
    end if;

    -- Check whether another user owns the username
    return not exists (
        select 1
        from public.profiles
        where username = p_username
          and id <> auth.uid()
    );
end;
$$;

-- Restrict function access
revoke all on function public.check_username_availability(text)
from public, anon, authenticated;

grant execute on function public.check_username_availability(text)
to authenticated;

commit;