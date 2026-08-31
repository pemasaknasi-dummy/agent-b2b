import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { CalendarIcon, Eye, Search, ChevronDown, Check, CircleX, Info } from "lucide-react";
import { Link, useNavigate, useSearchParams } from "react-router";
import { useDepartureList } from "../../services/departure/use-departure.list";
import dayjs from "dayjs";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import PageTitle from "../../components/common/PageTitle";
import { DateRange, DayPicker } from "react-day-picker";
import { useEffect, useMemo, useState } from "react";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { DepartureList } from "./type";

const statusOptions = [
  { value: "", label: "Semua", color: "gray" },
  { value: "pending", label: "Menunggu", color: "yellow" },
  { value: "full", label: "Penuh", color: "blue" },
  { value: "depart", label: "Berangkat", color: "green" },
  { value: "done", label: "Selesai", color: "gray" },
  { value: "cancel", label: "Batal", color: "red" },
  { value: "refund", label: "Refund", color: "orange" },
];

const getColorClasses = (color: string, isSelected = false) => {
  const colors = {
    gray: {
      badge: "bg-gray-100 text-gray-700 dark:bg-gray-800 dark:text-gray-300",
      hover: "hover:bg-gray-50 dark:hover:bg-gray-800",
      selected: "bg-gray-100 dark:bg-gray-800",
    },
    yellow: {
      badge: "bg-yellow-100 text-yellow-700 dark:bg-yellow-500/20 dark:text-yellow-400",
      hover: "hover:bg-yellow-50 dark:hover:bg-yellow-500/10",
      selected: "bg-yellow-50 dark:bg-yellow-500/10",
    },
    blue: {
      badge: "bg-blue-100 text-blue-700 dark:bg-blue-500/20 dark:text-blue-400",
      hover: "hover:bg-blue-50 dark:hover:bg-blue-500/10",
      selected: "bg-blue-50 dark:bg-blue-500/10",
    },
    green: {
      badge: "bg-green-100 text-green-700 dark:bg-green-500/20 dark:text-green-400",
      hover: "hover:bg-green-50 dark:hover:bg-green-500/10",
      selected: "bg-green-50 dark:bg-green-500/10",
    },
    red: {
      badge: "bg-red-100 text-red-700 dark:bg-red-500/20 dark:text-red-400",
      hover: "hover:bg-red-50 dark:hover:bg-red-500/10",
      selected: "bg-red-50 dark:bg-red-500/10",
    },
    orange: {
      badge: "bg-orange-100 text-orange-700 dark:bg-orange-500/20 dark:text-orange-400",
      hover: "hover:bg-orange-50 dark:hover:bg-orange-500/10",
      selected: "bg-orange-50 dark:bg-orange-500/10",
    },
  };

  // @ts-ignore
  return isSelected ? colors[color].selected : colors[color];
};

export default function ListDeparture() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  const navigate = useNavigate();

  // DATE STATE
  const [dateFilter, setDateFilter] = useState<DateRange | undefined>(undefined);
  const [month, setMonth] = useState<Date>(new Date());

  const startDate = dateFilter?.from ? dateFilter?.from.toLocaleDateString("id-ID") : ""; // dd/mm/yyyy
  const endDate = dateFilter?.to ? dateFilter?.to.toLocaleDateString("id-ID") : "";
  const canCreateBooking = permissions?.includes("booking.create");

  // pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);

  // filter
  const [tripInputTerm, setTripInputTerm] = useState("");
  const startDateParam = searchParams.get("startDate");
  const endDateParam = searchParams.get("endDate");
  const qParam = searchParams.get("q") ?? "";
  const statusParam = searchParams.get("status") ?? undefined;
  const defaultStatus = statusOptions.find((s) => s.value === statusParam) ?? statusOptions[0];

  // STATUS STATE
  const [isOpen, setIsOpen] = useState(false);
  const [selectedStatus, setSelectedStatus] = useState(defaultStatus);
  const sortByParam = searchParams.get("sortBy") ?? "";
  const sortOrderParam = searchParams.get("sortOrder") ?? "";

  const queryParams = useMemo(
    () => ({
      q: qParam,
      status: statusParam,
      startDate: startDateParam,
      endDate: endDateParam,
      sortBy: sortByParam,
      sortOrder: sortOrderParam,
      pageIndex,
    }),
    [qParam, statusParam, startDateParam, endDateParam, pageIndex, sortByParam, sortOrderParam],
  );

  const { getDataTableProps } = useDepartureList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  // Check if there are trips departing in exactly 2 days
  const getTargetDate = () => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const targetDate = new Date(today);
    targetDate.setDate(today.getDate() + 2);
    return targetDate;
  };

  const isUrgentTrip = (tripDate: string, status: string) => {
    const target = getTargetDate();
    const trip = new Date(tripDate);
    trip.setHours(0, 0, 0, 0);
    return trip.getTime() === target.getTime() && status === "pending";
  };

  const urgentTrips = data?.filter((item: DepartureList) => isUrgentTrip(item.date, item.status)) || [];
  const hasUrgentTrips = urgentTrips.length > 0;

  const handleSelectStatus = (option: { value: string; label: string; color: string }) => {
    setSelectedStatus(option);
    setIsOpen(false);

    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);

      if (option.value) {
        params.set("status", option.value);
      } else {
        params.delete("status");
      }

      params.set("page", "1");
      return params;
    });
  };

  useEffect(() => {
    const statusFromUrl = searchParams.get("status");
    const matchedStatus = statusOptions.find((s) => s.value === statusFromUrl) ?? statusOptions[0];

    setSelectedStatus(matchedStatus);
  }, [searchParams]);

  const handlePaginationChange = (updater: any) => {
    const next = typeof updater === "function" ? updater(pagination) : updater;

    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      const currentPage = Number(params.get("page") ?? 1);

      if (currentPage !== next.pageIndex + 1) {
        params.set("page", String(next.pageIndex + 1));
      }

      return params;
    });

    onPaginationChange(next);
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (tripInputTerm.trim()) {
          if (prevQ !== tripInputTerm) {
            params.set("q", tripInputTerm);
            params.set("page", "1"); // reset hanya jika q berubah
          }
        } else {
          if (prevQ) {
            params.delete("q");
            params.set("page", "1");
          }
        }

        return params;
      });
    }, 1000);

    return () => clearTimeout(delayDebounce);
  }, [tripInputTerm]);

  // HANDLE CALENDAR MONTH
  useEffect(() => {
    if (startDateParam && endDateParam) {
      setDateFilter({
        from: new Date(startDateParam),
        to: new Date(endDateParam),
      });
      setMonth(new Date(startDateParam));
    }
  }, []);

  useEffect(() => {
    setTripInputTerm(qParam);
  }, []);

  const deleteFilterDate = () => {
    setDateFilter(undefined);

    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      params.delete("startDate");
      params.delete("endDate");
      params.set("page", "1");
      return params;
    });
  };

  const handleChangeTrip = (e: React.ChangeEvent<HTMLInputElement>) => {
    setTripInputTerm(e.target.value);
  };

  useEffect(() => {
    const urlPage = Number(searchParams.get("page") ?? 1);
    const nextPageIndex = Math.max(urlPage - 1, 0);

    if (pagination.pageIndex !== nextPageIndex) {
      onPaginationChange({
        ...pagination,
        pageIndex: nextPageIndex,
      });
    }
  }, [searchParams]);

  useEffect(() => {
    if (startDateParam && endDateParam) {
      setDateFilter({
        from: new Date(startDateParam),
        to: new Date(endDateParam),
      });
      setMonth(new Date(startDateParam));
    }
  }, []);

  const handleSortChange = (sort: { key: string; direction: "asc" | "desc" | null }) => {
    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);

      if (sort.direction) {
        params.set("sortBy", sort.key);
        params.set("sortOrder", sort.direction);
      } else {
        params.delete("sortBy");
        params.delete("sortOrder");
      }

      params.set("page", "1"); // reset to page 1 when sorting changes
      return params;
    });
  };

  const columns = [
    {
      key: "no",
      label: "No.",
      // sortable: true,
      render: (_row: any, rowIndex: number) => {
        return <span>{pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "type",
      label: "Jenis Trip",
      // sortable: true,
      render: (row: DepartureList) => <div className="capitalize">{row.trip.type}</div>,
    },
    {
      key: "trip.title",
      label: "Destinasi",
      sortable: true,
      render: (row: DepartureList) => <div>{row?.trip?.title}</div>,
    },
    {
      key: "trip.days",
      label: "Jumlah Hari",
      sortable: true,
      render: (row: DepartureList) => <div>{row?.trip?.days} hari</div>,
    },
    {
      key: "date",
      label: "Tanggal Trip",
      sortable: true,
      render: (row: DepartureList) => <div>{dayjs(row?.date).format("DD-MM-YYYY")}</div>,
    },
    {
      key: "crews",
      label: "Nama Crew",
      // sortable: true,
      render: (row: DepartureList) => (
        <div className="flex items-center gap-2">
          {row?.crews?.length > 0 && <div className={`w-2 h-8 rounded-full ${row?.crews[0]?.type?.id === "Internal" ? "bg-[#00B2FF]" : "bg-black"}`}></div>}
          {row?.crews?.length > 0 ? (row?.crews?.length > 1 ? `${row?.crews[0]?.name} ...` : row?.crews[0]?.name) : "-"}
        </div>
      ),
    },
    {
      key: "booked",
      label: "Kuota",
      // sortable: true,
      render: (row: DepartureList) => (
        <div>
          {row?.booked}/{row?.quota}
        </div>
      ),
    },
    {
      key: "status",
      label: "Status",
      sortable: true,
      render: (row: DepartureList) => {
        const renderStatus = () => {
          switch (row?.status) {
            case "depart":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#15D77C]" /> Berangkat
                </div>
              );
            case "full":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#23b3f1]" /> Penuh
                </div>
              );
            case "pending":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#D7BD15]" /> Menunggu
                </div>
              );
            case "cancel":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#FF3D00]" /> Batal
                </div>
              );
            case "reschedule":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#057CAF]" /> Reschedule
                </div>
              );

            case "refund":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#9EA2AE]" /> Refund
                </div>
              );
            case "done":
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#9EA2AE]" /> Selesai
                </div>
              );

            default:
              return (
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 rounded-full bg-[#D7BD15]" /> Menunggu
                </div>
              );
          }
        };
        return <div>{renderStatus()}</div>;
      },
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: DepartureList) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/departure/${row?.id}`)} variant="black">
            <Eye width={15} height={15} /> Lihat
          </Button>
          {/* <Button variant="outline">
            <Trash width={15} height={15} color="red" />
            Hapus
          </Button> */}
        </div>
      ),
    },
  ];

  return (
    <>
      <PageBreadcrumb pageTitle="Daftar Keberangkatan" showTitle={false} />
      <div className="bg-white p-4 rounded-lg">
        <PageMeta title="Departure - Travel Buddies Admin Panel" description="Manage our departure here" />

        <PageTitle pageTitle="Daftar Keberangkatan" />
        <div className="mb-5">
          <div className="flex flex-col sm:flex-row items-stretch sm:items-end gap-4 w-full">
            {/* Q FILTER */}
            <div className="flex flex-col gap-2 w-full sm:w-auto flex-1">
              <label className="text-[14px] font-medium">Search</label>
              <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-2.5 sm:py-3 px-3 sm:px-4">
                <Search className="text-[#9A9A9A] w-4 h-4 sm:w-5 sm:h-5 flex-shrink-0" />
                <input type="text" value={tripInputTerm} placeholder="destinasi atau crew" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] w-full bg-transparent" onChange={handleChangeTrip} />
              </div>
            </div>

            {/* DATE FILTER */}
            <div className="flex flex-col gap-2 w-full sm:w-auto">
              <label className="text-[14px] font-medium">Tanggal Trip</label>
              <Popover>
                <div className="relative w-full sm:w-[280px]">
                  <PopoverTrigger asChild>
                    <div className="bg-gray-50 w-full cursor-pointer flex items-center gap-2 rounded-[8px] p-2.5 sm:p-3 text-[14px] border border-gray-200">
                      <CalendarIcon className="text-gray-200 w-4 h-4 sm:w-5 sm:h-5 flex-shrink-0" />
                      <span className={`truncate flex-1 ${dateFilter ? "text-black" : "text-[#9A9A9A]"}`}>{dateFilter ? `${startDate} - ${endDate}` : "dd/mm/yyyy - dd-mm-yyyy"}</span>
                    </div>
                  </PopoverTrigger>
                  <button onClick={deleteFilterDate} className="absolute top-1/2 -translate-y-1/2 right-2 sm:right-3 p-1 hover:bg-gray-100 rounded-full transition-colors">
                    <CircleX size={18} className="sm:w-5 sm:h-5 hover:text-red-500 transition-colors duration-300" />
                  </button>
                </div>
                <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50 w-[calc(100vw-32px)] sm:w-auto max-w-[350px] sm:max-w-none">
                  <DayPicker
                    mode="range"
                    fromYear={2025}
                    toYear={2030}
                    captionLayout="dropdown"
                    month={month}
                    onMonthChange={setMonth}
                    selected={dateFilter}
                    onSelect={(range) => {
                      setDateFilter(range);

                      setSearchParams((prev) => {
                        const params = new URLSearchParams(prev);

                        if (range?.from && range?.to) {
                          params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
                          params.set("endDate", dayjs(range.to).format("YYYY-MM-DD"));
                          params.set("page", "1");
                        } else {
                          params.delete("startDate");
                          params.delete("endDate");
                        }

                        return params;
                      });

                      if (range?.from) setMonth(range.from);
                    }}
                    className="w-full"
                  />
                </PopoverContent>
              </Popover>
            </div>

            {/* STATUS FILTER */}
            <div className="flex flex-col w-full sm:w-auto">
              <label htmlFor="status" className="mb-1 text-[14px] font-semibold text-gray-900 dark:text-white">
                Status
              </label>

              <div className="relative w-full sm:w-56">
                {/* Select Button */}
                <button type="button" onClick={() => setIsOpen(!isOpen)} className="w-full px-3 sm:px-4 py-2.5 sm:py-3 bg-white dark:bg-gray-800 border border-gray-300 dark:border-gray-700 rounded-lg shadow-sm hover:border-gray-400 dark:hover:border-gray-600 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all duration-200">
                  <div className="flex items-center justify-between">
                    <span className={`inline-flex items-center gap-2 px-2.5 sm:px-3 rounded-md text-xs sm:text-sm font-medium ${getColorClasses(selectedStatus.color).badge}`}>
                      <span className={`w-2 h-2 rounded-full flex-shrink-0 ${selectedStatus.color === "gray" ? "bg-gray-400" : selectedStatus.color === "yellow" ? "bg-yellow-500" : selectedStatus.color === "blue" ? "bg-blue-500" : selectedStatus.color === "green" ? "bg-green-500" : selectedStatus.color === "red" ? "bg-red-500" : "bg-orange-500"}`}></span>
                      <span className="truncate">{selectedStatus.label}</span>
                    </span>
                    <ChevronDown className={`w-4 h-4 sm:w-5 sm:h-5 text-gray-500 dark:text-gray-400 transition-transform duration-200 flex-shrink-0 ${isOpen ? "rotate-180" : ""}`} />
                  </div>
                </button>

                {/* Dropdown Menu */}
                {isOpen && (
                  <>
                    {/* Backdrop */}
                    <div className="fixed inset-0 z-10" onClick={() => setIsOpen(false)}></div>

                    {/* Menu */}
                    <div className="absolute z-20 w-full mt-2 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg shadow-lg overflow-hidden">
                      {statusOptions.map((option) => (
                        <button key={option.value} type="button" onClick={() => handleSelectStatus(option)} className={`w-full px-3 sm:px-4 py-2.5 sm:py-3 flex items-center justify-between transition-colors duration-150 ${selectedStatus.value === option.value ? getColorClasses(option.color, true) : `${getColorClasses(option.color).hover} text-gray-700 dark:text-gray-300`}`}>
                          <span className="flex items-center gap-2 sm:gap-3">
                            <span className={`w-2.5 h-2.5 rounded-full flex-shrink-0 ${option.color === "gray" ? "bg-gray-400" : option.color === "yellow" ? "bg-yellow-500" : option.color === "blue" ? "bg-blue-500" : option.color === "green" ? "bg-green-500" : option.color === "red" ? "bg-red-500" : "bg-orange-500"}`}></span>
                            <span className="font-medium text-sm sm:text-base">{option.label}</span>
                          </span>
                          {selectedStatus.value === option.value && <Check className="w-4 h-4 sm:w-5 sm:h-5 text-current flex-shrink-0" />}
                        </button>
                      ))}
                    </div>
                  </>
                )}
              </div>
            </div>

            {/* BUTTON KEBERANGKATAN */}
            {canCreateBooking && (
              <Link to="new" className="w-full sm:w-auto mt-2 sm:mt-0">
                <Button variant="outline-blue" className={`w-full sm:w-56 justify-center`} disabled={!canCreateBooking} startIcon={<img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4 sm:w-5 sm:h-5" />}>
                  Keberangkatan
                </Button>
              </Link>
            )}
          </div>
        </div>
        {/* URGENT ALERT BANNER */}
        {hasUrgentTrips && (
          <div className="bg-[#E42A41] rounded-t-lg p-5 shadow-lg">
            <div className="flex items-start gap-3 mb-1">
              <h3 className="text-white font-bold text-lg uppercase tracking-wide">URGENT – ACTION REQUIRED</h3>
            </div>
            <p className="text-white text-sm mb-3 leading-relaxed">
              Beberapa trip sudah sangat dekat dengan tanggal keberangkatan dan <span className="font-semibold">WAJIB</span> segera di-handle untuk menghindari kendala operasional di hari H.
            </p>
            <div className="bg-[#FFF6BC] p-2 rounded-md">
              <div className="flex items-center gap-2">
                <div className="bg-red-500/10 rounded-lg p-2">
                  <Info className="text-red-500" />
                </div>
                <p className="text-red-500 text-sm font-medium">Keterlambatan penanganan berpotensi berdampak langsung ke pengalaman peserta dan reputasi perusahaan.</p>
              </div>
            </div>
          </div>
        )}
        <div className="space-y-6">
          <GlobalTable
            columns={columns}
            data={data}
            rowKey={(row) => row.id}
            pagination={{
              pageIndex: pageIndex,
              pageSize: pagination.pageSize,
              total: total,
              pageCount: pageCount,
              onPaginationChange: handlePaginationChange,
            }}
            onSortChange={handleSortChange}
            rowClassName={(row) => {
              if (isUrgentTrip(row.date, row.status)) {
                const urgentIndex = urgentTrips.findIndex((trip: { id: number }) => trip.id === row.id);
                const isLastUrgent = urgentIndex === urgentTrips.length - 1;
                return `border-l-2 border-r-2 border-red-500 ${isLastUrgent ? "border-b-2" : "border-b-0"}`;
              }
              return "";
            }}
            headerRowClassName={hasUrgentTrips ? "border-l-2 border-r-2 border-red-500" : ""}
          />
        </div>
      </div>
    </>
  );
}
