"use client";

import { useActionState } from "react";
import { createStore } from "@/app/dashboard/store/actions";

export function StoreCreateForm() {
  const [state, action, pending] = useActionState(createStore, {});
  return <form action={action} className="store-create-form">
    {state.error && <p className="form-error" role="alert">{state.error}</p>}
    <div className="form-row">
      <div className="form-field"><label htmlFor="store-name">Nom de la boutique</label><input id="store-name" name="name" minLength={2} maxLength={80} required /></div>
      <div className="form-field"><label htmlFor="store-slug">Sous-domaine souhaité</label><div className="slug-field"><input id="store-slug" name="slug" minLength={3} maxLength={48} pattern="[a-z0-9]([a-z0-9-]*[a-z0-9])?" required /><span>.dropceni.com</span></div></div>
    </div>
    <button className="button button-primary" disabled={pending}>{pending ? "Création…" : "Créer ma boutique"}</button>
  </form>;
}
