# Database and Supabase

Apply `backend/supabase/migrations/202612060001_initial_schema.sql` to a new Supabase project. Review it in a development project before production. It creates profiles, onboarding, plans/features/subscriptions, product and supplier catalogues, stores/pages/settings, customers/orders/items/status history, conversations/messages, notifications, transactions/payment settings, AI generation/usage, support tickets, audit logs, and store visits.

## Important constraints

- Currency is XOF. Monetary values are integer FCFA amounts; payment amounts are not floating point.
- Only one store per owner is currently allowed; each store slug is unique and DNS-safe.
- One active subscription per user; a verified new user receives the Free plan.
- The seed Free plan has catalog/store/supplier-chat access configured, and no winning-product or AI-video access. No price or quota is seeded.
- The questionnaire accepts only the provided monthly goals. Goals are not earnings promises.

## RLS model

RLS is enabled on all application tables. User-facing policies scope profiles, onboarding, subscriptions, stores, store products, orders, messages, notifications, payment settings, AI records, and tickets to their owner/participants. Product visibility checks `has_feature('winning_products')`. Admin policies call the `SECURITY DEFINER` helper `is_admin()`, which checks the authenticated profile's role and active state.

The role field cannot be changed through the ordinary profile update grant. Never set admin by changing client metadata. Assign the role only through a tightly controlled Supabase SQL editor/operator process.

Merchants have read-only access to official order state. `admin_update_order_status(...)` verifies the database role and atomically updates the order, records its history, emits a notification row, and logs the admin activity.

`begin_ai_ad_generation(...)` checks an enabled AI feature, a configured quota, and an explicitly configured quota period (`month` or `subscription`) before atomically creating the job and recording usage. It fails closed when the administrator has not configured the quota or period; no quota value/period is seeded.

## Storage and Realtime

- `product-images`: public read, admin-only upload.
- `ai-uploads`: private, user-folder-scoped access.
- `ai-videos`: private read scoped to the user's UUID folder; trusted server-side code must write generated videos.
- `messages` and `notifications` are added to `supabase_realtime` when that publication exists.

No mobile/web message subscription UI or push delivery service is configured yet.

## Operations

Use the Supabase CLI to link/deploy in a local operator environment, not in application code. Keep project URL/public key in app env; keep service-role and provider keys only in server/Edge Function secrets. Configure database backups, log retention, and audit review before production.
