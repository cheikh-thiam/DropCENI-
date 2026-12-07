import { ProfitCalculator } from "@/components/profit-calculator";

export default function CalculatorPage() {
  return <>
    <div className="page-head"><div><h1>Calculateur de rentabilité</h1><p>Estimez vos coûts et votre marge en FCFA, sans garantie de résultat.</p></div></div>
    <ProfitCalculator />
  </>;
}
