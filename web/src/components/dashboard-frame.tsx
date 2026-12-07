"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  Activity, Bell, Calculator, ChevronDown, CircleHelp, LayoutDashboard,
  LogOut, MessageSquare, Package, Search, Settings, ShoppingBag,
  Store, Truck, UserRound, Video,
} from "lucide-react";
import { signOut } from "@/app/auth/actions";
import type { ReactNode } from "react";

const mainLinks = [
  { href: "/dashboard", label: "Tableau de bord", icon: LayoutDashboard },
  { href: "/dashboard/store", label: "Ma boutique", icon: Store },
  { href: "/dashboard/products", label: "Mes produits", icon: Package },
  { href: "/dashboard/orders", label: "Commandes", icon: ShoppingBag },
  { href: "/dashboard/ai-ads", label: "DropCENI AI Ads", icon: Video },
  { href: "/dashboard/suppliers", label: "Fournisseurs", icon: Truck },
  { href: "/dashboard/messages", label: "Messages", icon: MessageSquare },
  { href: "/dashboard/calculator", label: "Calculateur", icon: Calculator },
];

export function DashboardFrame({
  children,
  name,
}: {
  children: ReactNode;
  name: string;
}) {
  const pathname = usePathname();
  const initial = name.trim().charAt(0).toUpperCase() || "D";
  return (
    <div className="dashboard-shell">
      <div className="dashboard-layout">
        <aside className="sidebar">
          <Link className="brand" href="/"><span className="brand-mark">D</span><span>Drop<span className="brand-accent">CENI</span></span></Link>
          <div className="sidebar-label">ESPACE DE TRAVAIL</div>
          <nav aria-label="Navigation du tableau de bord">
            {mainLinks.map(({ href, label, icon: Icon }) => (
              <Link className={`side-link${pathname === href ? " active" : ""}`} href={href} key={href}>
                <Icon size={16} />{label}
              </Link>
            ))}
          </nav>
          <div className="sidebar-label">VOTRE COMPTE</div>
          <Link className={`side-link${pathname === "/dashboard/subscription" ? " active" : ""}`} href="/dashboard/subscription"><Activity size={16} />Abonnement</Link>
          <Link className={`side-link${pathname === "/dashboard/settings" ? " active" : ""}`} href="/dashboard/settings"><Settings size={16} />Paramètres</Link>
          <Link className="side-link" href="/dashboard/support"><CircleHelp size={16} />Aide et support</Link>
          <div className="sidebar-bottom">
            <Link className="side-link" href="/dashboard/profile"><UserRound size={16} />Profil</Link>
            <form action={signOut}><button className="side-link dashboard-signout"><LogOut size={16} />Déconnexion</button></form>
          </div>
        </aside>
        <section className="dashboard-main">
          <header className="topbar">
            <label className="search-box"><Search size={15} /><input type="search" placeholder="Rechercher…" aria-label="Rechercher" /></label>
            <button className="icon-button" aria-label="Notifications"><Bell size={16} /></button>
            <div className="user-chip"><span className="user-avatar">{initial}</span><span>{name}</span><ChevronDown size={13} /></div>
          </header>
          <main className="dashboard-content">{children}</main>
        </section>
      </div>
    </div>
  );
}
