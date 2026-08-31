import { useTripCancelRefund } from "../../services/dashboard/user-trip-cancel-refund";

export const TripCancelRefund = () => {
  const { data, isLoading } = useTripCancelRefund();

  return (
    <div className="rounded-2xl border space-y-5 border-gray-200 bg-white p-5 dark:border-gray-800 dark:bg-white/[0.03] md:p-6 shadow h-full">
      <h1 className="text-lg font-semibold">Most Cancelled / Refund Trip</h1>

      <table className="w-full table-fixed">
        <thead>
          <tr className="text-left font-semibold">
            <th className="w-1/10">No. </th>
            <th className="w-1/2">Trip</th>
            <th className="w-1/4 text-center">Cancel</th>
            <th className="w-1/4 text-center">Refund</th>
          </tr>
        </thead>

        <tbody className="divide-y">
          {isLoading ? (
            <tr>
              <td className="w-1/2 py-5 font-semibold">Memuat data ....</td>
            </tr>
          ) : data.length === 0 ? (
            <tr>
              <td className="w-1/2 py-5 font-semibold text-gray-500">Data belum ditemukan.</td>
            </tr>
          ) : (
            data.map((item: any, index: number) => (
              <tr key={index}>
                <td>{index+1}</td>
                <td className="w-1/2 py-5">{item.trip_name}</td>
                <td className="w-1/4 text-center">{item.trip_cancel}</td>
                <td className="w-1/4 text-center">{item.trip_refund}</td>
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
};
