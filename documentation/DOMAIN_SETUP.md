# Store domains and DNS

The code is prepared to resolve `store-slug.dropceni.com` to an active store through `stores.slug`. The `proxy.ts` rewrite only runs when `NEXT_PUBLIC_STORE_DOMAIN` is configured, and `storefront_products` returns a restricted public product projection. This code does not make the subdomains live.

## Required external setup

1. Point the apex/root domain and `www` to the chosen Next.js host.
2. Add a wildcard DNS record (`*.dropceni.com`) using the exact record type/target supplied by that host.
3. Configure and verify both apex and wildcard domains with the host.
4. Enable wildcard TLS certificates/HTTPS. A wildcard certificate may require DNS-based ACME validation.
5. Set `NEXT_PUBLIC_STORE_DOMAIN=dropceni.com` in the web deployment and redeploy.
6. Ensure the hosting proxy forwards the requested host reliably and blocks host-header spoofing.
7. Test active, inactive, unknown, reserved, and malformed store slugs over HTTPS.

Do not configure `admin`, `api`, or `www` as store names. Production DNS/TLS and host routing must be verified before publishing store links.
