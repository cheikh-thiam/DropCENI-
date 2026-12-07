import { AuthForm } from "../auth-form";
import { AuthLayout } from "../auth-layout";
import { requestPasswordReset } from "../actions";

export default function ForgotPasswordPage() {
  return <AuthLayout><AuthForm action={requestPasswordReset} kind="reset" /></AuthLayout>;
}
