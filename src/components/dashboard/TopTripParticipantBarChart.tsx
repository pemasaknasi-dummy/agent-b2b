import Chart from "react-apexcharts";
import { Select } from "../form-input/dropdown";
import { useForm } from "react-hook-form";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { DateRange, DayPicker } from "react-day-picker";
import { CalendarIcon } from "lucide-react";
import { useState, useMemo } from "react";
import "react-day-picker/dist/style.css";
import { useTripTopParticipant } from "../../services/dashboard/use-triptopparticipant";

export default function TopTripParticipantBarChart() {
  const { control } = useForm();
  const [dateFilter, setDateFilter] = useState<DateRange | undefined>(undefined);
  const startDate = dateFilter?.from ? dateFilter.from.toLocaleDateString("en-CA") : undefined;
  const endDate = dateFilter?.to ? dateFilter.to.toLocaleDateString("en-CA") : undefined;
  const selectedRange = useMemo(
    () => ({
      from: dateFilter?.from ?? undefined,
      to: dateFilter?.to ?? undefined,
    }),
    [dateFilter]
  );
  const [sorted, setSorted] = useState("head");
  const { data, isLoading } = useTripTopParticipant({ startDate: startDate, endDate: endDate });


  const sortedData = sorted === "head" ? data.slice(0, 5) : [...data].reverse().slice(0, 5);

  const chartData = {
  series: [
    {
      name: "Jumlah Peserta",
      data: sortedData.map((item) => item.total),
    },
  ],
  options: {
    chart: {
      type: "bar",
      toolbar: { show: false },
      width: "100%", 
      height: "100%",
    },

    plotOptions: {
      bar: {
        borderRadius: 8,
        horizontal: true,
        distributed: true,
      },
    },

    colors: ["#2563eb", "#3b82f6", "#60a5fa", "#93c5fd", "#bfdbfe"],

    dataLabels: {
      enabled: true,
      style: {
        colors: ["#fff"],
        fontWeight: 600,
        fontSize: "32px",
      },
    },

    xaxis: {
      categories: sortedData.map((item) => item.tripName),
      labels: {
        style: { fontSize: "14px" },
      },
    },

    tooltip: {
      y: { formatter: (val) => `${val} peserta` },
    },
    responsive: [
      {
        breakpoint: 1280,
        options: {
          plotOptions: {
            bar: {
              borderRadius: 6,
            },
          },
          dataLabels: {
            style: { fontSize: "20px" },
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
        },
      },
      {
        breakpoint: 480, 
        options: {
          xaxis: {
            labels: { style: { fontSize: "10px" } },
          },
          plotOptions: {
            bar: { borderRadius: 4 },
          },
        },
      },
    ],
  },
};


  return (
    <div className="bg-white p-4 rounded-2xl shadow space-y-3 h-[500px]">
      <h1 className="text-xl font-semibold">Trip dengan peserta terbanyak</h1>
      <div className="flex -mb-3 gap-x-2 h-[43px]">
        {/* Sorted */}
        <div className="w-1/2 [&_*]:cursor-pointer">
          <Select
            name="sort"
            placeholder="5 Teratas"
            control={control}
            value={{ id: "5 Teratas", label: "5 Teratas" }}
            options={[
              { id: "5 Teratas", label: "5 Teratas" },
              { id: "5 Terbawah", label: "5 Terbawah" },
            ]}
            onChangeExtra={(value) => {
              setSorted(value?.id === "5 Teratas" ? "head" : "tail");
            }}
          />
        </div>
        {/* Periode */}
        <Popover>
          <PopoverTrigger asChild>
            <div className="bg-gray-50 w-1/2 flex items-center gap-2 rounded-[8px] p-3 text-[14px] border border-gray-200 cursor-pointer">
              <CalendarIcon className="text-gray-200" />
              <span className={`${dateFilter ? "text-black" : "text-[#9A9A9A]"}`}>{dateFilter ? `${startDate} - ${endDate}` : "Pilih Periode"}</span>
            </div>
          </PopoverTrigger>
          <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-[999]">
            <DayPicker captionLayout="dropdown" mode="range" selected={selectedRange} onSelect={setDateFilter} />
          </PopoverContent>
        </Popover>
      </div>

      <div className="h-[400px]">
        {isLoading ? (
          <p className="font-semibold text-slate-500 mt-10">Memuat Data ....</p>
        ) : (
          <Chart options={chartData.options} series={chartData.series} type="bar" height={"100%"} />
        )}
      </div>
    </div>
  );
}
