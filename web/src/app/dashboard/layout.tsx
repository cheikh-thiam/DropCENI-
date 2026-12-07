import { redirect } from "next/navigation";
import { DashboardFrame } from "@/components/dashboard-frame";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const supabase = await createSupabaseServerClient();
  if (supabase) {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) redirect("/auth/sign-in");
    const { data: profile } = await supabase
      .from("profiles")
      .select("first_name,last_name,account_status")
      .eq("id", user.id)
      .maybeSingle();
    if (profile?.account_status === "suspended") redirect("/account-suspended");
    return (
      <DashboardFrame
        name={profile?.first_name ?? user.user_metadata?.first_name ?? "Bienvenue"}
      >
        {children}
      </DashboardFrame>
    );
  }

  return (
    <DashboardFrame name="Bienvenue">
      <div className="setup-inline">
        <span>Connectez Supabase pour activer les espaces utilisateurs, données en direct et contrôles d’accès.</span>
        <a href="/auth/sign-in">Configurer l’authentification →</a>
      </div>
      {children}
    </DashboardFrame>
  );
}
