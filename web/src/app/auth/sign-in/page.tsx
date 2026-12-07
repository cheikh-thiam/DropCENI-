import { AuthForm } from "../auth-form";
import { AuthLayout } from "../auth-layout";
import { signIn } from "../actions";

export default function SignInPage() {
  return <AuthLayout><AuthForm action={signIn} kind="sign-in" /></AuthLayout>;
}
