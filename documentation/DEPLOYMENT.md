# Deployment

## Web

Deploy `web/` to a Next.js-compatible host. Set `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `NEXT_PUBLIC_APP_URL`, and `NEXT_PUBLIC_STORE_DOMAIN` as environment variables. Set matching Auth redirect URLs in Supabase. Configure the custom domain and TLS at the host; see `DOMAIN_SETUP.md`.

## Supabase

Apply the reviewed SQL migration, configure email confirmation and redirect URLs, deploy Edge Functions, set function secrets, and test RLS with a normal user and a separate admin account. Configure Storage and verify private AI paths cannot be read across accounts.

## Mobile

Generate native platforms with Flutter, configure Android signing and iOS signing profiles privately, and provide only public Supabase URL/key using build-time defines. iOS release builds require macOS/Xcode. No release artifact is built here.

## Production checklist

- Replace all example/empty environment values; never commit `.env.local`.
- Configure SPF/DKIM and Supabase email delivery for OTP/reset mail.
- Configure wildcard DNS/TLS only after choosing the web host.
- Review RLS with two normal accounts and an admin; test forbidden writes.
- Configure backups, monitoring, rate limits, privacy policy, and data retention.
- Obtain official Wave/Orange Money/AI provider credentials and approve their production access.
- Perform security, legal, performance, and mobile-store release reviews.

No production deployment, external API, DNS record, or payment account has been configured by this repository setup.
