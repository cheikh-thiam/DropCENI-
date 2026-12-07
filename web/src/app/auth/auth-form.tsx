"use client";

import Link from "next/link";
import { useActionState } from "react";
import type { AuthState } from "./actions";

type Props = {
  action: (state: AuthState, formData: FormData) => Promise<AuthState>;
  kind: "sign-in" | "sign-up" | "verify" | "reset";
  email?: string;
};

const copy = {
  "sign-in": { title: "Bon retour parmi nous", subtitle: "Connectez-vous pour retrouver votre activité.", button: "Se connecter" },
  "sign-up": { title: "Créez votre compte", subtitle: "Quelques informations pour commencer votre aventure DropCENI.", button: "Créer mon compte" },
  verify: { title: "Vérifiez votre e-mail", subtitle: "Saisissez le code à six chiffres envoyé à votre adresse.", button: "Vérifier mon adresse" },
  reset: { title: "Mot de passe oublié ?", subtitle: "Nous vous enverrons un lien de réinitialisation si un compte correspond à cette adresse.", button: "Envoyer le lien" },
};

export function AuthForm({ action, kind, email = "" }: Props) {
  const [state, formAction, pending] = useActionState(action, {});
  const text = copy[kind];
  return (
    <div className="auth-form-wrap">
      <Link href="/" className="auth-back">← Retour à DropCENI</Link>
      <h2>{text.title}</h2>
      <p className="auth-subtitle">{text.subtitle}</p>
      {state.error && <p className="form-error" role="alert">{state.error}</p>}
      {state.success && <p className="form-success" role="status">{state.success}</p>}
      <form action={formAction}>
        {kind === "sign-up" && (
          <div className="form-row">
            <Field label="Prénom" name="firstName" autoComplete="given-name" required />
            <Field label="Nom" name="lastName" autoComplete="family-name" required />
          </div>
        )}
        {kind !== "verify" && (
          <Field label="Adresse e-mail" name="email" type="email" autoComplete="email" defaultValue={email} required />
        )}
        {kind === "verify" && (
          <>
            <input type="hidden" name="email" value={email} />
            <Field label="Code de vérification" name="token" inputMode="numeric" pattern="[0-9]{6}" maxLength={6} required />
          </>
        )}
        {(kind === "sign-in" || kind === "sign-up") && (
          <>
            <Field label="Mot de passe" name="password" type="password" autoComplete={kind === "sign-in" ? "current-password" : "new-password"} minLength={10} required />
            {kind === "sign-up" && <Field label="Confirmer le mot de passe" name="confirmation" type="password" autoComplete="new-password" minLength={10} required />}
          </>
        )}
        {kind === "sign-in" && <div className="form-links"><Link href="/auth/forgot-password">Mot de passe oublié ?</Link></div>}
        <button className="button button-primary auth-submit" disabled={pending}>
          {pending ? "Veuillez patienter…" : text.button}
        </button>
      </form>
      {kind === "sign-in" && <p className="auth-switch">Pas encore de compte ? <Link href="/auth/sign-up">Créer un compte</Link></p>}
      {kind === "sign-up" && <p className="auth-switch">Déjà inscrit ? <Link href="/auth/sign-in">Se connecter</Link></p>}
      {kind === "verify" && <p className="auth-switch">Vous n’avez pas reçu le code ? Vérifiez vos courriers indésirables.</p>}
    </div>
  );
}

function Field({
  label,
  name,
  ...props
}: React.InputHTMLAttributes<HTMLInputElement> & { label: string }) {
  return (
    <div className="form-field">
      <label htmlFor={name}>{label}</label>
      <input id={name} name={name} {...props} />
    </div>
  );
}
