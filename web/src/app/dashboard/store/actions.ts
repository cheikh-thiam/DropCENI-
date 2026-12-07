"use server";

import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import type { AuthState } from "@/app/auth/actions";

export async function createStore(_: AuthState, formData: FormData): Promise<AuthState> {
  const name = String(formData.get("name") ?? "").trim();
  const slug = String(formData.get("slug") ?? "").trim().toLowerCase();
  if (name.length < 2 || name.length > 80) return { error: "Le nom doit contenir entre 2 et 80 caractères." };
  if (!/^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$/.test(slug) || slug.length < 3 || slug.length > 48 || ["www", "admin", "api", "mail", "dropceni"].includes(slug)) {
    return { error: "Choisissez une adresse de 3 à 48 caractères (lettres, chiffres et tirets), non réservée." };
  }
  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "Configurez Supabase avant de créer votre boutique." };
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/auth/sign-in");
  const { error } = await supabase.from("stores").insert({ owner_id: user.id, name, slug });
  if (error) {
    if (error.code === "23505") return { error: "Cette adresse est déjà utilisée ou votre compte possède déjà une boutique." };
    if (error.code === "42501") return { error: "Votre compte ne dispose pas actuellement du droit de créer une boutique." };
    return { error: "La boutique n’a pas pu être créée. Vérifiez les migrations Supabase." };
  }
  redirect("/dashboard/store");
}

export async function setStoreStatus(formData: FormData) {
  const storeId = String(formData.get("storeId") ?? "");
  const status = String(formData.get("status") ?? "");
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(storeId)
    || !["active", "inactive"].includes(status)) {
    throw new Error("Paramètres de boutique invalides.");
  }
  const supabase = await createSupabaseServerClient();
  if (!supabase) throw new Error("Supabase n’est pas configuré.");
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/auth/sign-in");
  const { data, error } = await supabase.from("stores")
    .update({ status })
    .eq("id", storeId)
    .eq("owner_id", user.id)
    .select("id")
    .maybeSingle();
  if (error || !data) throw new Error("Le statut de la boutique n’a pas pu être modifié.");
  revalidatePath("/dashboard/store");
  redirect("/dashboard/store");
}
