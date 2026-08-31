import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
} from 'recharts';
import { useTripStatus } from '../../services/dashboard/use-trip-status';
import { useDashboardFilter } from '../../contexts/DashboardFilterContext';
import { EmptyState } from './EmptyState';

const COLORS = {
  done: 'hsl(142, 71%, 45%)',
  cancel: 'hsl(0, 72%, 51%)',
};

const STATUS_LABELS = {
  done: 'Trip Selesai',
  cancel: 'Trip Cancel',
};

export function TripStatusChart() {
  const { tripType } = useDashboardFilter();
  const { data, isLoading, isError } = useTripStatus();
  const tripStatusData = data ?? [];

  // Calculate totals for pie chart
  const totals = tripStatusData.reduce(
    (acc: any, curr: any) => ({
      done: acc.done + curr.done,
      cancel: acc.cancel + curr.cancel,
    }),
    { done: 0, cancel: 0 }
  );

  const pieData = Object.entries(totals).map(([key, value]) => ({
    name: STATUS_LABELS[key as keyof typeof STATUS_LABELS],
    value,
    color: COLORS[key as keyof typeof COLORS],
  }));

  const formatNumber = (value: number) => {
    return new Intl.NumberFormat('id-ID').format(value);
  };

  // Show empty state for Private Trip (no data)
  if (tripType === 'private') {
    return null;
  }

  // Show loading state
  if (isLoading) {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-5">
        <div className="mb-6">
          <h3 className="text-lg font-semibold text-foreground">Trip Status Overview</h3>
          <p className="text-sm text-muted-foreground">
            Distribution of trip statuses over time
          </p>
        </div>
        <div className="flex items-center justify-center h-72">
          <p className="font-semibold text-slate-500">Memuat data ....</p>
        </div>
      </div>
    );
  }

  // Show error state
  if (isError) {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-5">
        <div className="mb-6">
          <h3 className="text-lg font-semibold text-foreground">Trip Status Overview</h3>
          <p className="text-sm text-muted-foreground">
            Distribution of trip statuses over time
          </p>
        </div>
        <div className="flex items-center justify-center h-72">
          <p className="font-semibold text-red-500">Failed to load data</p>
        </div>
      </div>
    );
  }

  return (
    <div className="chart-container bg-white rounded-2xl shadow p-5">
      <div className="mb-6">
        <h3 className="text-lg font-semibold text-foreground">Trip Status Overview</h3>
        <p className="text-sm text-muted-foreground">
          Distribution of trip statuses over time
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Stacked Bar Chart */}
        <div className="lg:col-span-2">
          <ResponsiveContainer width="100%" height={300}>
            <BarChart data={tripStatusData} margin={{ top: 10, right: 10, left: 0, bottom: 0 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
              <XAxis
                dataKey="period"
                tick={{ fill: 'hsl(var(--muted-foreground))', fontSize: 12 }}
                axisLine={{ stroke: 'hsl(var(--border))' }}
              />
              <YAxis
                tick={{ fill: 'hsl(var(--muted-foreground))', fontSize: 12 }}
                axisLine={{ stroke: 'hsl(var(--border))' }}
              />
              <Tooltip
                contentStyle={{
                  backgroundColor: '#FFF',
                  border: '1px solid #636363ff',
                  borderRadius: '8px',
                }}
              />
              <Legend />
              <Bar dataKey="done" name="Trip Selesai" stackId="a" fill={COLORS.done} />
              <Bar dataKey="cancel" name="Trip Cancel" stackId="a" fill={COLORS.cancel} radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>

        {/* Donut Chart */}
        <div className="flex flex-col items-center justify-center">
          <ResponsiveContainer width="100%" height={260}>
            <PieChart>
              <Pie
                data={pieData}
                cx="50%"
                cy="50%"
                innerRadius={50}
                outerRadius={85}
                paddingAngle={2}
                dataKey="value"
              >
                {pieData.map((entry, index) => (
                  <Cell key={`cell-${index}`} fill={entry.color} />
                ))}
              </Pie>
              <Tooltip
                contentStyle={{
                  backgroundColor: '#FFF',
                  border: '1px solid #636363ff',
                  borderRadius: '8px',
                }}
                formatter={(value: number | undefined) => value !== undefined ? formatNumber(value) : 'N/A'}
              />
            </PieChart>
          </ResponsiveContainer>
          <div className="flex flex-wrap gap-2 justify-center mt-2">
            {pieData.map((entry) => (
              <div key={entry.name} className="flex items-center gap-1.5 text-xs">
                <div className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: entry.color }} />
                <span className="text-muted-foreground">{entry.name}</span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}