import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  Cell,
} from 'recharts';
import { useTopTripsByBooking } from '../../services/dashboard/use-top-trips-by-booking';
import { useDashboardFilter } from '../../contexts/DashboardFilterContext';
import { EmptyState } from './EmptyState';

export function TopDestinationsChart() {
  const { tripType } = useDashboardFilter();
  const { data, isLoading, isError } = useTopTripsByBooking();
  const destinationData = data ?? [];

  const formatNumber = (value: number) => {
    return new Intl.NumberFormat('id-ID').format(value);
  };

  // Generate gradient colors from accent to info
  const getBarColor = (index: number) => {
    const colors = [
      'hsl(173, 58%, 39%)',
      'hsl(178, 65%, 42%)',
      'hsl(183, 72%, 45%)',
      'hsl(188, 79%, 46%)',
      'hsl(193, 85%, 47%)',
      'hsl(195, 88%, 48%)',
      'hsl(197, 89%, 50%)',
      'hsl(199, 89%, 52%)',
      'hsl(201, 89%, 54%)',
      'hsl(203, 89%, 56%)',
    ];
    return colors[index] || colors[colors.length - 1];
  };

  // Custom tick component to truncate long names
  const CustomYAxisTick = (props: any) => {
    const { x, y, payload } = props;
    const maxLength = 18; // Maximum characters before truncation
    const text = payload.value;
    const truncatedText = text.length > maxLength ? text.substring(0, maxLength) + '...' : text;

    return (
      <g transform={`translate(${x},${y})`}>
        <text
          x={0}
          y={0}
          dy={4}
          textAnchor="end"
          fill="hsl(var(--foreground))"
          fontSize={12}
          fontWeight={500}
        >
          <title>{text}</title>
          {truncatedText}
        </text>
      </g>
    );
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
          <h3 className="text-lg font-semibold text-foreground">Top 10 Destinations</h3>
          <p className="text-sm text-muted-foreground">
            Destinations with highest trip bookings
          </p>
        </div>
        <div className="flex items-center justify-center h-96">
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
          <h3 className="text-lg font-semibold text-foreground">Top 10 Destinations</h3>
          <p className="text-sm text-muted-foreground">
            Destinations with highest trip bookings
          </p>
        </div>
        <div className="flex items-center justify-center h-96">
          <p className="font-semibold text-red-500">Failed to load data</p>
        </div>
      </div>
    );
  }

  // Show empty state if no data
  if (destinationData.length === 0) {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-5">
        <div className="mb-6">
          <h3 className="text-lg font-semibold text-foreground">Top 10 Destinations</h3>
          <p className="text-sm text-muted-foreground">
            Destinations with highest trip bookings
          </p>
        </div>
        <div className="flex items-center justify-center h-96">
          <p className="font-semibold text-slate-500">No data available</p>
        </div>
      </div>
    );
  }

  return (
    <div className="chart-container bg-white rounded-2xl shadow p-5">
      <div className="mb-6">
        <h3 className="text-lg font-semibold text-foreground">Top 10 Destinations</h3>
        <p className="text-sm text-muted-foreground">
          Destinations with highest trip bookings
        </p>
      </div>

      <ResponsiveContainer width="100%" height={500}>
        <BarChart
          data={destinationData}
          layout="vertical"
          margin={{ top: 5, right: 20, left: 10, bottom: 5 }}
        >
          <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" horizontal={true} vertical={false} />
          <XAxis
            type="number"
            tick={{ fill: 'hsl(var(--muted-foreground))', fontSize: 12 }}
            axisLine={{ stroke: 'hsl(var(--border))' }}
            tickFormatter={formatNumber}
          />
          <YAxis
            dataKey="name"
            type="category"
            tick={<CustomYAxisTick />}
            axisLine={{ stroke: 'hsl(var(--border))' }}
            width={150}
          />
          <Tooltip
            contentStyle={{
              backgroundColor: '#FFF',
              border: '1px solid #636363ff',
              borderRadius: '8px',
            }}
            formatter={(value: number | undefined) => value !== undefined ? [formatNumber(value), 'Bookings'] : []}
          />
          <Bar dataKey="trips" radius={[0, 4, 4, 0]}>
            {destinationData.map((entry: any, index: number) => (
              <Cell key={`cell-${index}`} fill={getBarColor(index)} />
            ))}
          </Bar>
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}