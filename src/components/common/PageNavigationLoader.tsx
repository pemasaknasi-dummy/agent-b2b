import React, { useEffect, useState, useRef } from "react";
import { useLocation } from "react-router-dom";
import { useIsFetching } from "@tanstack/react-query";

/**
 * Full-screen page loader that shows during navigation.
 * Stays visible until the new route component has loaded and rendered.
 */
const PageNavigationLoader: React.FC = () => {
  const location = useLocation();
  const isFetchingCount = useIsFetching();
  const [isNavigating, setIsNavigating] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const navigationTimeoutRef = useRef<number | null>(null);
  const hideTimeoutRef = useRef<number | null>(null);
  const minimumDisplayRef = useRef<number | null>(null);
  const previousLocationRef = useRef(location.pathname + location.search);
  const navigationStartTimeRef = useRef<number | null>(null);

  useEffect(() => {
    // Check if location actually changed
    const currentLocation = location.pathname + location.search;
    const hasChanged = previousLocationRef.current !== currentLocation;

    if (hasChanged) {
      // Show loader immediately when route changes
      setIsNavigating(true);
      setIsLoading(true);
      previousLocationRef.current = currentLocation;
      navigationStartTimeRef.current = Date.now();

      // Clear any existing timeouts
      if (navigationTimeoutRef.current) {
        window.clearTimeout(navigationTimeoutRef.current);
      }
      if (hideTimeoutRef.current) {
        window.clearTimeout(hideTimeoutRef.current);
      }
      if (minimumDisplayRef.current) {
        window.clearTimeout(minimumDisplayRef.current);
      }
    }
  }, [location.pathname, location.search]);

  // Hide loader when navigation is complete and fetches are done
  useEffect(() => {
    if (!isNavigating) return;

    // Clear any existing timeout
    if (minimumDisplayRef.current) {
      window.clearTimeout(minimumDisplayRef.current);
    }

    // Wait for React Query fetches to complete (if any)
    // Also ensure minimum display time for smooth UX
    const minDisplayTime = 300;
    const elapsed = navigationStartTimeRef.current
      ? Date.now() - navigationStartTimeRef.current
      : 0;
    const remainingTime = Math.max(0, minDisplayTime - elapsed);

    // Only start hiding process if no fetches are active
    if (isFetchingCount === 0) {
      minimumDisplayRef.current = window.setTimeout(() => {
        // Use requestAnimationFrame to ensure it happens after render
        requestAnimationFrame(() => {
          setIsLoading(false);
          // Small delay before completely hiding for smooth transition
          hideTimeoutRef.current = window.setTimeout(() => {
            setIsNavigating(false);
            navigationStartTimeRef.current = null;
          }, 200);
        });
      }, remainingTime);
    }

    return () => {
      if (minimumDisplayRef.current) {
        window.clearTimeout(minimumDisplayRef.current);
      }
      if (hideTimeoutRef.current) {
        window.clearTimeout(hideTimeoutRef.current);
      }
    };
  }, [isNavigating, isFetchingCount]);

  if (!isNavigating) return null;

  return (
    <div
      className={`fixed inset-0 z-[9999] flex items-center justify-center bg-white/80 dark:bg-gray-900/80 backdrop-blur-sm transition-opacity duration-300 ${
        isLoading ? "opacity-100" : "opacity-0"
      }`}
      style={{
        pointerEvents: isLoading ? "auto" : "none",
      }}
    >
      <div className="flex flex-col items-center space-y-4">
        {/* Spinner */}
        <div className="relative">
          <div className="h-16 w-16 animate-spin rounded-full border-4 border-gray-200 border-t-indigo-500 dark:border-gray-700 dark:border-t-indigo-400"></div>
          <div className="absolute inset-0 h-16 w-16 animate-ping rounded-full border-4 border-indigo-500/20"></div>
        </div>

        {/* Loading text */}
        <p className="text-lg font-medium text-gray-700 dark:text-gray-300">
          Loading page...
        </p>
      </div>
    </div>
  );
};

export default PageNavigationLoader;
