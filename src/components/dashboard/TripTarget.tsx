import Chart from "react-apexcharts";
import { useTripTarget } from "../../services/dashboard/use-trip-target";

export default function TripTarget() {
  const { data, isLoading } = useTripTarget();

  function formatDate(dateStr: Date | string) {
    return new Date(dateStr).toLocaleDateString("en-US", {
      month: "short", // Dec
      day: "numeric", // 12
      year: "2-digit",
    });
  }

  // Convert into Apex format with goals
    const seriesData = data.map((item: any) => ({
    x: `${item.trip_name} — ${formatDate(item.date)}`,
    y: item.slots,
    goals: [
      {
        name: "Expected",
        value: item.quota,
        strokeColor: "#FF1744",
      },
    ],
  }));

 const chartData = {
  series: [{ name: "Actual", data: seriesData }],
  options: {
    chart: {
      type: "bar",
      height: "100%", 
      toolbar: { show: false },
    },

    plotOptions: {
      bar: {
        horizontal: true,
        borderRadius: 8,
        barHeight: "60%",
      },
    },

    colors: ["#2878f7"],

    dataLabels: { enabled: true },

    xaxis: {
      title: { text: "Target" },
    },

    legend: {
      position: "top",
    },

    responsive: [
      {
        breakpoint: 1024,
        options: {
          dataLabels: {
            style: { fontSize: "12px" },
          },
        },
      },
      {
        breakpoint: 768, 
        options: {
          plotOptions: {
            bar: {
              horizontal: false, 
            },
          },
          dataLabels: {
            enabled: false,
          },
          xaxis: {
            title: { text: "" },
          },
        },
      },
      {
        breakpoint: 480, 
        options: {
          plotOptions: {
            bar: {
              borderRadius: 4,
              horizontal: false,
            },
          },
          legend: { show: false },
          dataLabels: { enabled: false },
        },
      },
    ],
  },
};


  return (
    <div className="bg-white rounded-2xl shadow p-4 w-full">
      <h2 className="text-lg font-semibold mb-4 text-gray-800">Trip Target</h2>
      {isLoading ? (
        <p className="font-semibold text-slate-500">Memuat data .... </p>
      ) : (
        <Chart options={chartData.options} series={chartData.series} type="bar" height={400} />
      )}
    </div>
  );
}