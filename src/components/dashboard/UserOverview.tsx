import { Calendar, TrendingDown, TrendingUp, Users } from "lucide-react";
import { useUserOverview } from "../../services/dashboard/use-users";
import { useDashboardFilter } from "../../contexts/DashboardFilterContext";

export default function UserOverview() {
  const { tripType } = useDashboardFilter();
  const { data, isLoading } = useUserOverview();

  const isPositiveGrowth = data?.growth_percentage >= 0;

  // Show empty state for Private Trip (no data)
  if (tripType === 'private') {
    return null;
  }

  return (
    <div className="rounded-2xl border border-gray-200 bg-white p-6 dark:border-gray-800 dark:bg-white/[0.03] shadow-sm hover:shadow-md transition-shadow duration-300">
      {/* Header */}
      <div className="flex items-center gap-3 mb-6">
        <div className="p-2.5 rounded-xl bg-blue-50 dark:bg-blue-500/10">
          <Users className="w-5 h-5 text-blue-600 dark:text-blue-400" />
        </div>
        <h2 className="text-lg font-semibold text-gray-900 dark:text-white">Total User Register</h2>
      </div>

      {isLoading ? (
        <div className="flex items-center justify-center py-12">
          <div className="flex flex-col items-center gap-3">
            <div className="w-8 h-8 border-3 border-gray-300 border-t-blue-600 rounded-full animate-spin"></div>
            <p className="text-sm text-gray-500">Memuat data...</p>
          </div>
        </div>
      ) : (
        <div className="space-y-5">
          {/* Main Stats */}
          <div className="bg-gradient-to-br from-blue-50 to-indigo-50 dark:from-blue-500/5 dark:to-indigo-500/5 rounded-xl p-6 border border-blue-100 dark:border-blue-500/20">
            <div className="flex items-end justify-between">
              <div>
                <p className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-1">Current Total</p>
                <h3 className="text-4xl font-bold text-gray-900 dark:text-white">{data.currTotalUser.toLocaleString("id-ID")}</h3>
              </div>

              {/* Growth Badge */}
              <div
                className={`flex items-center gap-1.5 px-3 py-1.5 rounded-lg font-semibold text-sm ${
                  isPositiveGrowth
                    ? "bg-green-100 text-green-700 dark:bg-green-500/20 dark:text-green-400"
                    : "bg-red-100 text-red-700 dark:bg-red-500/20 dark:text-red-400"
                }`}
              >
                {isPositiveGrowth ? <TrendingUp className="w-4 h-4" /> : <TrendingDown className="w-4 h-4" />}
                <span>{Math.abs(data.growth_percentage).toFixed(1)}%</span>
              </div>
            </div>
          </div>

          {/* Previous Month Comparison */}
          <div className="flex items-center justify-between p-4 rounded-lg bg-gray-50 dark:bg-gray-800/50 border border-gray-100 dark:border-gray-700">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-lg bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700">
                <Calendar className="w-4 h-4 text-gray-600 dark:text-gray-400" />
              </div>
              <div>
                <p className="text-xs font-medium text-gray-500 dark:text-gray-400">Bulan Lalu</p>
                <p className="text-base font-semibold text-gray-900 dark:text-white">{data.totalPrevMonthUser.toLocaleString("id-ID")}</p>
              </div>
            </div>

            <div className="text-right">
              <p className="text-xs font-medium text-gray-500 dark:text-gray-400">Pertumbuhan</p>
              <p className={`text-base font-semibold ${isPositiveGrowth ? "text-green-600 dark:text-green-400" : "text-red-600 dark:text-red-400"}`}>
                {isPositiveGrowth ? "+" : ""}
                {(data.currTotalUser - data.totalPrevMonthUser).toLocaleString("id-ID")} users
              </p>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
