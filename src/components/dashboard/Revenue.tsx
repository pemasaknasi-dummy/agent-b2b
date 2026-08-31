"use client";

import Chart from "react-apexcharts";
import { useRevenueXendit } from "../../services/dashboard/use-revenue-xendit";
import { useState } from "react";

export default function Revenue() {
  const years = [2025, 2026, 2027, 2028, 2029, 2030];
  const currYear = new Date().getFullYear();
  const [year, setYear] = useState<number>(currYear);
  const { data, isLoading } = useRevenueXendit(year);
  const chartData = data ?? [];

  const series = [
    {
      name: "Revenue Xendit",
      data: chartData.map((rev: any) => rev.revenue_xendit),
    },
    {
      name: "Revenue Manual",
      data: chartData.map((rev: any) => rev.revenue_manual),
    },
  ];

  const options = {
    chart: {
      type: "area",
      toolbar: {
        show: false,
      },
    },
    stroke: {
      curve: "smooth",
      width: 3,
    },
    fill: {
      type: "gradient",
      gradient: {
        shadeIntensity: 1,
        opacityFrom: 0.4,
        opacityTo: 0.1,
        stops: [0, 90, 100],
      },
    },
    dataLabels: {
      enabled: false,
    },
    colors: ["#4F46E5", "#10B981"],
    xaxis: {
      categories: chartData.map((rev: any) => rev.month),
      labels: {
        style: {
          colors: "#6B7280",
        },
      },
    },
    yaxis: {
      labels: {
        style: {
          colors: "#6B7280",
        },
        formatter: (val: number) => {
          const jt = val / 1_000_000;
          const formatted = jt % 1 === 0 ? jt.toFixed(0) : jt.toFixed(1);
          return `Rp. ${formatted} JT`;
        },
      },
    },
    tooltip: {
      y: {
        formatter: (val: number) =>
          `Rp. ${val.toLocaleString("id-ID", {
            minimumFractionDigits: 0,
          })}`,
      },
    },

    grid: {
      borderColor: "#E5E7EB",
    },
  };

  return (
    <div className="bg-white rounded-2xl shadow p-5 h-full">
      <div className="flex flex-col items-start lg:flex-row lg:items-start gap-x-5">
        <h2 className="text-xl font-semibold mb-4 text-gray-700">Revenue Growth</h2>

        <select
          name="year"
          id="year"
          className="ring-2 ring-gray-400 px-1 py-0.5 rounded-md"
          value={year}
          onChange={(e) => setYear(Number(e.target.value))}
        >
          {years.map((y) => (
            <option key={y} value={y}>
              {y}
            </option>
          ))}
        </select>
      </div>

      <div className="h-full">
        {isLoading && chartData.length === 0 ? (
          <p className="font-semibold text-slate-500">Memuat data ....</p>
        ) : (
          // @ts-ignore
          <Chart key={year} options={options} series={series} type="area" height={450} />
        )}
      </div>
    </div>
  );
}
