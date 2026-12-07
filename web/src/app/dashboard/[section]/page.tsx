import Link from "next/link";
import { notFound } from "next/navigation";

const sections: Record<string, { title: string; description: string; notice: string }> = {
  "ai-ads": { title: "DropCENI AI Ads", description: "Préparez vos créations publicitaires et retrouvez leur état.", notice: "Aucun fournisseur vidéo n’est connecté. Aucune vidéo réelle ne peut être générée tant que l’intégration serveur n’est pas configurée." },
  suppliers: { title: "Fournisseurs", description: "Parcourez les fournisseurs disponibles sur la plateforme.", notice: "Les profils fournisseurs publiés par l’administration apparaîtront ici après configuration Supabase." },
  messages: { title: "Messages", description: "Retrouvez vos conversations avec les fournisseurs et l’équipe DropCENI.", notice: "La messagerie persistante et temps réel requiert le schéma Supabase et ses politiques RLS." },
  subscription: { title: "Abonnement", description: "Consultez les fonctionnalités de votre forfait.", notice: "Les tarifs et quotas ne sont pas définis. Les fonctionnalités sont configurées côté serveur et aucune offre payante n’est simulée." },
  profile: { title: "Profil", description: "Informations de votre compte DropCENI.", notice: "Les informations du profil proviennent de Supabase Auth et de la table profiles." },
  support: { title: "Aide et support", description: "Contactez l’équipe DropCENI.", notice: "Les tickets de support sont enregistrés après le déploiement des migrations Supabase." },
};

export default async function DashboardSection({
  params,
}: {
  params: Promise<{ section: string }>;
}) {
  const { section } = await params;
  const content = sections[section];
  if (!content) notFound();
  return <>
    <div className="page-head"><div><h1>{content.title}</h1><p>{content.description}</p></div></div>
    <section className="panel-card">
      <div className="setup-inline" style={{ marginTop: 0 }}><span>{content.notice}</span></div>
      {section === "ai-ads" && <div className="settings-list">
        <div className="settings-row"><span><strong>1. Choisissez un produit</strong><small>La sélection sera ajoutée une fois le flux de génération activé.</small></span></div>
        <div className="settings-row"><span><strong>2. Relisez le script</strong><small>Les textes de campagne devront être validés avant tout envoi au fournisseur.</small></span></div>
        <div className="settings-row"><span><strong>3. Génération vidéo</strong><small>Une génération réelle n’est possible qu’avec un fournisseur et des clés côté serveur.</small></span></div>
      </div>}
      {section === "subscription" && <div className="settings-list">
        <div className="settings-row"><span><strong>Free</strong><small>Accès de base, selon les fonctionnalités publiées.</small></span><span className="badge">Sans coût configuré</span></div>
        <div className="settings-row"><span><strong>Standard</strong><small>Droits et prix à définir dans la configuration administrateur.</small></span><span className="badge">Non configuré</span></div>
        <div className="settings-row"><span><strong>Pro</strong><small>Droits, quotas et prix à définir dans la configuration administrateur.</small></span><span className="badge">Non configuré</span></div>
      </div>}
      {section === "suppliers" && <Link className="button button-outline" href="/dashboard/products">Voir les produits du catalogue →</Link>}
    </section>
  </>;
}
