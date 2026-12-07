import Link from "next/link";
import type { ReactNode } from "react";

export function AuthLayout({ children }: { children: ReactNode }) {
  return (
    <main className="auth-shell">
      <aside className="auth-side">
        <Link className="brand" href="/"><span className="brand-mark">D</span><span>DropCENI</span></Link>
        <div>
          <h1>Votre prochaine étape commence ici.</h1>
          <p>Produits, boutique et commandes : retrouvez l’essentiel de votre activité dans un espace clair.</p>
        </div>
        <div className="auth-side-foot">Trouvez • Ajoutez • Vendez</div>
      </aside>
      <section className="auth-content">{children}</section>
    </main>
  );
}
