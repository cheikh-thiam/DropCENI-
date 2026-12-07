import { createSupabaseServerClient } from "@/lib/supabase/server";

const labels: Record<string, string> = {
  pending: "En attente", confirmed: "Confirmée", processing: "En cours",
  shipped: "Expédiée", delivered: "Livrée", undelivered: "Non livrée", cancelled: "Annulée",
};

export default async function OrdersPage() {
  const supabase = await createSupabaseServerClient();
  const { data, error } = supabase
    ? await supabase.from("orders").select("id,status,total_amount,created_at,customers(full_name,phone)").order("created_at", { ascending: false }).limit(100)
    : { data: null, error: null };
  return <>
    <div className="page-head"><div><h1>Commandes</h1><p>Consultez les commandes de votre boutique et leur progression.</p></div></div>
    {!supabase && <p className="setup-notice">Connectez-vous avec Supabase pour consulter les commandes de vos boutiques.</p>}
    {error && <p className="form-error">Les commandes n’ont pas pu être chargées. Vérifiez les migrations et les politiques d’accès.</p>}
    {data?.length ? <section className="panel-card"><div className="table-wrap"><table className="data-table"><thead><tr><th>RÉFÉRENCE</th><th>CLIENT</th><th>DATE</th><th>STATUT OFFICIEL</th><th>MONTANT</th></tr></thead><tbody>
      {data.map((order) => {
        const customer = Array.isArray(order.customers) ? order.customers[0] : order.customers;
        return <tr key={order.id}><td>#{order.id.slice(0, 8).toUpperCase()}</td><td>{customer?.full_name ?? "Client"}<br /><span style={{ color: "#8995ac" }}>{customer?.phone ?? ""}</span></td><td>{new Date(order.created_at).toLocaleDateString("fr-SN")}</td><td><span className={`badge${order.status === "delivered" ? " badge-green" : ""}`}>{labels[order.status] ?? order.status}</span></td><td>{new Intl.NumberFormat("fr-SN").format(Number(order.total_amount))} FCFA</td></tr>;
      })}
    </tbody></table></div><p style={{ fontSize: 10, color: "var(--muted)", marginBottom: 0 }}>Seule l’administration DropCENI peut modifier le statut officiel de livraison.</p></section> : !error && <section className="panel-card"><div className="empty-chart">{supabase ? "Aucune commande à afficher." : "Les commandes apparaîtront ici après connexion."}</div></section>}
  </>;
}
