import Chart from "react-apexcharts";
import { useTripStatus } from "../../services/dashboard/use-trip-status";

export default function TripStatus() {
  const { data: tripStatus, isLoading } = useTripStatus();
  // siapkan data series
  const series = tripStatus ? [tripStatus.success || 0, tripStatus.cancel || 0] : [0, 0];

  const data = {
    series,
    options: {
      chart: {
        type: "donut",
        foreColor: "#ffffff",
      },
      labels: ["Success", "Cancel"],
      colors: ["#22c55e", "#ef4444"],
      legend: {
        position: "bottom",
        fontSize: "24px",
        labels: {
          colors: "#000000",
        },
      },
      dataLabels: {
        enabled: true,
        style: {
          fontWeight: "bold",
          colors: ["#ffffff"],
        },
        background: {
          enabled: false,
        },
        dropShadow: {
          enabled: false,
        },
      },
      plotOptions: {
        pie: {
          donut: {
            size: "50%",
            labels: {
              show: true,
              name: {
                color: "#000000",
              },
              value: {
                color: "#000000",
                fontWeight: "bold",
              },
              total: {
                show: true,
                label: "Total",
                color: "#000000",
                fontWeight: "bold",
                formatter: () => (tripStatus?.success || 0) + (tripStatus?.cancel || 0),
              },
            },
          },
        },
      },
      tooltip: {
        theme: "light",
      },
    },
  };

  return (
    <div className="bg-white rounded-2xl p-4 w-full shadow h-full">
      <h2 className="text-lg font-semibold mb-4 text-gray-800">Trip Status Overview</h2>

      {isLoading ? <p>Memuat data ....</p> : <Chart options={data.options} series={data.series} type="donut" height={"auto"} />}
    </div>
  );
}
