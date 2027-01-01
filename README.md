# DANNY TECHVERSE Registration & Membership Plugin

This package adds a browser-based registration/login/member portal to the supplied DANNY TECHVERSE HTML site.

## Package contents
- `index.html` — a copy of the supplied cleaned website with account buttons and modal integrated.
- `assets/account-config.js` — Supabase project configuration placeholders.
- `database/setup.sql` — profile table, signup trigger and Row Level Security policies.

## Important hosting note
Your current website is a static HTML site (Vercel). Secure registration requires an authentication/database service. This package uses Supabase Auth and PostgreSQL. It is not a standalone local-only HTML registration form.

## Setup
1. Create a project at https://supabase.com/.
2. In Supabase, open Project Settings -> API. Copy the Project URL and the `anon` / publishable public key.
3. Edit `assets/account-config.js` and replace both placeholders. Do not put a `service_role` key or database password in browser code.
4. In Supabase Dashboard -> SQL Editor, run the complete contents of `database/setup.sql`.
5. In Supabase Authentication -> URL Configuration, set your production website URL as the Site URL and add the same URL to Redirect URLs.
6. Deploy the package contents to your website hosting. Keep `index.html` and the `assets` folder at the same root level.
7. Register a test account and verify email. Then sign in and check the member dashboard.
8. To make your account an admin, find its UUID under Supabase Authentication -> Users. Run the commented UPDATE statement at the bottom of `database/setup.sql` after replacing the UUID.

## What is included
- Email/password registration
- Full name and phone captured during registration
- Email verification (configure in Supabase Auth)
- Email/password login and logout
- Password reset email
- Member dashboard showing role and membership status
- Profile-level Row Level Security

## Security and current limitations
- Never expose Supabase `service_role` keys in website code.
- The public browser key is safe only with the supplied Row Level Security policies enabled.
- The current dashboard is a member self-service view. It does not yet include a full admin management interface for listing, editing, approving, suspending or deleting members. Admin management should be implemented using a protected server-side endpoint or Supabase Edge Function; never bypass RLS by putting a service-role key in the browser.
- Membership status defaults to `pending`. An administrator can update it in Supabase using a trusted dashboard/database session.
- This integration does not modify the website's existing services, resource links, GTM tracking, or visual theme except for adding account controls and modal styling.

## Troubleshooting
If the portal says setup is required, check the two values in `assets/account-config.js`, confirm the SQL ran successfully, and redeploy.
