import React, { useEffect, useMemo, useRef, useState } from "react";
import { useIsFetching } from "@tanstack/react-query";
import { useLocation } from "react-router-dom";

/**
 * A thin, fixed top progress bar that shows during route transitions and active queries.
 */
const TopLoader: React.FC = () => {
  const location = useLocation();
  const isFetchingCount = useIsFetching();

  const [isRouteChanging, setIsRouteChanging] = useState(false);
  const hideTimeoutRef = useRef<number | null>(null);
  const showTimeoutRef = useRef<number | null>(null);

  // Detect route path changes to show the bar briefly to indicate navigation
  useEffect(() => {
    // Debounce show to avoid flicker on ultra-fast transitions
    if (showTimeoutRef.current) window.clearTimeout(showTimeoutRef.current);
    showTimeoutRef.current = window.setTimeout(() => {
      setIsRouteChanging(true);
    }, 50);

    // Ensure it hides even if there are no fetches
    if (hideTimeoutRef.current) window.clearTimeout(hideTimeoutRef.current);
    hideTimeoutRef.current = window.setTimeout(() => {
      setIsRouteChanging(false);
    }, 400);

    return () => {
      if (showTimeoutRef.current) window.clearTimeout(showTimeoutRef.current);
      if (hideTimeoutRef.current) window.clearTimeout(hideTimeoutRef.current);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [location.pathname, location.search, location.hash]);

  const isActive = useMemo(() => {
    return isRouteChanging || isFetchingCount > 0;
  }, [isRouteChanging, isFetchingCount]);

  return (
    <div className="pointer-events-none fixed left-0 top-0 z-[var(--z-index-99999)] h-0.5 w-full">
      <div
        className={
          "h-full w-full origin-left transform transition-opacity duration-200 " +
          (isActive ? "opacity-100" : "opacity-0")
        }
        style={{
          background:
            "linear-gradient(90deg, var(--color-brand-500) 0%, var(--color-blue-light-500) 50%, var(--color-brand-600) 100%)",
          animation: isActive ? "tb-indeterminate 1.2s infinite" : undefined,
        }}
      />

      {/* Local keyframes to avoid global CSS edits */}
      <style>{`
        @keyframes tb-indeterminate {
          0% { transform: scaleX(0.1) translateX(-10%); }
          50% { transform: scaleX(0.6) translateX(30%); }
          100% { transform: scaleX(0.1) translateX(110%); }
        }
      `}</style>
    </div>
  );
};

export default TopLoader;
