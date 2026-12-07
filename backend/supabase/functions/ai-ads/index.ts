import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": Deno.env.get("APP_ORIGIN") ?? "https://dropceni.com",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (request.method !== "POST") return Response.json({ error: "method_not_allowed" }, { status: 405, headers: corsHeaders });
  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });

  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anonKey) return Response.json({ error: "server_not_configured" }, { status: 503, headers: corsHeaders });
  const supabase = createClient(url, anonKey, { global: { headers: { Authorization: authorization } } });
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });

  const { data: allowed, error: entitlementError } = await supabase.rpc("has_feature", { feature: "ai_video_generation" });
  if (entitlementError) return Response.json({ error: "entitlement_check_failed" }, { status: 503, headers: corsHeaders });
  if (!allowed) return Response.json({ error: "subscription_required" }, { status: 403, headers: corsHeaders });
  return Response.json({
    error: "provider_not_configured",
    message: "Aucun fournisseur IA vidéo n’est connecté. Aucune vidéo n’a été générée.",
  }, { status: 501, headers: corsHeaders });
});
