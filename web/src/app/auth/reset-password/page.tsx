"use client";

import { useActionState } from "react";
import Link from "next/link";
import { updatePassword } from "./actions";
import { AuthLayout } from "../auth-layout";

export default function ResetPasswordPage() {
  const [state, action, pending] = useActionState(updatePassword, {});
  return <AuthLayout><div className="auth-form-wrap">
    <Link href="/" className="auth-back">← Retour à DropCENI</Link>
    <h2>Choisissez un nouveau mot de passe</h2>
    <p className="auth-subtitle">Utilisez au moins 10 caractères.</p>
    {state.error && <p className="form-error" role="alert">{state.error}</p>}
    <form action={action}>
      <div className="form-field"><label htmlFor="password">Nouveau mot de passe</label><input id="password" name="password" type="password" minLength={10} autoComplete="new-password" required /></div>
      <div className="form-field"><label htmlFor="confirmation">Confirmer le mot de passe</label><input id="confirmation" name="confirmation" type="password" minLength={10} autoComplete="new-password" required /></div>
      <button className="button button-primary auth-submit" disabled={pending}>{pending ? "Mise à jour…" : "Modifier le mot de passe"}</button>
    </form>
  </div></AuthLayout>;
}
