"use server";

import { redirect } from "next/navigation";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export type AuthState = { error?: string; success?: string };

function readField(formData: FormData, key: string) {
  return String(formData.get(key) ?? "").trim();
}

export async function signIn(_: AuthState, formData: FormData): Promise<AuthState> {
  const email = readField(formData, "email");
  const password = readField(formData, "password");
  if (!email || !password) return { error: "Renseignez votre adresse e-mail et votre mot de passe." };

  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "L’authentification n’est pas configurée. Ajoutez les variables Supabase au fichier d’environnement." };
  const { error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) return { error: "Connexion impossible. Vérifiez vos identifiants ou confirmez votre adresse e-mail." };
  redirect("/dashboard");
}

export async function signUp(_: AuthState, formData: FormData): Promise<AuthState> {
  const firstName = readField(formData, "firstName");
  const lastName = readField(formData, "lastName");
  const email = readField(formData, "email");
  const password = String(formData.get("password") ?? "");
  const confirmation = String(formData.get("confirmation") ?? "");

  if (!firstName || !lastName || !email || !password) return { error: "Tous les champs sont obligatoires." };
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return { error: "Saisissez une adresse e-mail valide." };
  if (password.length < 10) return { error: "Le mot de passe doit contenir au moins 10 caractères." };
  if (password !== confirmation) return { error: "Les mots de passe ne correspondent pas." };

  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "L’inscription n’est pas configurée. Ajoutez les variables Supabase au fichier d’environnement." };
  const { error } = await supabase.auth.signUp({
    email,
    password,
    options: { data: { first_name: firstName, last_name: lastName } },
  });
  if (error) return { error: "Impossible de créer le compte. Cette adresse est peut-être déjà utilisée." };
  redirect(`/auth/verify?email=${encodeURIComponent(email)}`);
}

export async function verifyEmail(_: AuthState, formData: FormData): Promise<AuthState> {
  const email = readField(formData, "email");
  const token = readField(formData, "token");
  if (!email || !/^\d{6}$/.test(token)) return { error: "Saisissez le code à six chiffres envoyé par e-mail." };
  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "Supabase n’est pas configuré." };
  const { error } = await supabase.auth.verifyOtp({ email, token, type: "email" });
  if (error) return { error: "Code invalide ou expiré. Vérifiez le code reçu et réessayez." };
  redirect("/questionnaire");
}

export async function requestPasswordReset(_: AuthState, formData: FormData): Promise<AuthState> {
  const email = readField(formData, "email");
  if (!email) return { error: "Renseignez votre adresse e-mail." };
  const supabase = await createSupabaseServerClient();
  if (!supabase) return { error: "Supabase n’est pas configuré." };
  const { error } = await supabase.auth.resetPasswordForEmail(email, {
    redirectTo: `${process.env.NEXT_PUBLIC_APP_URL ?? "http://localhost:3000"}/auth/reset-password`,
  });
  if (error) return { error: "Le lien de réinitialisation n’a pas pu être envoyé." };
  return { success: "Si cette adresse possède un compte, un lien de réinitialisation lui a été envoyé." };
}

export async function signOut() {
  const supabase = await createSupabaseServerClient();
  if (supabase) await supabase.auth.signOut();
  redirect("/");
}
