import Link from "next/link";
import {
  ArrowUpRight,
  BarChart3,
  Check,
  CircleHelp,
  Menu,
  Package,
  ShieldCheck,
  Store,
  Truck,
  Video,
} from "lucide-react";

const benefits = [
  {
    icon: Package,
    title: "Un catalogue prêt à vendre",
    description:
      "Parcourez les produits fournisseurs et ajoutez-les à votre boutique.",
  },
  {
    icon: Store,
    title: "Votre boutique, votre marque",
    description:
      "Créez un espace de vente à votre nom, distinct de DropCENI.com.",
  },
  {
    icon: Truck,
    title: "Des commandes suivies",
    description:
      "Suivez les étapes de livraison et gardez vos clients informés.",
  },
  {
    icon: Video,
    title: "Des outils pour progresser",
    description:
      "Préparez vos campagnes et mesurez votre activité depuis un seul endroit.",
  },
];

export default function Home() {
  return (
    <main>
      <header className="marketing-header">
        <Link className="brand" href="/" aria-label="DropCENI accueil">
          <span className="brand-mark">D</span>
          <span>Drop<span className="brand-accent">CENI</span></span>
        </Link>
        <nav className="marketing-nav" aria-label="Navigation principale">
          <a href="#fonctionnement">Fonctionnement</a>
          <a href="#outils">Les outils</a>
          <a href="#securite">Sécurité</a>
        </nav>
        <div className="header-actions">
          <Link className="button button-quiet" href="/auth/sign-in">Connexion</Link>
          <Link className="button button-primary" href="/auth/sign-up">
            Commencer <ArrowUpRight size={16} />
          </Link>
        </div>
        <Link className="mobile-menu" href="/auth/sign-in" aria-label="Se connecter">
          <Menu size={21} />
        </Link>
      </header>

      <section className="hero page-width">
        <div className="hero-copy">
          <div className="eyebrow"><span className="eyebrow-dot" /> LE COMMERCE EN LIGNE, À VOTRE RYTHME</div>
          <h1>Trouvez. Ajoutez.<br /><span>Vendez.</span></h1>
          <p>
            Lancez votre activité de vente en ligne avec un catalogue de
            fournisseurs, votre propre boutique et les outils pour la gérer.
          </p>
          <div className="hero-actions">
            <Link className="button button-primary button-large" href="/auth/sign-up">
              Créer mon compte <ArrowUpRight size={18} />
            </Link>
            <Link className="text-link" href="/auth/sign-in">J’ai déjà un compte <span>→</span></Link>
          </div>
          <div className="hero-note"><ShieldCheck size={16} /> Vos données sont protégées par des contrôles d’accès.</div>
        </div>

        <div className="hero-art" aria-label="Aperçu du tableau de bord DropCENI">
          <div className="art-glow" />
          <div className="art-card art-main">
            <div className="art-card-head">
              <div><span className="mini-label">VOTRE ACTIVITÉ</span><strong>Bonjour, Awa <span>✦</span></strong></div>
              <span className="avatar">A</span>
            </div>
            <div className="art-stats">
              <div><span>Commandes</span><strong>—</strong><small>Vos prochaines ventes</small></div>
              <div><span>Produits ajoutés</span><strong>—</strong><small>Votre catalogue</small></div>
            </div>
            <div className="art-chart">
              <div className="chart-caption"><span>Activité récente</span><span className="chart-period">7 derniers jours⌄</span></div>
              <div className="chart-bars" aria-hidden="true">
                {[24, 38, 29, 55, 42, 70, 50, 82, 61, 93, 70, 100].map((height, index) => (
                  <i key={index} style={{ height: `${height}%` }} />
                ))}
              </div>
              <div className="chart-days"><span>Lun</span><span>Mar</span><span>Mer</span><span>Jeu</span><span>Ven</span><span>Sam</span><span>Dim</span></div>
            </div>
            <div className="art-footer"><span className="online-dot" /> Votre espace de travail, tout simplement</div>
          </div>
          <div className="art-card art-float"><span className="float-icon"><Store size={17} /></span><span><b>Votre boutique</b><small>À votre image</small></span><Check className="float-check" size={17} /></div>
          <div className="art-badge"><BarChart3 size={15} /> Pensé pour entreprendre</div>
        </div>
      </section>

      <section className="trust-strip page-width">
        <span>UNE PLATEFORME POUR CENTRALISER</span>
        <div><Package size={17} /> Produits</div>
        <div><Store size={17} /> Boutique</div>
        <div><Truck size={17} /> Commandes</div>
        <div><BarChart3 size={17} /> Activité</div>
      </section>

      <section className="features-section page-width" id="fonctionnement">
        <div className="section-heading">
          <div className="eyebrow">VOTRE ACTIVITÉ, AU MÊME ENDROIT</div>
          <h2>Les bons outils pour<br />passer à l’action.</h2>
          <p>Construisez votre activité à votre rythme, sans perdre de vue l’essentiel.</p>
        </div>
        <div className="feature-grid" id="outils">
          {benefits.map(({ icon: Icon, title, description }, index) => (
            <article className="feature-card" key={title}>
              <div className={`feature-icon feature-icon-${index}`}><Icon size={20} /></div>
              <h3>{title}</h3>
              <p>{description}</p>
              <span className="feature-arrow">↗</span>
            </article>
          ))}
        </div>
      </section>

      <section className="cta-panel page-width" id="securite">
        <div className="cta-icon"><CircleHelp size={20} /></div>
        <div><h2>Commencez simplement.</h2><p>Le forfait Free permet de découvrir les fonctionnalités de base. Les droits et offres sont gérés côté plateforme.</p></div>
        <Link className="button button-white" href="/auth/sign-up">Créer un compte <ArrowUpRight size={16} /></Link>
      </section>
      <footer className="site-footer page-width">
        <Link className="brand" href="/"><span className="brand-mark">D</span><span>Drop<span className="brand-accent">CENI</span></span></Link>
        <span>Trouvez • Ajoutez • Vendez</span>
        <span>© {new Date().getFullYear()} DropCENI</span>
      </footer>
    </main>
  );
}
