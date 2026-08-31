import React, { Suspense } from "react";
import OpenTripSearchContent from "./OpenTripSearchContent";

export default function OpenTripSearchPage({ tripType }: { tripType?: "open" | "private" } = {}) {
  return (
    <Suspense
      fallback={
        <div className="flex h-screen items-center justify-center bg-gray-50">
          <div className="flex flex-col items-center space-y-4">
            <div className="h-12 w-12 animate-spin rounded-full border-4 border-gray-300 border-t-primary" />
            <p className="text-lg font-medium text-gray-600 animate-pulse">
              Memuat pencarian trip...
            </p>
          </div>
        </div>
      }
    >
      <OpenTripSearchContent tripType={tripType} />
    </Suspense>
  );
}
