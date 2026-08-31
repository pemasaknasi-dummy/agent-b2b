import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { CalendarIcon, CircleX, Download, Eye, Search, X } from "lucide-react";
import { Link, useNavigate, useSearchParams } from "react-router";
import { useDepartureList } from "../../services/departure/use-departure.list";
import dayjs from "dayjs";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import PageTitle from "../../components/common/PageTitle";
import { DateRange, DayPicker } from "react-day-picker";
import { Fragment, useEffect, useMemo, useState } from "react";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { DepartureList } from "../Departure/type";
import { formatRupiah } from "../../utils/format-rupiah";
import { Dialog, Transition } from "@headlessui/react";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";

export default function ListPayment() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();

  const [dateFilter, setDateFilter] = useState<DateRange | undefined>(undefined);
  const [month, setMonth] = useState<Date>(new Date());
  const startDate = dateFilter?.from ? dateFilter?.from.toLocaleDateString("id-ID") : ""; // dd/mm/yyyy
  const endDate = dateFilter?.to ? dateFilter?.to.toLocaleDateString("id-ID") : "";
  const canCreateBooking = permissions?.includes("booking.create");

  const [tripInputTerm, setTripInputTerm] = useState("");

  const qParam = searchParams.get("q") ?? "";
  // pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);
  // Date
  const startDateParam = searchParams.get("startDate");
  const endDateParam = searchParams.get("endDate");
  const queryParams = useMemo(
    () => ({
      q: qParam,
      startDate: startDateParam,
      endDate: endDateParam,
      pageIndex: pageIndex,
    }),
    [qParam, pageIndex, startDateParam, endDateParam],
  );

  const { getDataTableProps } = useDepartureList(queryParams);

  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();
  const navigate = useNavigate();

  // Export modal state
  const [showExportModal, setShowExportModal] = useState(false);
  const [exportDateRange, setExportDateRange] = useState<DateRange | undefined>(undefined);
  const [exportMonth, setExportMonth] = useState<Date>(new Date());
  const [isExporting, setIsExporting] = useState(false);
  const [exportError, setExportError] = useState("");

  // const handleDayClick = (day: Date | undefined) => {
  //   // Toggle off if the same date is clicked again
  //   if (dateFilter && day?.getTime() === dateFilter.getTime()) {
  //     setDateFilter(null);
  //   }
  // };
  const handleChangeTrip = (e: React.ChangeEvent<HTMLInputElement>) => {
    setTripInputTerm(e.target.value);
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (tripInputTerm.trim()) {
          if (prevQ !== tripInputTerm) {
            params.set("q", tripInputTerm);
            params.set("page", "1");
          }
        } else {
          if (prevQ) {
            params.delete("q");
            params.set("page", "1");
          }
        }

        return params;
      });
    }, 1000); // 1000ms debounce

    return () => clearTimeout(delayDebounce);
  }, [tripInputTerm]);

  useEffect(() => {
    setTripInputTerm(qParam);
  }, []);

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

  const columns = [
    {
      key: "no",
      label: "No.",
      sortable: true,
      render: (_row: any, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "trip.title",
      label: "Destinasi",
      sortable: true,
      render: (row: DepartureList) => (
        <div>
          <strong>{row?.trip?.destinations?.[0]?.title}</strong> - {row?.trip?.title}
        </div>
      ),
    },
    {
      key: "type",
      label: "Jenis Trip",
      sortable: true,
      render: (row: DepartureList) => <div className="capitalize">{row.trip.type}</div>,
    },

    {
      key: "date",
      label: "Tanggal Trip",
      sortable: true,
      render: (row: DepartureList) => <div>{dayjs(row?.date).format("DD-MM-YYYY")}</div>,
    },

    {
      key: "endDate",
      label: "Tanggal Berakhir Trip",
      sortable: true,
      render: (row: DepartureList) => (
        <div>
          {dayjs(row?.date)
            .add(row?.trip?.days - 1, "days")
            .format("DD-MM-YYYY")}
        </div>
      ),
    },
    {
      key: "days",
      label: "Durasi Trip",
      sortable: true,
      render: (row: DepartureList) => <div>{row?.trip?.days} hari</div>,
    },
    {
      key: "totalPayment",
      label: "Total Pembayaran",
      sortable: true,
      render: (row: DepartureList) => <div>{formatRupiah(row?.totalPayment)}</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: DepartureList) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/finance/${row?.id}`)} variant="black">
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

  const handleExportClick = () => {
    setShowExportModal(true);
    setExportError("");
  };

  const handleExport = async () => {
    if (!exportDateRange?.from || !exportDateRange?.to) {
      setExportError("Silakan pilih range tanggal terlebih dahulu");
      return;
    }

    setIsExporting(true);
    setExportError("");

    try {
      const startDate = dayjs(exportDateRange.from).format("YYYY-MM-DD");
      const endDate = dayjs(exportDateRange.to).format("YYYY-MM-DD");

      const response = await fetch(`${API_URL}/exports/trip-dates?startDate=${startDate}&endDate=${endDate}`, {
        headers: {
          Authorization: `Bearer ${getSession()}`,
        },
      });

      if (!response.ok) {
        const errorData = await response.json();
        throw new Error(errorData.error || "Gagal mengekspor laporan");
      }

      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);

      const link = document.createElement("a");
      link.href = url;
      link.download = `Laporan_Transaksi_${startDate}_${endDate}.xlsx`;
      document.body.appendChild(link);
      link.click();

      document.body.removeChild(link);
      window.URL.revokeObjectURL(url);

      setShowExportModal(false);
      setExportDateRange(undefined);
    } catch (error: any) {
      console.error("Export error:", error);
      setExportError(error.message || "Gagal mengekspor laporan");
    } finally {
      setIsExporting(false);
    }
  };

  return (
    <>
      <PageBreadcrumb pageTitle="Daftar Transaksi" showTitle={false} />
      <div className="bg-white p-4 rounded-lg">
        <PageMeta title="Finance - Travel Buddies Admin Panel" description="Manage our Finance here" />

        <PageTitle
          pageTitle="Daftar Transaksi"
          rightSlot={
            <div className="hidden sm:flex items-end gap-4">
              <div className="flex-none">
                <Button onClick={handleExportClick} variant="black" className="flex items-center gap-2">
                  <Download width={18} height={18} />
                  Export Laporan
                </Button>
              </div>
              <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
                <Search className="text-[#9A9A9A]" />
                <input type="text" value={tripInputTerm} placeholder="Cari berdasarkan destinasi atau crew" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeTrip} />
              </div>
              <div className="flex flex-col gap-2">
                <label className="text-[14px] font-medium">Tanggal Trip</label>
                <Popover>
                  <div className="relative">
                    <PopoverTrigger asChild>
                      <div className="bg-gray-50 w-[280px] flex items-center gap-2 rounded-[8px] p-3 text-[14px] border border-gray-200">
                        <CalendarIcon className="text-gray-200" />
                        <span className={`${dateFilter ? "text-black" : "text-[#9A9A9A]"}`}>{dateFilter ? `${startDate} - ${endDate}` : "dd/mm/yyyy - dd-mm-yyyy"}</span>
                      </div>
                    </PopoverTrigger>

                    <button onClick={deleteFilterDate} className="absolute top-1/2 -translate-y-1/2 right-3">
                      <CircleX size={20} className="hover:text-red-500 transition-colors duration-300 z-1" />
                    </button>
                  </div>
                  <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50">
                    <DayPicker
                      captionLayout="dropdown"
                      mode="range"
                      fromYear={2025}
                      toYear={2030}
                      selected={dateFilter}
                      month={month}
                      onMonthChange={setMonth}
                      onSelect={(range) => {
                        setDateFilter(range);

                        setSearchParams((prev) => {
                          const params = new URLSearchParams(prev);

                          if (range?.from && range?.to) {
                            params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
                            params.set("endDate", dayjs(range.to).format("YYYY-MM-DD"));
                            params.set("page", "1"); // reset ke page 1 saat filter berubah
                          } else {
                            params.delete("startDate");
                            params.delete("endDate");
                          }

                          return params;
                        });

                        if (range?.from) setMonth(range.from);
                      }}
                    />
                  </PopoverContent>
                </Popover>
              </div>
            </div>
          }
        />

        <div className="sm:hidden bg-white pb-5">
          <div className="flex flex-col items-center w-full gap-4">
            {/* Export Button - Full width */}
            <div className="w-full">
              <Button onClick={handleExportClick} variant="black" className="w-full flex items-center justify-center gap-2 py-3">
                <Download width={18} height={18} />
                Export Laporan
              </Button>
            </div>

            {/* Search Input - Full width dengan icon yang proporsional */}
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A] w-5 h-5 flex-shrink-0" />
              <input type="text" value={tripInputTerm} placeholder="Cari berdasarkan destinasi atau crew" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] w-full bg-transparent" onChange={handleChangeTrip} />
            </div>

            {/* Date Filter - Full width dengan popover yang responsif */}
            <div className="flex flex-col w-full gap-2">
              <label className="text-[14px] font-medium text-left">Tanggal Trip</label>
              <Popover>
                <div className="relative w-full">
                  <PopoverTrigger asChild>
                    <div className="bg-gray-50 w-full flex items-center gap-2 rounded-[8px] p-3 text-[14px] border border-gray-200 cursor-pointer">
                      <CalendarIcon className="text-gray-200 w-5 h-5 flex-shrink-0" />
                      <span className={`truncate flex-1 text-left ${dateFilter ? "text-black" : "text-[#9A9A9A]"}`}>{dateFilter ? `${startDate} - ${endDate}` : "dd/mm/yyyy - dd-mm-yyyy"}</span>
                    </div>
                  </PopoverTrigger>

                  {/* Clear Date Button */}
                  <button onClick={deleteFilterDate} className="absolute top-1/2 -translate-y-1/2 right-3 p-1 hover:bg-gray-200 rounded-full transition-colors">
                    <CircleX size={18} className="hover:text-red-500 transition-colors duration-300" />
                  </button>
                </div>

                {/* Popover Content - Responsif untuk mobile */}
                <PopoverContent align="center" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50 w-[calc(100vw-32px)] sm:w-auto max-w-[350px]">
                  <DayPicker
                    captionLayout="dropdown"
                    mode="range"
                    fromYear={2025}
                    toYear={2030}
                    selected={dateFilter}
                    month={month}
                    onMonthChange={setMonth}
                    onSelect={(range) => {
                      setDateFilter(range);

                      setSearchParams((prev) => {
                        const params = new URLSearchParams(prev);

                        if (range?.from && range?.to) {
                          params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
                          params.set("endDate", dayjs(range.to).format("YYYY-MM-DD"));
                          params.set("page", "1"); // reset ke page 1 saat filter berubah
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
          </div>
        </div>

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
          />
        </div>
      </div>

      <Transition appear show={showExportModal} as={Fragment}>
        <Dialog as="div" className="relative z-50" onClose={() => setShowExportModal(false)}>
          <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
            <div className="fixed inset-0 bg-black/25" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4">
              <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
                <Dialog.Panel className="w-full max-w-md transform rounded-2xl bg-white p-6 shadow-xl transition-all">
                  <div className="flex items-center justify-between mb-4">
                    <Dialog.Title className="text-lg font-semibold">Export Laporan Transaksi</Dialog.Title>
                    <button onClick={() => setShowExportModal(false)} className="text-gray-400 hover:text-gray-600">
                      <X size={20} />
                    </button>
                  </div>

                  <div className="space-y-4">
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-2">Pilih Range Tanggal Trip</label>
                      <Popover>
                        <PopoverTrigger asChild>
                          <div className="bg-gray-50 w-full flex items-center gap-2 rounded-lg p-3 text-sm border border-gray-200 cursor-pointer hover:bg-gray-100">
                            <CalendarIcon className="text-gray-400" size={18} />
                            <span className={exportDateRange ? "text-black" : "text-gray-400"}>{exportDateRange?.from && exportDateRange?.to ? `${exportDateRange.from.toLocaleDateString("id-ID")} - ${exportDateRange.to.toLocaleDateString("id-ID")}` : "Pilih tanggal..."}</span>
                          </div>
                        </PopoverTrigger>
                        <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50">
                          <DayPicker captionLayout="dropdown" mode="range" fromYear={2024} toYear={2030} selected={exportDateRange} month={exportMonth} onMonthChange={setExportMonth} onSelect={setExportDateRange} />
                        </PopoverContent>
                      </Popover>
                    </div>

                    {exportError && <div className="bg-red-50 border border-red-200 rounded-lg p-3 text-sm text-red-600">{exportError}</div>}

                    <div className="flex gap-3 mt-6">
                      <Button
                        onClick={() => {
                          setShowExportModal(false);
                          setExportDateRange(undefined);
                          setExportError("");
                        }}
                        variant="outline"
                        className="flex-1"
                        disabled={isExporting}
                      >
                        Batal
                      </Button>
                      <Button onClick={handleExport} variant="black" className="flex-1 flex items-center justify-center gap-2" disabled={isExporting}>
                        {isExporting ? (
                          <>
                            <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white" />
                            Mengekspor...
                          </>
                        ) : (
                          <>
                            <Download size={18} />
                            Export
                          </>
                        )}
                      </Button>
                    </div>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>
    </>
  );
}
