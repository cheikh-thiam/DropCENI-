import Link from "next/link";
import { ExternalLink, LayoutTemplate, Settings2, Store } from "lucide-react";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import { StoreCreateForm } from "@/components/store-create-form";
import { setStoreStatus } from "./actions";

export default async function StorePage() {
  const supabase = await createSupabaseServerClient();
  const { data: { user } = { user: null } } = supabase ? await supabase.auth.getUser() : { data: { user: null } };
  const { data: store, error } = supabase && user
    ? await supabase.from("stores").select("id,name,slug,status,created_at").eq("owner_id", user.id).maybeSingle()
    : { data: null, error: null };
  const domain = process.env.NEXT_PUBLIC_STORE_DOMAIN ?? "dropceni.com";
  const storeUrl = store ? `https://${store.slug}.${domain}` : "";
  return <>
    <div className="page-head"><div><h1>Ma boutique</h1><p>Gérez votre boutique sans quitter votre espace de travail.</p></div></div>
    {error && <p className="form-error">Impossible de charger votre boutique. Vérifiez les migrations et les politiques Supabase.</p>}
    <section className="panel-card">
      {store ? <>
        <div className="store-summary">
          <div className="store-main-info"><span className="store-logo"><Store size={22} /></span><div><h2>{store.name}</h2><p>{storeUrl}</p></div></div>
          <span className={`badge${store.status === "active" ? " badge-green" : ""}`}>{store.status === "active" ? "Active" : "Inactive"}</span>
          <div className="store-actions">
            <a className="button button-outline" href={storeUrl} target="_blank" rel="noreferrer">Visiter ma boutique <ExternalLink size={14} /></a>
            <Link className="button button-primary" href="/dashboard/settings"><Settings2 size={15} />Modifier ma boutique</Link>
          </div>
        </div>
        <form action={setStoreStatus} className="store-status-form">
          <input type="hidden" name="storeId" value={store.id} />
          <input type="hidden" name="status" value={store.status === "active" ? "inactive" : "active"} />
          <button className="text-link" type="submit">{store.status === "active" ? "Désactiver la boutique" : "Activer la boutique"}</button>
        </form>
      </> : <>
        <div className="store-summary">
          <div className="store-main-info"><span className="store-logo"><Store size={22} /></span><div><h2>Aucune boutique pour le moment</h2><p>Créez un espace indépendant pour présenter vos produits.</p></div></div>
        </div>
        {supabase ? <StoreCreateForm /> : <p className="setup-notice" style={{ marginTop: 22, marginBottom: 0 }}>Configurez Supabase pour créer et gérer votre boutique.</p>}
      </>}
    </section>
    <div className="dashboard-columns">
      <section className="panel-card"><div className="panel-heading"><h2>Gestion de la boutique</h2></div><div className="settings-list">
        <Setting icon={<Store size={16} />} title="Produits" description="Choisissez les produits affichés dans votre boutique." href="/dashboard/products" />
        <Setting icon={<LayoutTemplate size={16} />} title="Pages et design" description="La personnalisation du thème se configure après connexion du backend." href="/dashboard/settings" />
        <Setting icon={<Settings2 size={16} />} title="Domaine" description="Le sous-domaine nécessite la configuration DNS et HTTPS décrite dans la documentation." href="/dashboard/settings" />
      </div></section>
      <section className="panel-card"><div className="panel-heading"><h2>Votre domaine</h2></div><p style={{ color: "var(--muted)", fontSize: 11, lineHeight: 1.7 }}>Chaque boutique utilise un sous-domaine indépendant. Les liens ne seront actifs qu’après la configuration du domaine, du DNS wildcard et du certificat HTTPS.</p><Link className="text-link" href="/dashboard/settings">Consulter les paramètres →</Link></section>
    </div>
  </>;
}

function Setting({ icon, title, description, href }: { icon: React.ReactNode; title: string; description: string; href: string }) {
  return <Link className="settings-row" href={href}><span style={{ display: "flex", gap: 12, alignItems: "center" }}><span className="metric-icon">{icon}</span><span><strong>{title}</strong><small>{description}</small></span></span><span style={{ color: "#97a2b8" }}>→</span></Link>;
}
