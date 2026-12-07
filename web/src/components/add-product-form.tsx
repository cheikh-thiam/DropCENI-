"use client";

import { useActionState } from "react";
import { addProductToStore } from "@/app/dashboard/products/actions";

export function AddProductForm({ productId }: { productId: string }) {
  const [state, action, pending] = useActionState(addProductToStore, {});
  return <form action={action}>
    <input type="hidden" name="productId" value={productId} />
    <button className="button button-outline" disabled={pending}>{pending ? "Ajout…" : "Ajouter"}</button>
    {state.error && <span className="inline-form-error" role="alert">{state.error}</span>}
    {state.success && <span className="inline-form-success" role="status">{state.success}</span>}
  </form>;
}
