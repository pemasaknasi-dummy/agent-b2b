import React, { useState } from "react";
import { Link } from "react-router";
import dayjs from "dayjs";
import {
  Wallet,
  Receipt,
  TrendingUp,
  Plane,
  Train,
  Building2,
  Briefcase,
  Download,
  ArrowRight,
  CheckCircle2,
  Clock,
  XCircle,
} from "lucide-react";

import PageMeta from "../../components/common/PageMeta";
import { useBookingAgentSubmissions } from "../../services/bookings/use-booking-agent-submissions";
import { formatRupiah } from "../../utils/format-rupiah";
import { BookingAgentSubmission } from "../Booking/type-submission";

export default function Home() {
  const [selectedPeriod, setSelectedPeriod] = useState("Bulan Ini (Juli 2026)");

  // Fetch real agent trip booking submissions from backend (large pageSize for accurate sales counts)
  const {
    data: queryData,
    getDataTableProps,
    isLoading: isSubmissionsLoading,
  } = useBookingAgentSubmissions({ pageSize: 100 });

  // Extract array of real agent bookings (items array from usePaginationQuery or getDataTableProps)
  const realSubmissions: BookingAgentSubmission[] =
    queryData?.items || getDataTableProps().data || [];

  // Helper function to check if a trip booking counts as a valid sale
  // Includes paymentScheme FULL (and paid) OR paymentScheme DP with dpPaid === true
  const isTripSale = (sub: BookingAgentSubmission) => {
    const scheme = sub.paymentScheme?.toUpperCase();
    const status = sub.status?.toLowerCase();

    if (scheme === "FULL" && status === "paid") return true;
    if (scheme === "DP" && (sub.dpPaid || status === "paid")) return true;
    if (status === "paid" || sub.dpPaid) return true;
    return false;
  };

  const tripSalesList = realSubmissions.filter(isTripSale);
  const totalBackendCount = getDataTableProps().total || queryData?.meta?.total || 0;
  const realTripCount = Math.max(tripSalesList.length, totalBackendCount);

  const realTripTotalRevenue = tripSalesList.reduce((acc, sub) => {
    return acc + (sub.payload?.totalPrice || 0);
  }, 0);

  const realPaidCount = realSubmissions.filter(
    (sub) =>
      sub.status?.toLowerCase() === "paid" ||
      (sub.paymentScheme?.toUpperCase() === "DP" && sub.dpPaid)
  ).length;

  const realPendingCount = realSubmissions.filter(
    (sub) => sub.status?.toLowerCase() === "pending" && !sub.dpPaid
  ).length;

  const realExpiredCount = realSubmissions.filter(
    (sub) => sub.status?.toLowerCase() === "expired"
  ).length;

  // Static product stats for Flight, Train, Hotel
  const flightTrx = 0;
  const trainTrx = 0;
  const hotelTrx = 0;
  const staticRevenue = 0; // Static ticket revenue base

  // Total combined metrics
  const totalBookingsCount = flightTrx + trainTrx + hotelTrx + realTripCount;
  const totalRevenue = staticRevenue + realTripTotalRevenue;

  const totalSuccessfulBookings = 0 + realPaidCount;
  const totalPendingOrCanceled = 0 + realPendingCount + realExpiredCount;

  // Percentage calculations for progress bars
  const safeTotalCount = totalBookingsCount || 1;
  const flightPercentage = Math.round((flightTrx / safeTotalCount) * 100);
  const trainPercentage = Math.round((trainTrx / safeTotalCount) * 100);
  const hotelPercentage = Math.round((hotelTrx / safeTotalCount) * 100);
  const tripPercentage = Math.round((realTripCount / safeTotalCount) * 100);

  const renderStatusBadge = (sub: BookingAgentSubmission) => {
    const rawSubStatus = (sub.status || "").toLowerCase();
    const rawTripStatus = (sub.tripDate?.status || "").toLowerCase();

    // Check submission booking status first (expired, cancel, paid, refund)
    if (rawSubStatus === "expired" || rawSubStatus === "kadaluarsa") {
      return (
        <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-rose-100 text-rose-800">
          <XCircle className="w-3 h-3 mr-1" /> Expired
        </span>
      );
    }

    if (rawSubStatus === "cancel" || rawSubStatus === "batal") {
      return (
        <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-rose-100 text-rose-800">
          <XCircle className="w-3 h-3 mr-1" /> Batal
        </span>
      );
    }

    if (rawSubStatus === "refund") {
      return (
        <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-orange-100 text-orange-800">
          Refund
        </span>
      );
    }

    if (rawSubStatus === "paid") {
      return (
        <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-700">
          <CheckCircle2 className="w-3 h-3 mr-1" /> Berhasil
        </span>
      );
    }

    // Fallback to tripDate status or sub.status
    const status = rawTripStatus || rawSubStatus;

    switch (status) {
      case "pending":
      case "menunggu":
        return (
          <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-amber-100 text-amber-800">
            <Clock className="w-3 h-3 mr-1" /> Menunggu
          </span>
        );
      case "full":
      case "penuh":
        return (
          <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-blue-100 text-blue-800">
            Penuh
          </span>
        );
      case "depart":
      case "berangkat":
        return (
          <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-800">
            <CheckCircle2 className="w-3 h-3 mr-1" /> Berangkat
          </span>
        );
      case "done":
      case "selesai":
        return (
          <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-slate-100 text-slate-800">
            Selesai
          </span>
        );
      case "expired":
        return (
          <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-rose-100 text-rose-800">
            <XCircle className="w-3 h-3 mr-1" /> Expired
          </span>
        );
      default:
        return (
          <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-amber-100 text-amber-800">
            <Clock className="w-3 h-3 mr-1" /> Menunggu
          </span>
        );
    }
  };

  return (
    <>
      <PageMeta
        title="Agent Dashboard - Travel Buddies"
        description="Ringkasan performa dan transaksi agen Travel Buddies."
      />

      <div className="space-y-8">
        {/* Top Title & Filter Bar */}
        <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
          <div>
            <h1 className="text-2xl font-bold text-slate-900 tracking-tight">
              Dashboard
            </h1>
            <p className="text-slate-500 text-sm mt-0.5">
              Ringkasan performa penjualan agen Anda bulan ini
            </p>
          </div>
          {/* Filter & Export */}
          {/* <div className="flex items-center gap-2">
            <select
              value={selectedPeriod}
              onChange={(e) => setSelectedPeriod(e.target.value)}
              className="bg-white border border-slate-200 text-slate-700 text-sm rounded-lg px-3.5 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500 shadow-sm cursor-pointer"
            >
              <option>Bulan Ini (Juli 2026)</option>
              <option>Bulan Lalu (Juni 2026)</option>
              <option>Tahun Ini (2026)</option>
            </select>
            <button
              type="button"
              className="p-2 bg-white border border-slate-200 rounded-lg text-slate-600 hover:text-blue-600 hover:bg-slate-50 transition-colors shadow-sm cursor-pointer"
              title="Unduh Laporan"
            >
              <Download className="w-5 h-5" />
            </button>
          </div> */}
        </div>

        {/* Overview Metric Cards */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
          {/* Total Transaksi (Rupiah) */}
          <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-5">
            <div className="flex justify-between items-start mb-2">
              <p className="text-sm font-medium text-slate-500">
                Total Transaksi
              </p>
              <div className="w-9 h-9 rounded-full bg-blue-50 flex items-center justify-center text-blue-600">
                <Wallet className="w-5 h-5" />
              </div>
            </div>
            <h3 className="text-2xl font-bold text-slate-900 mb-1">
              {formatRupiah(totalRevenue)}
            </h3>
            {/* Growth Percentage */}
            {/* <p className="text-xs text-emerald-600 flex items-center gap-1 font-medium">
              <TrendingUp className="w-3.5 h-3.5" /> 0%{" "}
              <span className="text-slate-400 font-normal">
                dari bulan lalu
              </span>
            </p> */}
          </div>

          {/* Total Transaksi (Jumlah) */}
          <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-5">
            <div className="flex justify-between items-start mb-2">
              <p className="text-sm font-medium text-slate-500">
                Jumlah Booking
              </p>
              <div className="w-9 h-9 rounded-full bg-purple-50 flex items-center justify-center text-purple-600">
                <Receipt className="w-5 h-5" />
              </div>
            </div>
            <h3 className="text-2xl font-bold text-slate-900 mb-1">
              {totalBookingsCount}
            </h3>
            <p className="text-xs text-slate-500 flex items-center gap-1">
              <span>
                {totalSuccessfulBookings} Berhasil, {totalPendingOrCanceled}{" "}
                Pending/Batal
              </span>
            </p>
          </div>
        </div>

        {/* Product Sales & Recent Bookings Grid */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Left Column: Penjualan per Produk */}
          <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6 flex flex-col">
            <div className="flex items-center justify-between mb-6">
              <h2 className="text-base font-bold text-slate-900">
                Penjualan per Produk
              </h2>
              <span className="text-xs bg-slate-100 text-slate-600 px-2 py-0.5 rounded-full font-medium">
                Kombinasi
              </span>
            </div>

            <div className="space-y-6 flex-grow">
              {/* Pesawat (Statis) */}
              <div>
                <div className="flex justify-between items-center mb-2">
                  <div className="flex items-center gap-3">
                    <div className="w-8 h-8 rounded-lg bg-blue-50 flex items-center justify-center text-blue-600">
                      <Plane className="w-4 h-4" />
                    </div>
                    <span className="text-sm font-medium text-slate-700">
                      Tiket Pesawat
                    </span>
                  </div>
                  <span className="text-sm font-bold text-slate-900">
                    0
                    <span className="text-xs font-normal text-slate-400">
                      trx
                    </span>
                  </span>
                </div>
                <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-blue-600 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${flightPercentage}%` }}
                  />
                </div>
              </div>

              {/* Kereta Api (Statis) */}
              <div>
                <div className="flex justify-between items-center mb-2">
                  <div className="flex items-center gap-3">
                    <div className="w-8 h-8 rounded-lg bg-orange-50 flex items-center justify-center text-orange-500">
                      <Train className="w-4 h-4" />
                    </div>
                    <span className="text-sm font-medium text-slate-700">
                      Tiket Kereta Api
                    </span>
                  </div>
                  <span className="text-sm font-bold text-slate-900">
                    0
                    <span className="text-xs font-normal text-slate-400">
                      trx
                    </span>
                  </span>
                </div>
                <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-orange-500 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${trainPercentage}%` }}
                  />
                </div>
              </div>

              {/* Hotel (Statis) */}
              <div>
                <div className="flex justify-between items-center mb-2">
                  <div className="flex items-center gap-3">
                    <div className="w-8 h-8 rounded-lg bg-indigo-50 flex items-center justify-center text-indigo-600">
                      <Building2 className="w-4 h-4" />
                    </div>
                    <span className="text-sm font-medium text-slate-700">
                      Hotel
                    </span>
                  </div>
                  <span className="text-sm font-bold text-slate-900">
                    0
                    <span className="text-xs font-normal text-slate-400">
                      trx
                    </span>
                  </span>
                </div>
                <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-indigo-500 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${hotelPercentage}%` }}
                  />
                </div>
              </div>

              {/* Paket Trip (DATA REAL: FULL & DP PAID) */}
              <div>
                <div className="flex justify-between items-center mb-2">
                  <div className="flex items-center gap-3">
                    <div className="w-8 h-8 rounded-lg bg-teal-50 flex items-center justify-center text-teal-600 relative">
                      <Briefcase className="w-4 h-4" />
                      <span
                        className="absolute -top-1 -right-1 w-2 h-2 rounded-full bg-teal-500"
                        title="Data Real Backend"
                      />
                    </div>
                    <div className="flex items-center gap-1.5">
                      <span className="text-sm font-medium text-slate-700">
                        Paket Trip
                      </span>
                    </div>
                  </div>
                  <span className="text-sm font-bold text-slate-900">
                    {realTripCount}{" "}
                    <span className="text-xs font-normal text-slate-400">
                      trx
                    </span>
                  </span>
                </div>
                <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-teal-500 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${tripPercentage}%` }}
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Right Column: Transaksi / Booking Terakhir (REAL DATA ONLY - LIMIT 5) */}
          <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6 lg:col-span-2 flex flex-col">
            <div className="flex justify-between items-center mb-4">
              <div className="flex items-center gap-2">
                <h2 className="text-base font-bold text-slate-900">
                  Daftar Booking Terakhir
                </h2>
                {isSubmissionsLoading && (
                  <div className="w-3.5 h-3.5 animate-spin rounded-full border-2 border-blue-500 border-t-transparent" />
                )}
              </div>
              <Link
                to="/booking"
                className="text-sm font-medium text-blue-600 hover:underline flex items-center gap-1"
              >
                Lihat Semua <ArrowRight className="w-3.5 h-3.5" />
              </Link>
            </div>

            <div className="overflow-x-auto -mx-6 px-6 sm:mx-0 sm:px-0 flex-grow">
              <table className="w-full text-left text-sm whitespace-nowrap">
                <thead>
                  <tr className="border-b border-slate-200 text-slate-400">
                    <th className="pb-3 font-medium">ID / Tanggal</th>
                    <th className="pb-3 font-medium">Produk</th>
                    <th className="pb-3 font-medium">Pelanggan</th>
                    <th className="pb-3 font-medium text-right">Harga</th>
                    <th className="pb-3 font-medium text-center">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 text-slate-700">
                  {/* Render ONLY REAL Booking Submissions (Limit 5) */}
                  {realSubmissions.length > 0 ? (
                    realSubmissions.slice(0, 5).map((submission) => {
                      const tripTitle =
                        submission.trip?.title ||
                        submission.payload?.note ||
                        "Paket Trip";
                      const formattedDate = submission.createdAt
                        ? dayjs(submission.createdAt).format("DD MMM YYYY, HH:mm")
                        : "-";
                      const customerName =
                        submission.payload?.picName ||
                        submission.payload?.participants?.[0]?.name ||
                        "Pelanggan";
                      const totalPrice = submission.payload?.totalPrice || 0;

                      const isPrivateTrip =
                        submission.tripDate?.isGuarantee ||
                        submission.payload?.tripType === "private";

                      return (
                        <tr
                          key={`real-${submission.id}`}
                          className="hover:bg-slate-50 transition-colors"
                        >
                          <td className="py-3 pr-4">
                            <div className="font-medium text-blue-600 flex items-center gap-1.5">
                              <span>TRX-{submission.id}</span>
                              <span
                                className={`inline-flex items-center px-2 py-0.5 rounded-md text-[9px] font-extrabold tracking-wider border uppercase ${
                                  isPrivateTrip
                                    ? "bg-purple-50 text-purple-700 border-purple-100"
                                    : "bg-blue-50 text-blue-700 border-blue-100"
                                }`}
                              >
                                {isPrivateTrip ? "Private Trip" : "Open Trip"}
                              </span>
                            </div>
                            <div className="text-xs text-slate-400">
                              {formattedDate}
                            </div>
                          </td>
                          <td className="py-3 pr-4">
                            <div className="flex items-center gap-2">
                              <Briefcase className="w-4 h-4 text-teal-600 shrink-0" />
                              <span
                                className="max-w-[200px] truncate"
                                title={tripTitle}
                              >
                                {tripTitle}
                              </span>
                            </div>
                          </td>
                          <td className="py-3 pr-4 font-medium">{customerName}</td>
                          <td className="py-3 pr-4 text-right font-medium">
                            {formatRupiah(totalPrice)}
                          </td>
                          <td className="py-3 text-center">
                            {renderStatusBadge(submission)}
                          </td>
                        </tr>
                      );
                    })
                  ) : (
                    <tr>
                      <td
                        colSpan={5}
                        className="py-8 text-center text-slate-400 font-medium"
                      >
                        {isSubmissionsLoading
                          ? "Memuat data booking..."
                          : "Belum ada data booking."}
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>
    </>
  );
}