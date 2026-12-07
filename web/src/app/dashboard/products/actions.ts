"use server";

import { redirect } from "next/navigation";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import type { AuthState } from "@/app/auth/actions";

export async function addProductToStore(_: AuthState, formData: FormData): Promise<AuthState> {
  const productId = String(formData.get("productId") ?? "");
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(productId)) {
    return { error: "Produit invalide." };
  }
  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "Configurez Supabase pour ajouter des produits." };
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/auth/sign-in");
  const { data: store, error: storeError } = await supabase.from("stores").select("id").eq("owner_id", user.id).maybeSingle();
  if (storeError || !store) return { error: "Créez d’abord votre boutique." };
  const { error } = await supabase.from("user_products").insert({
    user_id: user.id,
    store_id: store.id,
    product_id: productId,
    is_published: false,
  });
  if (error) {
    if (error.code === "23505") return { error: "Ce produit est déjà ajouté à votre boutique." };
    if (error.code === "42501") return { error: "Ce produit ou votre forfait ne permet pas cet ajout." };
    return { error: "Le produit n’a pas pu être ajouté. Vérifiez votre boutique et vos droits." };
  }
  return { success: "Produit ajouté en brouillon à votre boutique." };
}
