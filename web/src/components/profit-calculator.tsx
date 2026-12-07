"use client";

import { useMemo, useState } from "react";

const money = (value: number) => new Intl.NumberFormat("fr-SN", { style: "currency", currency: "XOF", maximumFractionDigits: 0 }).format(value);

export function ProfitCalculator() {
  const [values, setValues] = useState({ purchase: "0", sale: "0", advertising: "0", delivery: "0", other: "0" });
  const totalCost = useMemo(() => Object.entries(values)
    .filter(([key]) => key !== "sale")
    .reduce((sum, [, value]) => sum + (Number(value) || 0), 0), [values]);
  const sale = Number(values.sale) || 0;
  const profit = sale - totalCost;
  const margin = sale > 0 ? (profit / sale) * 100 : 0;
  const update = (key: keyof typeof values, value: string) => setValues((current) => ({ ...current, [key]: value }));
  return <section className="panel-card">
    <div className="calc-grid">
      <NumberField label="Prix d’achat" value={values.purchase} onChange={(v) => update("purchase", v)} />
      <NumberField label="Prix de vente" value={values.sale} onChange={(v) => update("sale", v)} />
      <NumberField label="Frais publicitaires" value={values.advertising} onChange={(v) => update("advertising", v)} />
      <NumberField label="Frais de livraison" value={values.delivery} onChange={(v) => update("delivery", v)} />
      <NumberField label="Autres dépenses" value={values.other} onChange={(v) => update("other", v)} />
    </div>
    <div className="calc-grid" style={{ marginTop: 18 }}>
      <div className="calc-result"><span>Bénéfice estimé</span><strong>{money(profit)}</strong></div>
      <div className="calc-result"><span>Marge estimée</span><strong>{sale > 0 ? `${margin.toFixed(1)} %` : "—"}</strong></div>
    </div>
    <p style={{ color: "var(--muted)", fontSize: 10, lineHeight: 1.6 }}>Estimation indicative à partir des montants saisis. Les taxes, remboursements et coûts non renseignés ne sont pas inclus.</p>
  </section>;
}

function NumberField({ label, value, onChange }: { label: string; value: string; onChange: (value: string) => void }) {
  return <div className="form-field"><label>{label} (FCFA)</label><input type="number" min="0" step="1" value={value} onChange={(event) => onChange(event.target.value)} /></div>;
}
