import React from "react";
import Chart from "react-apexcharts";
import { ApexOptions } from "apexcharts";
import { useConversionRate } from "../../services/dashboard/use-conversion-rate";
import { useDashboardFilter } from "../../contexts/DashboardFilterContext";
import { EmptyState } from "./EmptyState";

export interface IConversionRate {
  trip_id: number;
  trip_title: string;
  views: number;
  total_booking_paid: number;
  conversion_rate_percentage: number;
}

const TripConversionChart: React.FC = () => {
  const { tripType } = useDashboardFilter();
  const { data, isLoading } = useConversionRate();
  const chartData: IConversionRate[] = data ?? [];

  // const series = [
  //   {
  //     name: "Views",
  //     type: "column",
  //     data: [659, 1164, 756, 3254, 987, 1145, 2243, 5562],
  //   },
  //   {
  //     name: "Total Bookings Paid",
  //     type: "column",
  //     data: [2, 1, 20, 50, 6, 18, 5, 23],
  //   },
  //   {
  //     name: "Conversion Rate (%)",
  //     type: "line",
  //     data: [0.3, 0.09, 12.5, 4.0, 5.04, 6.78, 0.09, 21.0],
  //   },
  // ];

  const series = [
    {
      name: "Views",
      type: "column",
      data: chartData.map((row) => row.views),
    },
    {
      name: "Total Bookings Paid",
      type: "column",
      data: chartData.map((row) => row.total_booking_paid),
    },
    {
      name: "Conversion Rate (%)",
      type: "line",
      data: chartData.map((row) => row.conversion_rate_percentage),
    },
  ];

  const options: ApexOptions = {
    chart: {
      height: 400,
      stacked: false,
      toolbar: { show: false },
    },
    stroke: {
      width: [0, 3, 3],
      curve: "smooth",
    },
    colors: ["#3B82F6", "#10B981", "#FACC15"], // biru, hijau, kuning
    dataLabels: {
      enabled: false,
    },
    xaxis: {
      // categories: [
      //   "Raja Ampat yuk",
      //   "Snorkeling di Peucang",
      //   "Bromo Yuk",
      //   "Situ Gunung",
      //   "Pulau Pramuka",
      //   "Bali nusa penida",
      //   "Pulau seribu",
      //   "Depok",
      // ],
      categories: chartData.map((row) => row.trip_title),
      tickPlacement: "on",
      labels: {
        rotate: -20,
        hideOverlappingLabels: false,
      },
    },
    yaxis: [
      {
        title: {
          text: "Views",
        },
        labels: {
          formatter: (val: number) => Math.round(val).toString(),
        },
      },
      {
        opposite: true,
        title: {
          text: "Total Bookings Paid",
        },
        labels: {
          formatter: (val: number) => Math.round(val).toString(),
        },
      },
    ],
    tooltip: {
      shared: true,
      intersect: false,
      y: {
        formatter: (value: number, { seriesIndex }) => {
          if (seriesIndex === 2) {
            return `${value}%`;
          }
          return value.toString();
        },
      },
    },
    legend: {
      show: true,
      position: "top",
      horizontalAlign: "center",
      floating: false,
      itemMargin: {
        horizontal: 12,
        vertical: 0,
      },
    },
  };

  // Show empty state for Private Trip (no data)
  if (tripType === 'private') {
    return null;
  }


  return (
    <div className="bg-white rounded-2xl shadow p-5 h-full">
      <h2 className="text-xl font-semibold mb-4 text-gray-700">Trip Conversion Rate</h2>

      <div className="h-full">
        {isLoading && chartData.length === 0 ? (
          <p className="font-semibold text-slate-500">Memuat data ....</p>
        ) : (
          <Chart options={options} series={series} height={400} />
        )}
      </div>
    </div>
  );
};

export default TripConversionChart;
