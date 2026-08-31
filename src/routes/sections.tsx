import { lazy } from "react";
import {
  Navigate,
  useRoutes,
  type NonIndexRouteObject,
} from "react-router-dom";
import AppLayout from "../layout/AppLayout";

// ----------------------------------------------------------------------
export const HomePage = lazy(() => import("../pages/Dashboard/Home"));

// Agent User
export const ListAgentUserPage = lazy(() => import("../pages/AgentUser/ListAgentUser"));
export const AgentProfilePage = lazy(() => import("../pages/Agent/AgentProfile"));

// Account
export const ChangePasswordPage = lazy(
  () => import("../pages/Account/ChangePassword")
);


// Booking
export const ListBookingPage = lazy(() => import("../pages/Booking/ListBooking"));
export const CreateBookingPage = lazy(() => import("../pages/Booking/CreateBooking"));
export const DetailBookingPage = lazy(() => import("../pages/Booking/DetailBooking"));

// Auth
export const SignInPage = lazy(() => import("../pages/AuthPages/SignIn"));
export const SignUpPage = lazy(() => import("../pages/AuthPages/SignUp"));
export const SetNewPasswordPage = lazy(() => import("../pages/AuthPages/SetNewPassword"));

export const ComingSoonPage = lazy(() => import("../pages/OtherPage/ComingSoon"));
export const NotFoundPage = lazy(() => import("../pages/OtherPage/NotFound"));

import { APP_ENV } from "../constants/constants";

// ----------------------------------------------------------------------

export const renderFallback = (
  <div className="flex h-screen items-center justify-center bg-gray-50">
    <div className="flex flex-col items-center space-y-4">
      {/* Spinner */}
      <div className="h-12 w-12 animate-spin rounded-full border-4 border-gray-300 border-t-indigo-500"></div>

      {/* Loading text */}
      <p className="text-lg font-medium text-gray-600 animate-pulse">
        Loading...
      </p>
    </div>
  </div>
);
const allRoutes: NonIndexRouteObject = {
  children: [
    { element: <HomePage />, index: true },

    // Agent routes
    { path: "agent/profile", element: <AgentProfilePage /> },

    // Agent User routes
    { path: "agent-user", element: <ListAgentUserPage /> },

    // Account routes
    { path: "account/change-password", element: <ChangePasswordPage /> },

    // Booking routes
    { path: "booking", element: <ListBookingPage /> },
    { path: "booking/create", element: <CreateBookingPage /> },
    { path: "booking/:id", element: <DetailBookingPage /> },
  ],
};

export function Router() {
  return useRoutes([
    {
      element: (
        <AppLayout />
      ),
      ...allRoutes,
    },
    {
      path: "login",
      element: APP_ENV === "production" ? <ComingSoonPage /> : <SignInPage />,
    },
    {
      path: "new-password",
      element: <SetNewPasswordPage />,
    },
    {
      path: "404",
      element: <NotFoundPage />,
    },
    {
      path: "*",
      element: <Navigate to="/404" replace />,
    },
  ]);
}
