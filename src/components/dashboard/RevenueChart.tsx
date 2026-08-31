import { useState } from "react";
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer, PieChart, Pie, Cell } from "recharts";
import { EmptyState } from "./EmptyState";
import { useRevenueBySource } from "../../services/dashboard/use-revenue-by-source";
import { TripTypeToggle } from "./TripTypeToggle";
import { useDashboardFilter } from "../../contexts/DashboardFilterContext";

const COLORS = {
  xenditAndroid: "hsl(173, 58%, 39%)",
  xenditIos: "hsl(199, 89%, 48%)",
  cmsAgent: "hsl(262, 52%, 47%)",
  cmsAdmin: "hsl(38, 92%, 50%)",
  cmsMarketplace: "hsl(328, 85%, 46%)",
  cmsOTA: "hsla(0, 79%, 37%, 1.00)",
};

const SOURCE_LABELS = {
  xenditAndroid: "Android",
  xenditIos: "iOS",
  cmsAgent: "CMS Agent",
  cmsAdmin: "CMS Admin",
  cmsMarketplace: "CMS Marketplace",
  cmsOTA: "CMS OTA",
};

export function RevenueChart() {
  const { tripType, setTripType } = useDashboardFilter();
  const years = [2025, 2026, 2027, 2028, 2029, 2030];
  const currYear = new Date().getFullYear();
  const [year, setYear] = useState<number>(currYear);

  const { data, isLoading, isError } = useRevenueBySource(year);
  const revenueData = data ?? [];

  const formatCurrency = (value: number) => {
    return new Intl.NumberFormat("id-ID", {
      style: "currency",
      currency: "IDR",
      notation: "compact",
      maximumFractionDigits: 1,
    }).format(value);
  };

  // Calculate totals for pie chart
  const totals = revenueData.reduce(
    (acc: any, curr: any) => ({
      xenditAndroid: acc.xenditAndroid + curr.xenditAndroid,
      xenditIos: acc.xenditIos + curr.xenditIos,
      cmsAgent: acc.cmsAgent + curr.cmsAgent,
      cmsAdmin: acc.cmsAdmin + curr.cmsAdmin,
      cmsMarketplace: acc.cmsMarketplace + curr.cmsMarketplace,
      cmsOTA: acc.cmsOTA + curr.cmsOTA,
    }),
    { xenditAndroid: 0, xenditIos: 0, cmsAgent: 0, cmsAdmin: 0, cmsMarketplace: 0, cmsOTA: 0 },
  );

  const pieData = Object.entries(totals).map(([key, value]) => ({
    name: SOURCE_LABELS[key as keyof typeof SOURCE_LABELS],
    value,
    color: COLORS[key as keyof typeof COLORS],
  }));

  // Show empty state for Private Trip (no data)
  if (tripType === "private") {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-4 sm:p-5">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-6">
          <div>
            <h3 className="text-base sm:text-lg font-semibold text-foreground">Revenue Analytics</h3>
            <p className="text-xs sm:text-sm text-muted-foreground">Revenue breakdown by source</p>
          </div>
          <div className="w-full sm:w-auto">
            <TripTypeToggle value={tripType} onChange={setTripType} />
          </div>
        </div>
        <EmptyState title="No Private Trip Revenue Yet" description="Private Trip feature is launching soon. Revenue data will appear here once bookings begin." type="coming-soon" />
      </div>
    );
  }

  // Show loading state
  if (isLoading) {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-4 sm:p-5">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-6">
          <div>
            <h3 className="text-base sm:text-lg font-semibold text-foreground">Revenue Analytics</h3>
            <p className="text-xs sm:text-sm text-muted-foreground">Revenue breakdown by source</p>
          </div>
          <div className="w-full sm:w-auto">
            <TripTypeToggle value={tripType} onChange={setTripType} />
          </div>
        </div>
        <div className="flex items-center justify-center h-48 sm:h-80">
          <p className="font-semibold text-sm sm:text-base text-slate-500">Memuat data ....</p>
        </div>
      </div>
    );
  }

  // Show error state
  if (isError) {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-4 sm:p-5">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-6">
          <div>
            <h3 className="text-base sm:text-lg font-semibold text-foreground">Revenue Analytics</h3>
            <p className="text-xs sm:text-sm text-muted-foreground">Revenue breakdown by source</p>
          </div>
          <div className="w-full sm:w-auto">
            <TripTypeToggle value={tripType} onChange={setTripType} />
          </div>
        </div>
        <EmptyState title="Failed to Load Data" description="Unable to fetch revenue data. Please try again later." type="error" />
      </div>
    );
  }

  return (
    <div className="chart-container bg-white rounded-2xl shadow p-4 sm:p-5">
      {/* Header Section */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-6">
        <div>
          <h3 className="text-base sm:text-lg font-semibold text-foreground">Revenue Analytics</h3>
          <p className="text-xs sm:text-sm text-muted-foreground">Revenue breakdown by source</p>
        </div>
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 w-full sm:w-auto">
          <select name="year" id="year" className="ring-2 ring-gray-400 px-3 sm:px-2 py-2 sm:py-1 rounded-md text-xs sm:text-sm bg-white w-full sm:w-auto" value={year} onChange={(e) => setYear(Number(e.target.value))}>
            {years.map((y) => (
              <option key={y} value={y}>
                {y}
              </option>
            ))}
          </select>
          <div className="w-full sm:w-auto">
            <TripTypeToggle value={tripType} onChange={setTripType} />
          </div>
        </div>
      </div>

      {/* Charts Grid */}
      <div className="flex flex-col lg:flex-row gap-6">
        {/* Stacked Bar Chart */}
        <div className="w-full lg:w-2/3">
          <div className="h-[250px] sm:h-[280px] lg:h-[320px]">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart
                data={revenueData}
                margin={{
                  top: 10,
                  right: 10,
                  left: 0,
                  bottom: 0,
                }}
              >
                <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
                <XAxis dataKey="period" tick={{ fill: "hsl(var(--muted-foreground))", fontSize: 10 }} axisLine={{ stroke: "hsl(var(--border))" }} interval="preserveStartEnd" angle={-45} textAnchor="end" height={50} />
                <YAxis
                  tick={{ fill: "hsl(var(--muted-foreground))", fontSize: 10 }}
                  axisLine={{ stroke: "hsl(var(--border))" }}
                  tickFormatter={(value) => {
                    if (value >= 1000000) return `${(value / 1000000).toFixed(1)}M`;
                    if (value >= 1000) return `${(value / 1000).toFixed(0)}K`;
                    return value.toString();
                  }}
                  width={45}
                />
                <Tooltip
                  contentStyle={{
                    backgroundColor: "#FFF",
                    border: "1px solid #636363ff",
                    borderRadius: "8px",
                    padding: "8px 12px",
                    fontSize: "12px",
                  }}
                  formatter={(value: number | undefined) => (value !== undefined ? formatCurrency(value) : "N/A")}
                />
                <Legend
                  wrapperStyle={{
                    fontSize: "10px",
                    paddingTop: "10px",
                  }}
                />
                <Bar dataKey="xenditAndroid" name="Android" stackId="a" fill={COLORS.xenditAndroid} radius={[0, 0, 0, 0]} />
                <Bar dataKey="xenditIos" name="iOS" stackId="a" fill={COLORS.xenditIos} radius={[0, 0, 0, 0]} />
                <Bar dataKey="cmsAgent" name="CMS Agent" stackId="a" fill={COLORS.cmsAgent} radius={[0, 0, 0, 0]} />
                <Bar dataKey="cmsAdmin" name="CMS Admin" stackId="a" fill={COLORS.cmsAdmin} radius={[0, 0, 0, 0]} />
                <Bar dataKey="cmsMarketplace" name="CMS Marketplace" stackId="a" fill={COLORS.cmsMarketplace} radius={[4, 4, 0, 0]} />
                <Bar dataKey="cmsOTA" name="CMS OTA" stackId="a" fill={COLORS.cmsOTA} radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Donut Chart */}
        <div className="w-full lg:w-1/3">
          <div className="flex flex-col items-center justify-center h-full">
            <div className="h-[200px] sm:h-[240px] lg:h-[280px] w-full">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={pieData} cx="50%" cy="50%" innerRadius={window.innerWidth < 640 ? 40 : window.innerWidth < 1024 ? 50 : 60} outerRadius={window.innerWidth < 640 ? 70 : window.innerWidth < 1024 ? 85 : 100} paddingAngle={2} dataKey="value">
                    {pieData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={entry.color} />
                    ))}
                  </Pie>
                  <Tooltip
                    contentStyle={{
                      backgroundColor: "#FFF",
                      border: "1px solid #636363ff",
                      borderRadius: "8px",
                      padding: "8px 12px",
                      fontSize: "12px",
                    }}
                    formatter={(value: number | undefined) => (value !== undefined ? formatCurrency(value) : "N/A")}
                  />
                </PieChart>
              </ResponsiveContainer>
            </div>
            {/* Legend Items */}
            <div className="grid grid-cols-2 sm:flex flex-wrap gap-2 justify-center mt-4 w-full px-2">
              {pieData.map((entry) => (
                <div key={entry.name} className="flex items-center gap-1.5 text-xs whitespace-nowrap">
                  <div className="w-2.5 h-2.5 rounded-full flex-shrink-0" style={{ backgroundColor: entry.color }} />
                  <span className="text-muted-foreground text-xs truncate max-w-[100px] sm:max-w-none">{entry.name}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
