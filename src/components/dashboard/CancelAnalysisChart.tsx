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
import { useCancelAnalysis } from '../../services/dashboard/use-cancel-analysis';
import { useDashboardFilter } from '../../contexts/DashboardFilterContext';
import { EmptyState } from './EmptyState';

export function CancelAnalysisChart() {
  const { tripType } = useDashboardFilter();
  const { data, isLoading, isError } = useCancelAnalysis();
  const cancelReasonData = data ?? [];
  const transformedReason = cancelReasonData.map((item: any) => {
    if (item.reason === 'refund') {
      return {
        ...item,
        reason: 'Refund',
      };
    }
    if (item.reason === 'move') {
      return {
        ...item,
        reason: 'Ganti Destinasi',
      };
    }
    if (item.reason === 'reschedule') {
      return {
        ...item,
        reason: 'Reschedule',
      };
    }
    return item;
  });

  const getBarColor = (index: number) => {
    const colors = [
      'hsl(0, 72%, 51%)',
      'hsl(15, 75%, 52%)',
      'hsl(30, 78%, 53%)',
      'hsl(38, 82%, 54%)',
      'hsl(45, 85%, 55%)',
    ];
    return colors[index] || colors[colors.length - 1];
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
          <h3 className="text-lg font-semibold text-foreground">Cancel Trip Analysis</h3>
          <p className="text-sm text-muted-foreground">
            Top reasons for trip cancellations
          </p>
        </div>
        <div className="flex items-center justify-center h-64">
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
          <h3 className="text-lg font-semibold text-foreground">Cancel Trip Analysis</h3>
          <p className="text-sm text-muted-foreground">
            Top reasons for trip cancellations
          </p>
        </div>
        <div className="flex items-center justify-center h-64">
          <p className="font-semibold text-red-500">Failed to load data</p>
        </div>
      </div>
    );
  }

  // Show empty state
  if (transformedReason.length === 0) {
    return (
      <div className="chart-container bg-white rounded-2xl shadow p-5">
        <div className="mb-6">
          <h3 className="text-lg font-semibold text-foreground">Cancel Trip Analysis</h3>
          <p className="text-sm text-muted-foreground">
            Top reasons for trip cancellations
          </p>
        </div>
        <div className="flex items-center justify-center h-64">
          <p className="font-semibold text-slate-500">No cancellation data available</p>
        </div>
      </div>
    );
  }

  return (
    <div className="chart-container bg-white rounded-2xl shadow p-5">
      <div className="mb-6">
        <h3 className="text-lg font-semibold text-foreground">Cancel Trip Analysis</h3>
        <p className="text-sm text-muted-foreground">
          Top reasons for trip cancellations
        </p>
      </div>

      <ResponsiveContainer width="100%" height={280}>
        <BarChart
          data={transformedReason}
          layout="vertical"
          margin={{ top: 0, right: 40, left: 0, bottom: 0 }}
        >
          <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" horizontal={true} vertical={false} />
          <XAxis
            type="number"
            tick={{ fill: 'hsl(var(--muted-foreground))', fontSize: 12 }}
            axisLine={{ stroke: 'hsl(var(--border))' }}
          />
          <YAxis
            dataKey="reason"
            type="category"
            tick={{ fill: 'hsl(var(--foreground))', fontSize: 12 }}
            axisLine={{ stroke: 'hsl(var(--border))' }}
            width={130}
          />
          <Tooltip
            contentStyle={{
              backgroundColor: '#FFF',
              border: '1px solid #636363ff',
              borderRadius: '8px',
            }}
            // @ts-ignore
            formatter={(value: number | undefined, _name: string, props: any) => value !== undefined ? [
              `${value} cancellations (${props.payload.percentage}%)`,
              'Count',
            ] : []}
          />
          <Bar dataKey="count" radius={[0, 4, 4, 0]}>
            {transformedReason.map((entry: any, index: number) => (
              <Cell key={`cell-${index}`} fill={getBarColor(index)} />
            ))}
          </Bar>
        </BarChart>
      </ResponsiveContainer>

      {/* Percentage badges */}
      <div className="mt-4 flex flex-wrap gap-2">
        {transformedReason.map((item: any, index: number) => (
          <div
            key={item.reason}
            className="flex items-center gap-2 px-3 py-1.5 bg-secondary/50 rounded-full text-sm"
          >
            <div
              className="w-2.5 h-2.5 rounded-full"
              style={{ backgroundColor: getBarColor(index) }}
            />
            <span className="text-muted-foreground">{item.reason}:</span>
            <span className="font-semibold text-foreground">{item.percentage}%</span>
          </div>
        ))}
      </div>
    </div>
  );
}