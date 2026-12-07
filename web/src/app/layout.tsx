import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "DropCENI — Trouvez • Ajoutez • Vendez",
  description:
    "Gérez votre activité de vente en ligne, votre boutique et vos commandes avec DropCENI.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return <html lang="fr"><body>{children}</body></html>;
}
