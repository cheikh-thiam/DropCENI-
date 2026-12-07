# Next.js web

The web project uses Next.js App Router, React, TypeScript, Tailwind CSS, Supabase SSR, and server actions.

```bash
cd web
cp .env.example .env.local
npm install
npm run dev
```

Routes:

- `/`: responsive marketing page
- `/auth/sign-up`, `/auth/sign-in`, `/auth/verify`, `/auth/forgot-password`, `/auth/reset-password`
- `/questionnaire`: stores declared onboarding answers in Supabase
- `/dashboard`: overview; `/dashboard/store`, `/dashboard/products`, `/dashboard/orders`, `/dashboard/calculator`
- `/admin`: server-side role gate and overview
- `/{store-slug}` on a configured wildcard domain is internally routed to the public store resolver

The app shows setup instructions when Supabase configuration is absent. Dashboard values are queried or displayed as unavailable; they are not fabricated. `npm run lint`, `npm run typecheck`, and `npm run build` are the local web checks.

The generic dashboard sections for AI Ads, suppliers, messages, subscription, profile, and support are explicit integration states, not complete CRUD modules.
