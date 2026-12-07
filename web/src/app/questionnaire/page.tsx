import { redirect } from "next/navigation";
import { saveOnboarding } from "./actions";
import { AuthLayout } from "../auth/auth-layout";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function QuestionnairePage() {
  const supabase = await createSupabaseServerClient();
  if (!supabase) return <AuthLayout><p className="setup-notice">Configurez Supabase avant de compléter le questionnaire.</p></AuthLayout>;
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/auth/sign-in");
  return <AuthLayout><div className="auth-form-wrap">
    <h2>Faisons connaissance</h2><p className="auth-subtitle">Ces réponses nous aident à adapter votre expérience. Les objectifs sont déclaratifs et ne représentent pas une promesse de revenus.</p>
    <form action={saveOnboarding}>
      <div className="form-field"><label htmlFor="source">Comment avez-vous découvert DropCENI ?</label><select className="form-select" id="source" name="discovery_source" required><option value="">Choisir une réponse</option>{["TikTok", "Instagram", "Facebook", "YouTube", "Snapchat", "Un ami", "Autre"].map((item) => <option key={item}>{item}</option>)}</select></div>
      <div className="form-field"><label htmlFor="goal">Quel est votre objectif mensuel ?</label><select className="form-select" id="goal" name="monthly_goal" required><option value="">Choisir un objectif</option><option value="100000">100 000 FCFA</option><option value="300000">300 000 FCFA</option><option value="1000000">1 000 000 FCFA</option></select></div>
      <div className="form-field"><label htmlFor="channel">Quel canal de vente souhaitez-vous utiliser ?</label><select className="form-select" id="channel" name="sales_channel" required><option value="">Choisir un canal</option><option value="online_store">Ma boutique en ligne</option><option value="whatsapp_phone">WhatsApp / Téléphone</option></select></div>
      <button className="button button-primary auth-submit">Continuer</button>
    </form>
  </div></AuthLayout>;
}
