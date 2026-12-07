import { AuthForm } from "../auth-form";
import { AuthLayout } from "../auth-layout";
import { signUp } from "../actions";

export default function SignUpPage() {
  return <AuthLayout><AuthForm action={signUp} kind="sign-up" /></AuthLayout>;
}
