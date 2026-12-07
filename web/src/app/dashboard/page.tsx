import Link from "next/link";
import { Activity, ArrowUpRight, Eye, Package, Plus, ShoppingBag, Store } from "lucide-react";
import { createSupabaseServerClient } from "@/lib/supabase/server";

const money = (amount: number) =>
  new Intl.NumberFormat("fr-SN", { style: "currency", currency: "XOF", maximumFractionDigits: 0 }).format(amount);

export default async function DashboardPage() {
  const supabase = await createSupabaseServerClient();
  let orderCount: number | null = null;
  let productCount: number | null = null;
  let revenue: number | null = null;
  let recentOrders: Array<{ id: string; status: string; total_amount: number; created_at: string }> = [];
  let dataError = "";
  if (supabase) {
    const [{ data: { user } }, metrics, orders] = await Promise.all([
      supabase.auth.getUser(),
      supabase.rpc("user_dashboard_metrics"),
      supabase.from("orders").select("id,status,total_amount,created_at", { count: "exact" }).order("created_at", { ascending: false }).limit(5),
    ]);
    const summary = metrics.data?.[0];
    orderCount = summary ? Number(summary.order_count) : null;
    productCount = summary ? Number(summary.product_count) : null;
    revenue = summary ? Number(summary.delivered_value_xof) : null;
    recentOrders = orders.data ?? [];
    if (metrics.error || orders.error) dataError = "Certaines données ne sont pas encore disponibles. Vérifiez les migrations Supabase et vos accès.";
    if (!user) dataError = "Votre session a expiré. Reconnectez-vous pour charger votre activité.";
  }
  return (
    <>
      <div className="page-head">
        <div><h1>Tableau de bord</h1><p>Voici un aperçu de votre activité DropCENI.</p></div>
        <Link className="button button-primary" href="/dashboard/products"><Plus size={16} />Ajouter un produit</Link>
      </div>
      {dataError && <p className="setup-notice" role="status">{dataError}</p>}
      <section className="overview-grid" aria-label="Indicateurs de votre activité">
        <Metric label="Valeur livrée" value={revenue === null ? "—" : money(revenue)} icon={<Activity size={16} />} hint="Commandes livrées; encaissements non connectés" />
        <Metric label="Commandes" value={orderCount === null ? "—" : String(orderCount)} icon={<ShoppingBag size={16} />} hint="Commandes visibles dans votre boutique" />
        <Metric label="Visites" value="—" icon={<Eye size={16} />} hint="Statistiques de visites à configurer" />
        <Metric label="Produits ajoutés" value={productCount === null ? "—" : String(productCount)} icon={<Package size={16} />} hint="Produits présents dans vos boutiques" />
      </section>
      {!supabase && <div className="setup-inline"><span>Les chiffres apparaîtront après configuration de Supabase et connexion à votre compte.</span><Link href="/auth/sign-in">Se connecter →</Link></div>}
      <div className="dashboard-columns">
        <section className="panel-card">
          <div className="panel-heading"><h2>Activité récente</h2><Link href="/dashboard/orders">Toutes les commandes →</Link></div>
          {recentOrders.length ? (
            <div className="table-wrap">
              <table className="data-table"><thead><tr><th>COMMANDE</th><th>DATE</th><th>STATUT</th><th>MONTANT</th></tr></thead>
                <tbody>{recentOrders.map((order) => <tr key={order.id}>
                  <td>#{order.id.slice(0, 8).toUpperCase()}</td>
                  <td>{new Date(order.created_at).toLocaleDateString("fr-SN")}</td>
                  <td><span className="badge">{order.status}</span></td>
                  <td>{money(Number(order.total_amount))}</td>
                </tr>)}</tbody>
              </table>
            </div>
          ) : <div className="empty-chart"><span>{supabase ? "Vos commandes apparaîtront ici." : "Connectez-vous pour consulter vos commandes."}</span></div>}
        </section>
        <section className="panel-card">
          <div className="panel-heading"><h2>Accès rapides</h2></div>
          <div className="quick-grid">
            <Quick href="/dashboard/store" icon={<Store size={16} />} label="Configurer ma boutique" />
            <Quick href="/dashboard/products" icon={<Package size={16} />} label="Découvrir les produits" />
            <Quick href="/dashboard/orders" icon={<ShoppingBag size={16} />} label="Suivre les commandes" />
            <Quick href="/dashboard/calculator" icon={<ArrowUpRight size={16} />} label="Calculer une marge" />
          </div>
          <div className="setup-inline" style={{ marginBottom: 0 }}><span>Les statuts officiels de livraison sont gérés par l’administration.</span></div>
        </section>
      </div>
    </>
  );
}

function Metric({ label, value, icon, hint }: { label: string; value: string; icon: React.ReactNode; hint: string }) {
  return <article className="metric-card"><div className="metric-top"><span>{label}</span><span className="metric-icon">{icon}</span></div><strong>{value}</strong><small>{hint}</small></article>;
}

function Quick({ href, icon, label }: { href: string; icon: React.ReactNode; label: string }) {
  return <Link className="quick-action" href={href}><span>{icon}</span>{label}</Link>;
}
