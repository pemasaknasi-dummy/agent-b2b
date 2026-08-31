import PageMeta from "../../components/common/PageMeta";
import AuthLayout from "./AuthPageLayout";
import SignInForm from "../../components/auth/SignInForm";

export default function SignIn() {
  return (
    <>
      <PageMeta
        title="Agent Panel - Sign In"
        description="Sign in to Travel Buddies Agent Panel"
      />
      <AuthLayout>
        <SignInForm />
      </AuthLayout>
    </>
  );
}
