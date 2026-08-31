import React, { Suspense } from "react";
import { useAuth } from "../../context/AuthContext";
import { SignInPage, ComingSoonPage, renderFallback } from "../../routes/sections";
import { useLocation } from "react-router-dom";
import { APP_ENV } from "../../constants/constants";

const PUBLIC_ROUTES = ["/login", "/forgot-password", "/reset-password", "/new-password", "/404"];
const PUBLIC_PREFIXES = ["/eventagent"];

function isPublicRoute(pathname: string) {
  if (PUBLIC_ROUTES.includes(pathname)) return true;
  if (PUBLIC_PREFIXES.some((prefix) => pathname.startsWith(prefix))) return true;
  return false;
}

export function withAuth(WrappedApp: React.ComponentType) {
  function AppWithAuth() {
    const { isAuth } = useAuth();
    const location = useLocation();

    if (!isAuth && !isPublicRoute(location.pathname)) {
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
