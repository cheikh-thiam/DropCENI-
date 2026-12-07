# DropCENI AI Ads integration

The replaceable interface is in `web/src/lib/ai/provider.ts`; it declares script generation, video generation, status lookup, and download methods. Its default provider is deliberately unconfigured and throws. The Supabase `ai-ads` function checks a valid user and the `ai_video_generation` entitlement, then returns `501 provider_not_configured`. It never reports a fake video.

To connect a provider:

1. Select an official provider and obtain its API terms and credentials.
2. Implement an adapter behind `AIAdProvider`; do not change app callers.
3. Store keys in server/Edge Function secrets only.
4. Validate images, user ownership, product rights, video duration, cost, and provider callbacks.
5. Implement idempotent jobs, status persistence, retries, cancellation, and private Storage writes.
6. Configure administrator-owned plan feature flags, integer quotas, and an explicit `quota_period` (`month` or `subscription`) before enabling video generation. The database reservation RPC fails closed if any setting is missing.
7. Test provider timeouts, moderation errors, and storage download authorization.

Plan prices, quota amounts, and quota periods are not set in this repository. No video-generation service is connected.
