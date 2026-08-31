import { useTripDone } from "../../services/dashboard/use-tripdone";
import { useDashboardFilter } from "../../contexts/DashboardFilterContext";

export const TripOverview = () => {
  const { data, isLoading } = useTripDone();
  const { tripType } = useDashboardFilter();

  // Show empty state for Private Trip (no data)
  if (tripType === 'private') {
    return null;
  }

  return (
    <div className="rounded-2xl border space-y-5 border-gray-200 bg-white p-5 dark:border-gray-800 dark:bg-white/[0.03] shadow md:p-6">
      {/* TITLE */}
      <h1 className="text-2xl font-semibold">Jumlah trip success</h1>

      <div className="grid grid-cols-2 gap-5">
        {isLoading ? (
          <p>Memuat data ...</p>
        ) : (
          <>
            <div className="space-y-2">
              <p>Open Trip</p>

              <div className="flex flex-col items-center justify-center gap-y-1 bg-slate-200/50 p-5 rounded-lg">
                <h1 className="font-bold text-4xl">{data.tripsDone}</h1>
                <div className="text-sm -space-y-1.5 text-center">
                  <p className={`font-semibold ${data.growth_percentage > 1 ? "before:content:['+'] text-green-500" : "text-red-500"}`}>
                    {data.growth_percentage}%
                  </p>
                  <p>dari bulan lalu</p>
                </div>
              </div>
            </div>

            <div className="space-y-2">
              <p>Private Trip</p>

              <div className="flex flex-col items-center justify-center gap-y-1 bg-slate-200/50 p-5 rounded-lg">
                <h1 className="font-bold text-4xl">{data.tripsDone}</h1>
                <div className="text-sm -space-y-1.5 text-center">
                  <p className={`font-semibold ${data.growth_percentage > 1 ? "before:content:['+'] text-green-500" : "text-red-500"}`}>
                    {data.growth_percentage}%
                  </p>
                  <p>dari bulan lalu</p>
                </div>
              </div>
            </div>
          </>
        )}
      </div>
    </div>
  );
};
