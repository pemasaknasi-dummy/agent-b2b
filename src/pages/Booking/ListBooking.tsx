import { Search, ChevronDown, Calendar, Users, Eye, CreditCard, CalendarIcon, CircleX } from "lucide-react";
import PageMeta from "../../components/common/PageMeta";
import { useBookingAgentSubmissions } from "../../services/bookings/use-booking-agent-submissions";
import { BookingAgentSubmission } from "./type-submission";
import dayjs from "dayjs";
import { useEffect, useMemo, useState } from "react";
import { Link, useSearchParams } from "react-router";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@radix-ui/react-popover";
import { DateRange, DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";

const STATUS_OPTIONS = [
  { label: "Semua Pembayaran", value: "all" },
  { label: "Pending", value: "pending" },
  { label: "Paid", value: "paid" },
  { label: "Expired", value: "expired" },
];

const PAYMENT_SCHEME_OPTIONS = [
  { label: "Semua", value: "all" },
  { label: "Full", value: "full" },
  { label: "DP", value: "dp" },
];

function getTripStatusBadge(status?: string | null) {
  if (!status) {
    return (
      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-500">
        -
      </span>
    );
  }
  switch (status.toLowerCase()) {
    case "pending":
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-yellow-100 text-yellow-800">
          Menunggu
        </span>
      );
    case "full":
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-primary-100 text-primary-800">
          Penuh
        </span>
      );
    case "depart":
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-green-100 text-green-800">
          Berangkat
        </span>
      );
    case "done":
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-800">
          Selesai
        </span>
      );
    case "cancel":
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-red-100 text-red-800">
          Batal
        </span>
      );
    case "refund":
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-orange-100 text-orange-800">
          Refund
        </span>
      );
    default:
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-600">
          {status}
        </span>
      );
  }
}

function getPaidTotal(row: BookingAgentSubmission) {
  if (!row.payload?.payments || row.payload.payments.length === 0) {
    return row.status === "paid" ? (row.payload?.totalPrice ?? 0) : 0;
  }
  return row.payload.payments
    .filter((p) => ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(p.status.toUpperCase()))
    .reduce((sum, p) => sum + (p.amount ?? 0), 0);
}

// Helper component for Payment Scheme badge
const PaymentSchemeBadge = ({ scheme }: { scheme?: string | null }) => {
  if (!scheme) return null;

  const isDP = scheme.toUpperCase() === "DP";
  return (
    <span className={`inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold ${isDP ? "bg-purple-100 text-purple-700" : "bg-primary-100 text-primary-700"}`}>
      {isDP ? "DP" : "FULL"}
    </span>
  );
};

const getActiveInvoice = (row: any) => {
  const payments = row?.payload?.payments ?? row?.payment ?? row?.payments ?? [];
  if (!Array.isArray(payments) || payments.length === 0) return null;

  const dpPayment = payments.find((p: any) => p.orderId?.endsWith("-DP") || p.orderId?.includes("-DP"));
  const finalPayment = payments.find((p: any) => p.orderId?.endsWith("-FINAL") || p.orderId?.includes("-FINAL"));

  if (dpPayment) {
    const isDpPaid = ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(dpPayment.status?.toUpperCase?.() || dpPayment.status);
    if (!isDpPaid && ["PENDING"].includes(dpPayment.status?.toUpperCase?.() || dpPayment.status)) {
      return dpPayment;
    }

    if (isDpPaid && finalPayment) {
      const isFinalPaid = ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(finalPayment.status?.toUpperCase?.() || finalPayment.status);
      const hasFinalInvoice = Boolean(finalPayment.xenditInvoiceUrl || finalPayment.invoiceUrl || finalPayment.xenditInvoiceId || finalPayment.rawResponse?.xenditInvoiceId);
      if (!isFinalPaid && ["PENDING"].includes(finalPayment.status?.toUpperCase?.() || finalPayment.status) && hasFinalInvoice) {
        return finalPayment;
      }
    }
  }

  const pendingPayment = payments.find((p: any) => {
    const status = p.status?.toUpperCase?.() || p.status;
    const isPending = ["PENDING"].includes(status);
    if (!isPending) return false;

    const isFinalPayment = p.orderId?.endsWith("-FINAL") || p.orderId?.includes("-FINAL");
    if (isFinalPayment) {
      const hasFinalInvoice = Boolean(p.xenditInvoiceUrl || p.invoiceUrl || p.xenditInvoiceId || p.rawResponse?.xenditInvoiceId);
      return hasFinalInvoice;
    }

    return Boolean(p.xenditInvoiceUrl || p.invoiceUrl || p.createdAt);
  });

  return pendingPayment || null;
};

const ActiveInvoiceCountdown = ({ createdAt }: { createdAt: string }) => {
  const [timeLeft, setTimeLeft] = useState("");

  useEffect(() => {
    const updateTimer = () => {
      const now = dayjs();
      const start = dayjs(createdAt);
      const end = start.add(import.meta.env.DEV ? 3 : 45, "minute");
      const diff = end.diff(now);

      if (diff <= 0) {
        setTimeLeft("EXPIRED");
      } else {
        const minutes = Math.floor(diff / 60000);
        const seconds = Math.floor((diff % 60000) / 1000);
        setTimeLeft(`${minutes}:${seconds < 10 ? "0" : ""}${seconds}`);
      }
    };

    updateTimer();
    const timer = setInterval(updateTimer, 1000);
    return () => clearInterval(timer);
  }, [createdAt]);

  if (timeLeft === "EXPIRED") return <span className="text-red-500 font-bold text-[10px]">EXPIRED</span>;
  return (
    <span className="font-mono font-bold text-[10px] text-amber-600 bg-amber-50 px-1.5 py-0.5 rounded border border-amber-200 inline-block mt-0.5">
      ⏱ {timeLeft}
    </span>
  );
};

export default function ListBooking() {
  const [searchParams, setSearchParams] = useSearchParams();

  // Search
  const [searchInputTerm, setSearchInputTerm] = useState("");
  const qParam = searchParams.get("q") ?? "";

  // Status filter
  const [statusFilter, setStatusFilter] = useState("all");
  const [statusDropdownOpen, setStatusDropdownOpen] = useState(false);

  // Date filter
  const [dateFilter, setDateFilter] = useState<DateRange | undefined>(undefined);
  const [month, setMonth] = useState<Date>(new Date());
  const startDate = dateFilter?.from ? dayjs(dateFilter.from).format("DD/MM/YYYY") : undefined;
  const endDate = dateFilter?.to ? dayjs(dateFilter.to).format("DD/MM/YYYY") : undefined;

  // Get date params for query
  const startDateParam = searchParams.get("startDate") ?? "";
  const endDateParam = searchParams.get("endDate") ?? "";

  // PaymentScheme filter
  const [paymentSchemeFilter, setPaymentSchemeFilter] = useState("all");
  const paymentSchemeParam = searchParams.get("paymentScheme") ?? "";

  // Pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);

  // Sync filters from URL on mount
  useEffect(() => {
    setSearchInputTerm(qParam);
    setPaymentSchemeFilter(paymentSchemeParam || "all");

    // Sync date filter from URL
    const urlStartDate = searchParams.get("startDate");
    const urlEndDate = searchParams.get("endDate");
    if (urlStartDate && urlEndDate) {
      setDateFilter({
        from: new Date(urlStartDate),
        to: new Date(urlEndDate),
      });
    } else if (urlStartDate) {
      setDateFilter({
        from: new Date(urlStartDate),
        to: undefined,
      });
    }
  }, []);

  const queryParams = useMemo(
    () => ({
      q: qParam,
      status: statusFilter,
      startDate: startDateParam,
      endDate: endDateParam,
      paymentScheme: paymentSchemeParam,
      pageIndex,
    }),
    [qParam, statusFilter, startDateParam, endDateParam, paymentSchemeParam, pageIndex],
  );

  const { getDataTableProps } = useBookingAgentSubmissions(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  // Debounce search
  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (searchInputTerm.trim()) {
          if (prevQ !== searchInputTerm) {
            params.set("q", searchInputTerm);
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
    }, 1000);

    return () => clearTimeout(delayDebounce);
  }, [searchInputTerm]);

  // Sync filters from URL
  useEffect(() => {
    setSearchInputTerm(qParam);
    setPaymentSchemeFilter(paymentSchemeParam || "all");
  }, [qParam, paymentSchemeParam]);

  // Handle date filter change
  const handleDateFilterChange = (range: DateRange | undefined) => {
    setDateFilter(range);
    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      if (range?.from && range?.to) {
        params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
        params.set("endDate", dayjs(range.to).format("YYYY-MM-DD"));
        params.set("page", "1");
      } else if (range?.from) {
        params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
        params.delete("endDate");
        params.set("page", "1");
      } else {
        params.delete("startDate");
        params.delete("endDate");
      }
      return params;
    });
    if (range?.from) setMonth(range.from);
  };

  // Clear date filter
  const clearDateFilter = () => {
    setDateFilter(undefined);
    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      params.delete("startDate");
      params.delete("endDate");
      params.set("page", "1");
      return params;
    });
  };

  // Handle paymentScheme filter change
  const handlePaymentSchemeChange = (value: string) => {
    setPaymentSchemeFilter(value);
    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      if (value && value !== "all") {
        params.set("paymentScheme", value);
      } else {
        params.delete("paymentScheme");
      }
      params.set("page", "1");
      return params;
    });
  };

  // Pagination handler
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

  // Sync pagination from URL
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

  // Close dropdown on click outside
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      const target = e.target as HTMLElement;
      if (!target.closest("[data-status-dropdown]")) {
        setStatusDropdownOpen(false);
      }
    };
    document.addEventListener("click", handleClickOutside);
    return () => document.removeEventListener("click", handleClickOutside);
  }, []);

  const selectedStatusLabel =
    STATUS_OPTIONS.find((opt) => opt.value === statusFilter)?.label ?? "Semua Pembayaran";

  const selectedPaymentSchemeLabel =
    PAYMENT_SCHEME_OPTIONS.find((opt) => opt.value === paymentSchemeFilter)?.label ?? "Semua";

  return (
    <>
      <PageMeta title="Booking - Travel Buddies Agent Panel" description="Manage bookings" />

      <div className="">
        {/* Header */}
        <div className="mb-6">
          <h1 className="text-xl font-bold text-gray-900">Daftar Booking</h1>
          <p className="text-sm text-gray-500 mt-0.5">View and manage all bookings</p>
        </div>

        {/* Search & Filter */}
        <div className="flex flex-col md:items-end sm:flex-row flex-wrap gap-3 mb-4">
          {/* Search */}
          <div className="flex-1 relative max-w-[400px]">
            <Search
              className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400"
              size={18}
            />
            <input
              type="text"
              value={searchInputTerm}
              onChange={(e) => setSearchInputTerm(e.target.value)}
              placeholder="Cari Nama Trip..."
              className="w-full pl-10 pr-4 py-2.5 text-sm border border-gray-200 rounded-lg bg-white focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-400 placeholder:text-gray-400 transition-all"
            />
          </div>

          {/* Date Filter */}
          <div className="flex flex-col gap-1 w-full sm:w-auto">
            <label className="text-xs sm:text-sm text-gray-600 font-medium">Tanggal Trip</label>
            <Popover>
              <div className="relative w-full sm:w-[250px]">
                <PopoverTrigger asChild>
                  <div className="bg-white cursor-pointer flex items-center gap-2 rounded-lg p-2.5 text-sm border border-gray-200 hover:border-gray-300 transition-colors">
                    <CalendarIcon className="text-gray-400 w-4 h-4 flex-shrink-0" />
                    <span className={`truncate flex-1 ${dateFilter ? "text-gray-900" : "text-gray-400"}`}>
                      {dateFilter ? `${startDate} - ${endDate}` : "Pilih Tanggal"}
                    </span>
                  </div>
                </PopoverTrigger>

                {dateFilter && (
                  <button
                    onClick={clearDateFilter}
                    className="absolute top-1/2 -translate-y-1/2 right-2 p-1 hover:bg-gray-100 rounded-full transition-colors"
                  >
                    <CircleX size={16} className="text-gray-400 hover:text-red-500 transition-colors" />
                  </button>
                )}

                <PopoverContent
                  align="start"
                  side="bottom"
                  className="bg-white rounded-lg shadow-lg p-3 z-50 w-[calc(100vw-32px)] sm:w-auto max-w-[350px] border border-gray-100"
                >
                  <DayPicker
                    mode="range"
                    captionLayout="dropdown"
                    month={month}
                    onMonthChange={setMonth}
                    selected={dateFilter}
                    onSelect={handleDateFilterChange}
                    className="w-full"
                  />
                </PopoverContent>
              </div>
            </Popover>
          </div>

          {/* PaymentScheme Filter */}
          <div className="flex flex-col gap-1 w-full sm:w-auto">
            <label className="text-xs sm:text-sm text-gray-600 font-medium">Jenis Pembayaran</label>
            <select
              value={paymentSchemeFilter}
              onChange={(e) => handlePaymentSchemeChange(e.target.value)}
              className="w-full sm:w-[150px] px-3 py-2.5 text-sm border border-gray-200 rounded-lg bg-white focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-400 transition-colors appearance-none cursor-pointer"
            >
              {PAYMENT_SCHEME_OPTIONS.map((opt) => (
                <option key={opt.value} value={opt.value}>
                  {opt.label}
                </option>
              ))}
            </select>
          </div>

          {/* Status Dropdown */}
          <div className="flex flex-col gap-1 w-full sm:w-auto">
            <label className="text-xs sm:text-sm text-gray-600 font-medium">Status Pembayaran</label>
            <div className="relative" data-status-dropdown>
              <button
                onClick={() => setStatusDropdownOpen(!statusDropdownOpen)}
                className="inline-flex items-center gap-2 px-4 py-2.5 text-sm border border-gray-200 rounded-lg bg-white hover:bg-gray-50 text-gray-600 w-full sm:w-auto sm:min-w-[160px] justify-between transition-colors"
              >
                <span>{selectedStatusLabel}</span>
                <ChevronDown
                  size={16}
                  className={`text-gray-400 transition-transform ${statusDropdownOpen ? "rotate-180" : ""}`}
                />
              </button>
              {statusDropdownOpen && (
                <div className="absolute left-0 sm:right-0 sm:left-auto top-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg z-50 w-full sm:min-w-[160px] py-1">
                  {STATUS_OPTIONS.map((opt) => (
                    <button
                      key={opt.value}
                      onClick={() => {
                        setStatusFilter(opt.value);
                        setStatusDropdownOpen(false);
                      }}
                      className={`w-full text-left px-4 py-2 text-sm hover:bg-gray-50 transition-colors ${statusFilter === opt.value
                          ? "text-primary-600 font-medium bg-primary-50/50"
                          : "text-gray-700"
                        }`}
                    >
                      {opt.label}
                    </button>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>


        {/* ═══ Desktop Table ═══ */}
        <div className="hidden md:block bg-white rounded-xl border border-gray-100 shadow-sm">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead>
                <tr className="border-b border-gray-200">
                  <th className="text-left py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Nama Trip
                  </th>
                  <th className="text-left py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Durasi
                  </th>
                  <th className="text-left py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Tanggal Trip
                  </th>
                  <th className="text-center py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Pax
                  </th>
                  {/* <th className="text-center py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Kuota Terisi
                  </th> */}
                  <th className="text-center py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Pembayaran
                  </th>
                  <th className="text-right py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Total Terbayar
                  </th>
                  <th className="text-center py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Status Pembayaran
                  </th>
                  <th className="text-center py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Status Trip
                  </th>
                  <th className="text-right py-3 px-4 text-xs font-semibold text-gray-500 tracking-wider">
                    Aksi
                  </th>
                </tr>
              </thead>
              <tbody>
                {data.length === 0 ? (
                  <tr>
                    <td colSpan={11} className="text-center py-12 text-gray-400 text-sm">
                      Tidak ada data booking
                    </td>
                  </tr>
                ) : (
                  data.map((row: BookingAgentSubmission) => {
                    const bookingCode = `BK-${String(row.id).padStart(8, "0")}`;
                    return (
                      <tr
                        key={row.id}
                        className="border-b border-gray-100 hover:bg-gray-50/50 transition-colors"
                      >
                        <td className="py-4 px-4 text-sm text-gray-700 max-w-[200px]">
                          <div className="flex flex-col items-start gap-1">
                            <div className="line-clamp-2 font-semibold" title={row.trip?.title ?? "-"}>
                              {row.trip?.title ?? "-"}
                            </div>
                            {row.tripDate?.isGuarantee || row.payload?.tripType === "private" ? (
                              <span className="inline-flex items-center px-2 py-0.5 rounded-md text-[9px] font-extrabold tracking-wider bg-purple-50 text-purple-700 border border-purple-100 uppercase">
                                Private Trip
                              </span>
                            ) : (
                              <span className="inline-flex items-center px-2 py-0.5 rounded-md text-[9px] font-extrabold tracking-wider bg-primary-50 text-primary-700 border border-primary-100 uppercase">
                                Open Trip
                              </span>
                            )}
                          </div>
                        </td>
                        <td className="py-4 px-4 text-sm text-gray-700">
                          {row.trip?.days ?? "-"}D{(Number(row.trip?.days) - 1) + "N"}
                        </td>
                        <td className="py-4 px-4 text-sm text-gray-500">
                          {row.tripDate?.date
                            ? dayjs(row.tripDate.date).format("DD MMM YYYY")
                            : "-"}
                        </td>
                        <td className="py-4 px-4 text-sm text-gray-700 text-center">
                          {row.payload?.slots ?? 0} pax
                        </td>
                        {/* <td className="py-4 px-4 text-sm text-gray-700 text-center font-medium">
                            {row.payload?.tripType === "private"
                              ? `${row.payload?.slots ?? 0}/15`
                              : row.tripDate?.isGuarantee
                                ? `${row.tripDate?.booked ?? 0}/15`
                                : `${row.tripDate?.booked ?? 0}/${row.tripDate?.quota ?? 0}`}
                        </td> */}
                        <td className="py-4 px-4 text-center">
                          <PaymentSchemeBadge scheme={row.paymentScheme} />
                        </td>
                        <td className="py-4 px-4 text-sm font-bold text-gray-900 text-right">
                          {new Intl.NumberFormat("id-ID", {
                            style: "currency",
                            currency: "IDR",
                            minimumFractionDigits: 0,
                          }).format(getPaidTotal(row))}
                        </td>
                        <td className="py-4 px-4">
                          <div className="flex flex-col items-center gap-1.5">
                            {row.paymentScheme === "DP" && row.dpForfeited ? (
                              <div className="flex flex-col items-center gap-0.5 text-center">
                                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-red-100 text-red-700">
                                  DP Hangus
                                </span>
                                <span className="text-[10px] text-red-500 font-medium leading-none">Jatuh Tempo</span>
                              </div>
                            ) : (
                              <>
                                <div className="flex items-center gap-1">
                                  {row.payload?.payments && row.payload.payments.length > 0 ? (
                                    row.payload.payments.map((p, idx) => {
                                      let colorClass = "bg-gray-400";
                                      const s = p.status.toUpperCase();
                                      if (["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(s))
                                        colorClass = "bg-green-500";
                                      else if (["PENDING"].includes(s)) {
                                        const paymentData = p as any;
                                        const isPelunasanWaiting = p.orderId?.endsWith("-FINAL") && !paymentData.xenditInvoiceId;
                                        if (isPelunasanWaiting) {
                                          colorClass = "bg-yellow-300";
                                        } else {
                                          colorClass = "bg-yellow-500";
                                        }
                                      }
                                      else if (["EXPIRED", "FAILED"].includes(s)) colorClass = "bg-red-500";

                                      return (
                                        <div
                                          key={idx}
                                          className={`w-2 h-2 rounded-full ${colorClass} shadow-sm`}
                                          title={p.status}
                                        />
                                      );
                                    })
                                  ) : (
                                    <div className="w-2 h-2 rounded-full bg-gray-400 shadow-sm" />
                                  )}
                                </div>
                                {(() => {
                                  const activeInvoice = getActiveInvoice(row);
                                  return activeInvoice && activeInvoice.createdAt ? (
                                    <ActiveInvoiceCountdown createdAt={activeInvoice.createdAt} />
                                  ) : null;
                                })()}
                              </>
                            )}
                          </div>
                        </td>
                        <td className="py-4 px-4 text-center">
                          {getTripStatusBadge(row.tripDate?.status)}
                        </td>
                        <td className="py-4 px-4 text-right">
                          <div className="flex items-center justify-end gap-2">
                            {(() => {
                              const activeInvoice = getActiveInvoice(row);
                              const activeUrl = activeInvoice?.xenditInvoiceUrl || activeInvoice?.invoiceUrl || (activeInvoice?.rawResponse as any)?.invoice_url || (row.payload as any)?.invoice_url;
                              if (!activeUrl || !activeInvoice) return null;

                              return (
                                <a
                                  href={activeUrl}
                                  target="_blank"
                                  rel="noopener noreferrer"
                                  className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-primary-600 text-white rounded-lg text-xs font-medium hover:bg-primary-700 transition-colors shadow-sm"
                                >
                                  <CreditCard size={14} />
                                  Bayar
                                </a>
                              );
                            })()}
                            <Link
                              to={`/booking/${row.id}`}
                              className="inline-flex items-center gap-1.5 px-3 py-1.5 text-primary-600 hover:bg-primary-50 rounded-lg text-xs font-medium transition-colors"
                            >
                              <Eye size={14} />
                              Detail
                            </Link>
                          </div>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>
        </div>

        {/* ═══ Mobile Cards ═══ */}
        <div className="md:hidden space-y-3">
          {data.length === 0 ? (
            <div className="text-center py-12 text-gray-400 text-sm">
              Tidak ada data booking
            </div>
          ) : (
            data.map((row: BookingAgentSubmission) => {
              const bookingCode = `BK-${String(row.id).padStart(8, "0")}`;
              return (
                <div
                  key={row.id}
                  className="bg-white border border-gray-200 rounded-xl p-4"
                >
                  {/* Code + Status */}
                  <div className="flex items-center justify-between mb-2">
                    <div className="flex flex-col">
                      <span className="text-sm text-gray-500 font-medium">{bookingCode}</span>
                      <span className="text-[10px] text-gray-400 mt-0.5">
                        {row.tripDate?.date ? dayjs(row.tripDate.date).format("DD MMM YYYY") : "-"}
                      </span>
                    </div>
                    <div className="flex items-center gap-2">
                      {getTripStatusBadge(row.tripDate?.status)}
                      <PaymentSchemeBadge scheme={row.paymentScheme} />
                      {row.paymentScheme === "DP" && row.dpForfeited ? (
                        <span className="inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-bold bg-red-100 text-red-700">
                          DP Hangus
                        </span>
                      ) : (
                        <div className="flex items-center gap-1">
                          {row.payload?.payments && row.payload.payments.length > 0 ? (
                            row.payload.payments.map((p, idx) => {
                              let colorClass = "bg-gray-400";
                              const s = p.status.toUpperCase();
                              if (["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(s))
                                colorClass = "bg-green-500";
                              else if (["PENDING"].includes(s)) {
                                const paymentData = p as any;
                                const isPelunasanWaiting = p.orderId?.endsWith("-FINAL") && !paymentData.xenditInvoiceId;
                                colorClass = isPelunasanWaiting ? "bg-yellow-300" : "bg-yellow-500";
                              }
                              else if (["EXPIRED", "FAILED"].includes(s)) colorClass = "bg-red-500";

                              return (
                                <div
                                  key={idx}
                                  className={`w-2 h-2 rounded-full ${colorClass} shadow-sm`}
                                />
                              );
                            })
                          ) : (
                            <div className="w-2 h-2 rounded-full bg-gray-400 shadow-sm" />
                          )}
                        </div>
                      )}
                    </div>
                  </div>

                  {/* Trip Title */}
                  <div className="flex flex-col items-start gap-1.5 mb-2">
                    <h3 className="text-base font-bold text-gray-900 leading-tight">
                      {row.trip?.title ?? "-"}
                    </h3>
                    {row.tripDate?.isGuarantee || row.payload?.tripType === "private" ? (
                      <span className="inline-flex items-center px-2 py-0.5 rounded-md text-[9px] font-extrabold tracking-wider bg-purple-50 text-purple-700 border border-purple-100 uppercase">
                        Private Trip
                      </span>
                    ) : (
                      <span className="inline-flex items-center px-2 py-0.5 rounded-md text-[9px] font-extrabold tracking-wider bg-primary-50 text-primary-700 border border-primary-100 uppercase">
                        Open Trip
                      </span>
                    )}
                  </div>

                  {/* Date + Pax */}
                  <div className="flex flex-wrap items-center gap-3 text-sm text-gray-500 mb-4">
                    <span className="flex items-center gap-1.5">
                      <Calendar size={14} className="text-gray-400" />
                      {row.tripDate?.date
                        ? dayjs(row.tripDate.date).format("DD MMM YYYY")
                        : "-"}
                    </span>
                    <span className="flex items-center gap-1.5">
                      <Users size={14} className="text-gray-400" />
                      {row.payload?.slots ?? 0} pax
                    </span>
                    <span className="flex items-center gap-1.5">
                      <Users size={14} className="text-gray-400" />
                      Kuota: {row.payload?.tripType === "private"
                        ? `${row.payload?.slots ?? 0}/15`
                        : row.tripDate?.isGuarantee
                          ? `${row.tripDate?.booked ?? 0}/15`
                          : `${row.tripDate?.booked ?? 0}/${row.tripDate?.quota ?? 0}`}
                    </span>
                    <span className="flex items-center gap-1.5 font-bold text-primary-600">
                      {new Intl.NumberFormat("id-ID", {
                        style: "currency",
                        currency: "IDR",
                        minimumFractionDigits: 0,
                      }).format(getPaidTotal(row))}
                    </span>
                  </div>

                  {/* Action Buttons */}
                  {(() => {
                    const activeInvoice = getActiveInvoice(row);
                    const activeUrl = activeInvoice?.xenditInvoiceUrl || activeInvoice?.invoiceUrl || (activeInvoice?.rawResponse as any)?.invoice_url || (row.payload as any)?.invoice_url;
                    const hasBayarBtn = Boolean(activeUrl && activeInvoice);

                    return (
                      <div className="grid grid-cols-2 gap-2">
                        {hasBayarBtn && (
                          <a
                            href={activeUrl}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="flex items-center justify-center gap-2 py-2.5 text-sm font-medium text-white bg-primary-600 rounded-lg hover:bg-primary-700 transition-colors shadow-sm"
                          >
                            <CreditCard size={14} />
                            Bayar
                          </a>
                        )}
                        <Link
                          to={`/booking/${row.id}`}
                          className={`flex items-center justify-center gap-2 py-2.5 text-sm font-medium text-gray-700 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors ${hasBayarBtn ? "" : "col-span-2"}`}
                        >
                          <Eye size={16} />
                          Detail
                        </Link>
                      </div>
                    );
                  })()}
                </div>
              );
            })
          )}
        </div>

        {/* Pagination */}
        {pageCount > 1 && (
          <div className="flex items-center justify-between mt-6 pt-4 border-t border-gray-100">
            <p className="text-sm text-gray-500">
              Halaman {pageIndex + 1} dari {pageCount}
            </p>
            <div className="flex items-center gap-2">
              <button
                disabled={pageIndex === 0}
                onClick={() =>
                  handlePaginationChange({
                    pageIndex: pageIndex - 1,
                    pageSize: pagination.pageSize,
                  })
                }
                className="px-3 py-1.5 text-sm border border-gray-200 rounded-lg hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
              >
                Previous
              </button>
              <button
                disabled={pageIndex >= pageCount - 1}
                onClick={() =>
                  handlePaginationChange({
                    pageIndex: pageIndex + 1,
                    pageSize: pagination.pageSize,
                  })
                }
                className="px-3 py-1.5 text-sm border border-gray-200 rounded-lg hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
              >
                Next
              </button>
            </div>
          </div>
        )}
      </div>
    </>
  );
}
