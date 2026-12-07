import { redirect } from "next/navigation";
import Link from "next/link";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function AdminPage() {
  const supabase = await createSupabaseServerClient();
  if (!supabase) {
    return <main className="admin-setup"><h1>Administration DropCENI</h1><p>Configurez Supabase pour activer l’espace administrateur.</p></main>;
  }
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/auth/sign-in");
  const { data: profile, error } = await supabase.from("profiles").select("role,account_status").eq("id", user.id).maybeSingle();
  if (error || profile?.role !== "admin" || profile.account_status !== "active") redirect("/dashboard");
  const [users, products, orders, stores] = await Promise.all([
    supabase.from("profiles").select("id", { count: "exact", head: true }),
    supabase.from("products").select("id", { count: "exact", head: true }),
    supabase.from("orders").select("id", { count: "exact", head: true }),
    supabase.from("stores").select("id", { count: "exact", head: true }),
  ]);
  if (users.error || products.error || orders.error || stores.error) {
    throw new Error("Impossible de charger les indicateurs administrateur.");
  }
  const metrics = [
    ["Utilisateurs", users.count ?? 0],
    ["Produits", products.count ?? 0],
    ["Commandes", orders.count ?? 0],
    ["Boutiques", stores.count ?? 0],
  ];
  return <main className="admin-setup">
    <header className="admin-header"><span className="brand"><span className="brand-mark">D</span>DropCENI <span className="badge">Administration</span></span><Link href="/dashboard">Retour à mon espace</Link></header>
    <div className="dashboard-content">
      <div className="page-head"><div><h1>Espace administrateur</h1><p>Connecté avec le rôle serveur : administrateur.</p></div></div>
      <section className="overview-grid">{metrics.map(([label, count]) => <article className="metric-card" key={label}><div className="metric-top">{label}</div><strong>{count}</strong><small>Valeurs issues de Supabase</small></article>)}</section>
      <p className="setup-notice" style={{ marginTop: 18 }}>Les droits admin sont établis dans la table protégée <code>profiles.role</code> et vérifiés par RLS. L’attribution initiale d’un rôle doit être réalisée par un opérateur autorisé via le tableau de bord Supabase, jamais depuis le navigateur.</p>
      <section className="panel-card"><div className="panel-heading"><h2>Modules de gestion</h2></div><div className="settings-list">
        {["Utilisateurs et abonnements", "Catalogue et fournisseurs", "Commandes et statuts de livraison", "Support et journaux d’activité", "Configuration des offres et quotas"].map((item) => <div className="settings-row" key={item}><span><strong>{item}</strong><small>Les permissions de données sont appliquées par les politiques RLS.</small></span><span className="badge">Accès protégé</span></div>)}
      </div></section>
    </div>
  </main>;
}
