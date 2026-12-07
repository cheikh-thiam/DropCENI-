import { signOut } from "@/app/auth/actions";
import { AuthLayout } from "@/app/auth/auth-layout";

export default function AccountSuspendedPage() {
  return <AuthLayout><div className="auth-form-wrap">
    <h2>Compte suspendu</h2>
    <p className="auth-subtitle">L’accès à votre espace est temporairement suspendu. Contactez l’équipe DropCENI pour obtenir de l’aide.</p>
    <form action={signOut}><button className="button button-primary auth-submit">Se déconnecter</button></form>
  </div></AuthLayout>;
}
