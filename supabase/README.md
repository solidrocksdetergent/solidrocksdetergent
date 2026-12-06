# Supabase project setup

This app uses the connected Supabase project with Supabase Auth and the public-schema RLS policies defined in `migrations/20261205000000_phase_1_foundation.sql`.

## First Owner account

The database does not expose public sign-up or let an unassigned user grant themselves a role. Create the first Owner through the Supabase dashboard:

1. In **Authentication â†’ Users**, add the Owner's work email and temporary password. Confirm the email if the project requires it.
2. Copy the new Auth user's UUID.
3. In **SQL Editor**, replace the two placeholders below with the Auth UUID and Owner's display name, then run the statements.

```sql
insert into public.user_profiles (user_id, company_id, full_name)
select 'AUTH_USER_UUID'::uuid, c.id, 'OWNER_DISPLAY_NAME'
from public.companies c
where c.slug = 'solid-rock-detergent';

insert into public.user_roles (company_id, user_id, role_id)
select c.id, p.user_id, r.id
from public.companies c
join public.user_profiles p on p.company_id = c.id
join public.roles r on r.slug = 'owner'
where c.slug = 'solid-rock-detergent'
  and p.user_id = 'AUTH_USER_UUID'::uuid;
```

After that, sign in through the app. Manager accounts must be created in Supabase Auth and linked to a company profile and the appropriate role. The app intentionally has no public sign-up or role selector.

## Local app configuration

Copy `.env.example` to `.env.local` and set the Supabase project URL and **publishable** key. Do not use a service-role or secret key in the React application.


