import SetNewPasswordForm from "../../components/auth/SetNewPasswordForm";
import PageMeta from "../../components/common/PageMeta";
import AuthLayout from "./AuthPageLayout";

export default function SetNewPassword() {
  return (
    <>
      <PageMeta
        title="Agent Panel - Set New Password"
        description="Set your new password for Travel Buddies Agent Panel"
      />
      <AuthLayout>
        <SetNewPasswordForm />
      </AuthLayout>
    </>
  );
}
