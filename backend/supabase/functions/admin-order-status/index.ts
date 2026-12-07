import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": Deno.env.get("APP_ORIGIN") ?? "https://dropceni.com",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const statuses = ["pending", "confirmed", "processing", "shipped", "delivered", "undelivered", "cancelled"];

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

  let payload: { orderId?: string; status?: string; note?: string; estimatedArrival?: string | null };
  try {
    payload = await request.json();
  } catch {
    return Response.json({ error: "invalid_json" }, { status: 400, headers: corsHeaders });
  }
  if (!payload.orderId || !payload.status || !statuses.includes(payload.status)) {
    return Response.json({ error: "invalid_order_status" }, { status: 400, headers: corsHeaders });
  }
  const { error } = await supabase.rpc("admin_update_order_status", {
    target_order_id: payload.orderId,
    next_status: payload.status,
    admin_note: payload.note ?? "",
    estimated_arrival: payload.estimatedArrival ?? null,
  });
  if (error) {
    const forbidden = error.code === "42501";
    return Response.json({ error: forbidden ? "forbidden" : "status_update_failed" }, { status: forbidden ? 403 : 400, headers: corsHeaders });
  }
  return Response.json({ success: true }, { headers: corsHeaders });
});
