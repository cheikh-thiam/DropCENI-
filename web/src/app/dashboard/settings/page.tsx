import { Settings2, ShieldCheck, Globe2, Palette } from "lucide-react";

const settings = [
  { icon: <Palette size={16} />, title: "Identité de la boutique", text: "Le nom, les couleurs, le logo et les pages seront modifiables depuis l’éditeur de boutique." },
  { icon: <Globe2 size={16} />, title: "Domaine personnalisé", text: "Sous-domaines disponibles après configuration du DNS wildcard et du HTTPS." },
  { icon: <ShieldCheck size={16} />, title: "Sécurité du compte", text: "La gestion de l’authentification et des sessions est assurée par Supabase Auth." },
  { icon: <Settings2 size={16} />, title: "Intégrations", text: "Wave, Orange Money et les fournisseurs IA nécessitent leurs identifiants officiels." },
];

export default function SettingsPage() {
  return <>
    <div className="page-head"><div><h1>Paramètres</h1><p>Configuration de votre boutique et de votre compte.</p></div></div>
    <section className="panel-card"><div className="settings-list">{settings.map((item) => <div className="settings-row" key={item.title}><span style={{ display: "flex", gap: 12, alignItems: "center" }}><span className="metric-icon">{item.icon}</span><span><strong>{item.title}</strong><small>{item.text}</small></span></span></div>)}</div></section>
  </>;
}
