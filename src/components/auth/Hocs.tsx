import React, { Suspense } from "react";
import { useAuth } from "../../context/AuthContext";
import { SignInPage, ComingSoonPage, renderFallback } from "../../routes/sections";
import { useLocation } from "react-router-dom";
import { APP_ENV } from "../../constants/constants";

const PUBLIC_ROUTES = ["/login", "/new-password", "/404"];

export function withAuth(WrappedApp: React.ComponentType) {
  function AppWithAuth() {
    const { isAuth } = useAuth();
    const location = useLocation();

    if (!isAuth && !PUBLIC_ROUTES.includes(location.pathname)) {
        return (
          <Suspense fallback={renderFallback}>
            {APP_ENV === "production" ? <ComingSoonPage /> : <SignInPage />}
          </Suspense>
        );
    }

    return <WrappedApp />;
  }

  const displayName =
    WrappedApp.displayName || WrappedApp.name || "AppComponent";
  AppWithAuth.displayName = `withAuth(${displayName})`;

  return AppWithAuth;
}
