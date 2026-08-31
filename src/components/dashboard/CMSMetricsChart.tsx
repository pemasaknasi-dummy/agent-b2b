import { useEffect, useState } from 'react';
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from 'recharts';
import { Package } from 'lucide-react';
import { http } from '../../utils/http';
import { useDashboardFilter } from '../../contexts/DashboardFilterContext';
import { EmptyState } from './EmptyState';

export function CMSMetricsChart() {
  const { tripType } = useDashboardFilter();
  const [data, setData] = useState<{ period: string; items: number }[]>([]);
  const [total, setTotal] = useState(0);
  const [growth, setGrowth] = useState(0);

  useEffect(() => {
    http<{ period: string; items: number }[]>('/additionals/metrics/growth')
      .then((res) => {
        setData(res);

        // Find current month index based on "MMM yy" format
        const now = new Date();
        const currentMonthShort = now.toLocaleString('default', { month: 'short' });
        const currentYearShort = now.getFullYear().toString().slice(-2);
        const currentLabel = `${currentMonthShort} ${currentYearShort}`;

        let verifyIndex = res.findIndex(item => item.period === currentLabel);
        
        // If current month not in range (e.g. range is future-shifted or past?), default to last available
        // But user requested Aug 25 - Aug 26. "Now" is Jan 26. It SHOULD be in there.
        if (verifyIndex === -1) {
            // fallback: check if we are possibly 'after' the range? Use last.
            // if 'before' the range? Use first.
            // simpler: just use last item if not found, or maybe the chart just shows what it shows.
            verifyIndex = res.length - 1;
        }

        const currentItems = res[verifyIndex]?.items || 0;
        setTotal(currentItems);

        // Growth vs Previous Month in the series
        // Note: consecutive array items are consecutive months in this custom range.
        const prevIndex = verifyIndex - 1;
        const prevItems = prevIndex >= 0 ? res[prevIndex].items : 0; 
        
        // If prevIndex < 0, it means we are at start of the chart (Aug 25).
        // The 'prevItems' would be the baseline. But we don't have it explicitly separate, 
        // though `res[0].items` includes the baseline.
        // We can't calculate growth for the *very first* point of the chart unless we knew the exact baseline separately 
        // OR we assume the first point has no growth context.
        // Let's settle for 0 growth if it's the first point.
        
        if (prevIndex >= 0 && prevItems > 0) {
          const growthRate = ((currentItems - prevItems) / prevItems) * 100;
          setGrowth(growthRate);
        } else {
             setGrowth(0);
        }

      })
      .catch(console.error);
  }, []);

  // Show empty state for Private Trip (no data)
  if (tripType === 'private') {
    return null;
  }


  return (
    <div className="chart-container bg-white rounded-2xl shadow p-5">
      <div className="flex items-start justify-between mb-6">
        <div>
          <h3 className="text-lg font-semibold text-foreground">CMS Additional Items</h3>
          <p className="text-sm text-muted-foreground">
            Total items registered in CMS
          </p>
        </div>
        <div className="flex items-center gap-3 px-4 py-2 bg-accent/10 rounded-lg">
          <Package className="h-5 w-5 text-accent" />
          <div>
            <p className="text-2xl font-bold text-foreground">
              {total.toLocaleString('id-ID')}
            </p>
            <p className={`text-xs ${growth >= 0 ? 'text-success' : 'text-red-500'}`}>
              {growth > 0 ? '+' : ''}{growth.toFixed(1)}% this period
            </p>
          </div>
        </div>
      </div>

      <ResponsiveContainer width="100%" height={200}>
        <LineChart data={data} margin={{ top: 10, right: 10, left: 0, bottom: 0 }}>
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
            formatter={(value: number | undefined) => value !== undefined ? [value.toLocaleString('id-ID'), 'Items'] : 'N/A'}
          />
          <Line
            type="monotone"
            dataKey="items"
            stroke="hsl(173, 58%, 39%)"
            strokeWidth={3}
            dot={{ fill: 'hsl(173, 58%, 39%)', strokeWidth: 2, r: 4 }}
            activeDot={{ r: 6, fill: 'hsl(173, 58%, 39%)' }}
          />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}