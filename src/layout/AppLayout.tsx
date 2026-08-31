import { Outlet } from "react-router";
import AppHeader from "./AppHeader";
import { renderFallback } from "../routes/sections";
import { Suspense } from "react";
import TopLoader from "../components/common/TopLoader";
import PageNavigationLoader from "../components/common/PageNavigationLoader";
import "react-day-picker/dist/style.css";

const AppLayout: React.FC = () => {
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
