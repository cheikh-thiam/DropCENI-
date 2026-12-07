# DropCENI

**Trouvez • Ajoutez • Vendez**

DropCENI is a Senegal-first commerce and dropshipping platform. This repository contains the first runnable product foundation: a responsive Next.js web app, a Flutter client source scaffold, Supabase PostgreSQL migrations with RLS, and server-side integration boundaries. It does not claim that external accounts, payments, video generation, or production domains are connected.

## Repository layout

```text
DropCENI/
├── mobile/                 # Flutter/Dart app source and tests
├── web/                    # Next.js, React, TypeScript, Tailwind
├── backend/
│   ├── providers/           # Replaceable server-side integration contracts
│   └── supabase/
│       ├── functions/       # Supabase Edge Functions
│       └── migrations/      # PostgreSQL schema, RLS, RPCs, Storage policies
├── documentation/          # Architecture, operations, and integration guides
├── assets/                 # Provisional DropCENI vector logo
├── scripts/                # Local verification helpers
├── .env.example
└── README.md
```

## Technologies

- Web: Next.js App Router, React, TypeScript, Tailwind CSS, Supabase SSR
- Mobile: Flutter, Dart, Supabase Flutter
- Backend: Supabase Auth, PostgreSQL, RLS, Storage, Realtime, Edge Functions
- Currency: XOF / FCFA

## Web setup

Requirements: Node.js 20.9+ and npm.

```bash
cd web
npm install
cp .env.example .env.local
npm run dev
```

Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` in `web/.env.local`. These are public client values and are safe only with the supplied RLS policies installed. Never expose a Supabase service-role key or third-party secret to the browser.

Useful commands, from `web/`:

```bash
npm run lint
npm run typecheck
npm run build
npm start
```

The public marketing page and profit calculator can be opened without backend credentials. Sign-up, protected user data, and admin access require a configured Supabase project.

## Supabase setup

1. Create a Supabase project and configure email confirmation/OTP in Auth.
2. From the repository root, install the Supabase CLI separately if needed.
3. Link the project and apply the migration with `supabase --workdir backend link` and `supabase --workdir backend db push`, or run the SQL in Supabase SQL Editor.
4. Configure Auth redirect URLs for the local web URL and production URL.
5. Add the project URL and anon/publishable key to `web/.env.local`.
6. Deploy Edge Functions from `backend/supabase/functions/` after setting their project secrets.

The migration creates the requested core tables, a configurable Free plan without an invented price/quota, private/public Storage buckets, Realtime publication membership when available, RLS policies, and server-controlled delivery-status RPC. Inspect and apply migrations to a disposable Supabase project before production.

## Mobile setup

The Android client is the native Flutter app in `mobile/` (not the web app). Install the Flutter stable SDK and Android SDK. From `mobile/`:

```bash
flutter create --platforms=android --org=sn.dropceni .
flutter pub get
flutter test
flutter build apk --debug
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

Every push or pull request affecting the mobile app also runs the **Android APK** GitHub Actions workflow. The workflow generates the native Android platform project before building. To test on a phone, open the successful workflow run, download the `dropceni-android-apk` artifact, extract it, and install `app-debug.apk`. Alternatively, use `adb install app-debug.apk`. This debug-signed APK is for device testing, not Play Store distribution.

The workflow accepts optional `SUPABASE_URL` and `SUPABASE_ANON_KEY` repository Actions secrets. Without them, the APK opens the existing Supabase setup screen; never provide a Supabase service-role key. Run iOS builds on macOS with Xcode configured. Social sign-in providers require credentials and redirect configuration in Supabase.

## Implemented boundaries and integrations

- Orders are read-only to merchants. Only the admin-checked `admin_update_order_status` RPC can change official delivery status.
- Admin role is read from the protected `profiles.role` database field; there is no client-side role toggle.
- Winning products are subject to subscription-feature RLS checks.
- User storefront routing and a safe public storefront RPC are prepared. Wildcard DNS, domain verification, TLS, and hosting configuration are still required.
- AI-video and payment adapters fail explicitly until official providers and credentials are configured. No real video or payment is simulated.
- Plan prices, quotas, and Standard/Pro rights are intentionally left unconfigured.

See [documentation/ARCHITECTURE.md](documentation/ARCHITECTURE.md), [documentation/DEPLOYMENT.md](documentation/DEPLOYMENT.md), and the other guides in `documentation/`.
