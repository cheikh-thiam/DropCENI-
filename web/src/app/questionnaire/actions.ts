"use server";

import { redirect } from "next/navigation";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export async function saveOnboarding(formData: FormData) {
  const source = String(formData.get("discovery_source") ?? "");
  const goal = Number(formData.get("monthly_goal"));
  const channel = String(formData.get("sales_channel") ?? "");
  if (!["TikTok", "Instagram", "Facebook", "YouTube", "Snapchat", "Un ami", "Autre"].includes(source)) {
    throw new Error("Source de découverte invalide.");
  }
  if (![100000, 300000, 1000000].includes(goal)) throw new Error("Objectif mensuel invalide.");
  if (!["online_store", "whatsapp_phone"].includes(channel)) throw new Error("Canal de vente invalide.");
  const supabase = await createSupabaseServerClient();
  if (!supabase) throw new Error("Supabase n’est pas configuré.");
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/auth/sign-in");
  const { error } = await supabase.from("user_onboarding").upsert({
    user_id: user.id,
    discovery_source: source,
    monthly_goal: goal,
    sales_channel: channel,
    completed_at: new Date().toISOString(),
  });
  if (error) throw new Error("Les réponses n’ont pas pu être enregistrées.");
  redirect("/dashboard/subscription");
}
