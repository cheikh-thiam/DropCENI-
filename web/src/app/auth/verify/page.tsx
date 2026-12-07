import { AuthForm } from "../auth-form";
import { AuthLayout } from "../auth-layout";
import { verifyEmail } from "../actions";

export default async function VerifyPage({
  searchParams,
}: {
  searchParams: Promise<{ email?: string | string[] }>;
}) {
  const { email = "" } = await searchParams;
  return <AuthLayout><AuthForm action={verifyEmail} kind="verify" email={Array.isArray(email) ? email[0] ?? "" : email} /></AuthLayout>;
}
