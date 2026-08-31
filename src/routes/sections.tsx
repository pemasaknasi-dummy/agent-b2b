import { lazy } from "react";
import {
  Navigate,
  useRoutes,
  type NonIndexRouteObject,
} from "react-router-dom";
import AppLayout from "../layout/AppLayout";

// ----------------------------------------------------------------------
export const HomePage = lazy(() => import("../pages/Dashboard/Home"));
export const BerandaPage = lazy(() => import("../pages/Home/Beranda"));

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
export const OpenTripSearchPage = lazy(() => import("../pages/Booking/OpenTripSearch"));
export const DetailBookingPage = lazy(() => import("../pages/Booking/DetailBooking"));
export const FlightBookingPage = lazy(() => import("../pages/Booking/FlightBookingPage"));
export const TrainBookingPage = lazy(() => import("../pages/Booking/TrainBookingPage"));
export const HotelBookingPage = lazy(() => import("../pages/Booking/HotelBookingPage"));
export const InvoicePage = lazy(() => import("../pages/Booking/InvoicePage"));

// Auth
export const SignInPage = lazy(() => import("../pages/AuthPages/SignIn"));
export const SignUpPage = lazy(() => import("../pages/AuthPages/SignUp"));
export const SetNewPasswordPage = lazy(() => import("../pages/AuthPages/SetNewPassword"));
export const ForgotPasswordPage = lazy(() => import("../pages/AuthPages/ForgotPassword"));
export const ResetPasswordPage = lazy(() => import("../pages/AuthPages/ResetPassword"));

// EventAgent
export const EventAgentFormPage = lazy(() => import("../pages/EventAgent/EventAgentFormPage"));
export const EventAgentQrPage = lazy(() => import("../pages/EventAgent/EventAgentQrPage"));
export const EventAgentDownloadPdfPage = lazy(() => import("../pages/EventAgent/EventAgentDownloadPdfPage"));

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
    { element: <BerandaPage />, index: true },
    { path: "beranda", element: <Navigate to="/" replace /> },
    { path: "dashboard", element: <HomePage /> },

    // Agent routes
    { path: "agent/profile", element: <AgentProfilePage /> },

    // Agent User routes
    { path: "agent-user", element: <ListAgentUserPage /> },

    // Account routes
    { path: "account/change-password", element: <ChangePasswordPage /> },

    // Booking routes
    { path: "booking", element: <ListBookingPage /> },
    { path: "booking/open-trip/create", element: <OpenTripSearchPage tripType="open" /> },
    { path: "booking/private-trip/create", element: <OpenTripSearchPage tripType="private" /> },
    { path: "booking/private-trip", element: <Navigate to="/booking/private-trip/create" replace /> },
    { path: "booking/open-trip", element: <Navigate to="/booking/open-trip/create" replace /> },
    { path: "booking/create", element: <Navigate to="/booking/open-trip/create" replace /> },
    { path: "booking/flight", element: <FlightBookingPage /> },
    { path: "booking/train", element: <TrainBookingPage /> },
    { path: "booking/hotel", element: <HotelBookingPage /> },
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
      path: "booking/:id/invoice",
      element: <InvoicePage />,
    },
    {
      path: "eventagent",
      element: <EventAgentFormPage />,
    },
    {
      path: "eventagent/form",
      element: <EventAgentFormPage />,
    },
    {
      path: "eventagent/qr",
      element: <EventAgentQrPage />,
    },
    {
      path: "eventagent/:registrationNumber/download",
      element: <EventAgentDownloadPdfPage />,
    },
    {
      path: "login",
      element: APP_ENV === "production" ? <ComingSoonPage /> : <SignInPage />,
    },
    {
      path: "forgot-password",
      element: <ForgotPasswordPage />,
    },
    {
      path: "reset-password",
      element: <ResetPasswordPage />,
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
