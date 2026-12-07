import Link from "next/link";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import { AddProductForm } from "@/components/add-product-form";

export default async function ProductsPage() {
  const supabase = await createSupabaseServerClient();
  const { data, error } = supabase
    ? await supabase.from("products").select("id,name,description,price,winning_product").eq("is_active", true).order("created_at", { ascending: false }).limit(40)
    : { data: null, error: null };
  return <>
    <div className="page-head"><div><h1>Produits</h1><p>Découvrez le catalogue disponible et les produits fournisseurs.</p></div></div>
    {!supabase && <p className="setup-notice">Connectez Supabase pour charger les produits administrés depuis le catalogue DropCENI.</p>}
    {error && <p className="form-error">Le catalogue n’a pas pu être chargé. Vérifiez les migrations et votre configuration Supabase.</p>}
    {data?.length ? <section className="panel-card"><div className="table-wrap"><table className="data-table"><thead><tr><th>PRODUIT</th><th>CATÉGORIE</th><th>PRIX FOURNISSEUR</th><th>ACCÈS</th><th></th></tr></thead><tbody>
      {data.map((product) => <tr key={product.id}><td><strong>{product.name}</strong><br /><span style={{ color: "#8995ac" }}>{product.description?.slice(0, 70)}</span></td><td>Catalogue</td><td>{new Intl.NumberFormat("fr-SN").format(Number(product.price))} FCFA</td><td><span className="badge">{product.winning_product ? "Produit gagnant" : "Catalogue"}</span></td><td><AddProductForm productId={product.id} /></td></tr>)}
    </tbody></table></div></section> : !error && <section className="panel-card"><div className="empty-chart">{supabase ? "Aucun produit publié pour le moment." : "Le catalogue apparaîtra après configuration de Supabase."}</div></section>}
    <p style={{ color: "var(--muted)", fontSize: 10, marginTop: 12 }}>L’accès aux produits gagnants est contrôlé par les droits du forfait côté base de données. <Link href="/dashboard/subscription" style={{ color: "var(--blue)" }}>Voir mon abonnement</Link></p>
  </>;
}
