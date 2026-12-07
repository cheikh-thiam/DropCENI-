# Architecture

## Components

- `web/`: Next.js App Router user-facing site and admin route. Supabase SSR reads/refreshes sessions. Authenticated dashboard pages call Supabase with the user's session, so PostgreSQL RLS remains authoritative.
- `mobile/`: Flutter client with Supabase Auth and database-backed catalogue/orders. The app expects the same schema and RLS.
- `backend/supabase/migrations/`: PostgreSQL schema, constraints, role/entitlement helpers, RLS, Storage policies, Realtime publication setup, and privileged RPCs.
- `backend/supabase/functions/`: Edge Functions. `admin-order-status` delegates to an RPC that independently verifies the admin claim in the database. `ai-ads` verifies authentication/entitlement and refuses to generate until an adapter is configured.
- `backend/providers/`: replaceable payment contract. The web AI provider interface lives in `web/src/lib/ai/provider.ts`.

## Trust boundaries

1. Browser/mobile clients contain only the Supabase public anon key. RLS controls every database row.
2. `profiles.role` is not updateable by the profile owner. Admin UI additionally checks the role on the server.
3. Official order state transitions are atomic in the database RPC and create a status-history row, notification, and admin audit entry in the same transaction.
4. No direct client insert/update/delete permissions are granted for order state or payment transactions.
5. API keys for future AI/payment services remain server-side.

## Current feature status

Runnable foundations: marketing page, email/password registration and sign-in, email OTP verification, password reset, onboarding persistence, dashboard, product/order reads, store account view, FCFA profit calculator, admin guard/overview, connected Flutter auth/onboarding/catalogue/orders, and base schema.

Not complete/integrated: full admin CRUD screens, store editor, checkout/order creation, customer-facing checkout, persisted chat UI, push notifications, payment webhooks, social auth setup, actual AI provider, and production DNS/hosting. These depend on provider credentials, operational decisions, and/or further implementation; no placeholder claims these are live.

## Data flow

```text
Flutter / Next.js
  ├─ Supabase Auth session
  ├─ Supabase Data API ── RLS ── PostgreSQL
  ├─ Supabase Storage ─── Storage RLS
  └─ Supabase Edge Functions ── authenticated provider adapters
```

Supabase service-role credentials must only be used in trusted server/Edge Function contexts. Prefer user-scoped JWT clients and narrow `SECURITY DEFINER` RPCs for operations that require elevated privileges.
