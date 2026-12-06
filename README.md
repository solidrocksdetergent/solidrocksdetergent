# Solid Rock Detergent CleanOps

Mobile-first React and Supabase operations app for Solid Rock Detergent. The first configured product is Glow Soap; operational records are product-linked so additional products can be added without rebuilding the app.

## Local setup

1. Install Node.js and run `npm install`.
2. Copy `.env.example` to `.env.local` and add the Supabase project URL and publishable key.
3. Run `npm run dev` and open the local Vite URL shown in the terminal.

Never put a Supabase service-role or secret key in the browser app. `.env.local`, dependencies, and build output are excluded from Git.

## Build

Run `npm run build` to type-check and create the production bundle.

## Database and access

The `supabase/migrations` directory contains the staged database schema and security policies. The connected Supabase project is managed through the Supabase integration. See [`supabase/README.md`](supabase/README.md) for first Owner account setup.

Manager access is role-based and enforced with database row-level security. Manager invitations require Owner approval through the `hr-approve-access` Edge Function.

