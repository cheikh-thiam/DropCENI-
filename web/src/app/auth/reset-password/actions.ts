"use server";

import { redirect } from "next/navigation";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import type { AuthState } from "../actions";

export async function updatePassword(_: AuthState, formData: FormData): Promise<AuthState> {
  const password = String(formData.get("password") ?? "");
  const confirmation = String(formData.get("confirmation") ?? "");
  if (password.length < 10) return { error: "Le mot de passe doit contenir au moins 10 caractères." };
  if (password !== confirmation) return { error: "Les mots de passe ne correspondent pas." };
  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "Supabase n’est pas configuré." };
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { error: "Le lien est invalide ou expiré. Demandez un nouveau lien de réinitialisation." };
  const { error } = await supabase.auth.updateUser({ password });
  if (error) return { error: "Le mot de passe n’a pas pu être modifié." };
  redirect("/dashboard");
}
