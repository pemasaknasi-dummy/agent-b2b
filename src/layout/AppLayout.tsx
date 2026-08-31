import { Outlet, useLocation } from "react-router";
import AppHeader from "./AppHeader";
import { renderFallback } from "../routes/sections";
import { Suspense, useEffect } from "react";
import TopLoader from "../components/common/TopLoader";
import PageNavigationLoader from "../components/common/PageNavigationLoader";
import "react-day-picker/dist/style.css";

const AppLayout: React.FC = () => {
  const location = useLocation();

  // Automatically clear booking draft when navigating outside open-trip/private-trip creation paths
  useEffect(() => {
    const isBookingPath =
      location.pathname.startsWith("/booking/open-trip") ||
      location.pathname.startsWith("/booking/private-trip");

    if (!isBookingPath) {
      try {
        sessionStorage.removeItem("createBooking_draft");
      } catch {
        /* ignore */
      }
    }
  }, [location.pathname]);

  return (
    <div className="min-h-screen bg-[#F5F6FA]">
      <TopLoader />
      <PageNavigationLoader />
      <AppHeader />
      <main className="max-w-7xl mx-auto px-4 sm:px-6 py-6">
        <Suspense fallback={renderFallback}>
          <Outlet />
        </Suspense>
      </main>
    </div>
  );
};

export default AppLayout;
