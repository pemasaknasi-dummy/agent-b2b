import React, { Fragment, useMemo, useState, useEffect } from "react";
import dayjs from "dayjs";
import { Link, useParams } from "react-router";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import { useDepartureById } from "../../services/departure/use-departure-detail";
import { formatRupiah } from "../../utils/format-rupiah";
import { AlertTriangle, CheckCircle, Search, ChevronDown, ChevronUp, Download, CalendarIcon, X } from "lucide-react";
import PageTitle from "../../components/common/PageTitle";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Dialog, Transition } from "@headlessui/react";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { DateRange, DayPicker } from "react-day-picker";
import Button from "../../components/ui/button/Button";

export default function PaymentDetail() {
  const { id } = useParams();
  const { permissions } = useStoredPermissions();
  const { data, refetch } = useDepartureById(Number(id));

  const [searchQuery, setSearchQuery] = useState("");
  const [sourceFilter, setSourceFilter] = useState("all");
  const [statusFilter, setStatusFilter] = useState("all");
  const [statusKeberlangsunganFilter, setStatusKeberlangsunganFilter] = useState("all");
  const [selectedImage, setSelectedImage] = useState("");
  const [showBuktiTransaksiModal, setShowBuktiTransaksiModal] = useState(false);
  const [priceChangeReasons, setPriceChangeReasons] = useState<Record<number, any>>({});
  const [expandedPriceReasons, setExpandedPriceReasons] = useState<Record<number, boolean>>({});

  // Calculate totals
  const totals = useMemo(() => {
    if (!data?.bookings) return { totalCMS: 0, totalXendit: 0, selisih: 0, totalAllCMS: 0, totalNonApps: 0 };

    let totalCMS = 0; // Now represents gross amount from Aplikasi (before fees)
    let totalXendit = 0; // Now represents net amount from Xendit (after fees)
    let totalAllCMS = 0;
    let totalNonApps = 0;
    data.bookings.forEach((booking: any) => {
      const grossAmount = booking.finalPrice ?? booking.totalPrice ?? 0;

      if (booking.source?.name === "Aplikasi") {
        // For Aplikasi bookings:
        totalCMS += grossAmount; // Gross amount (what customer paid)
        totalXendit += booking.xenditNetAmount ?? grossAmount; // Net amount (after Xendit fees)
      } else {
        totalNonApps += grossAmount;
      }
      totalAllCMS += grossAmount;
    });

    const selisih = totalCMS - totalXendit; // This shows the total Xendit fees

    return { totalCMS, totalXendit, selisih, totalAllCMS, totalNonApps };
  }, [data]);

  // Filter bookings based on search and filters
  const filteredBookings = useMemo(() => {
    if (!data?.bookings) return [];

    return data.bookings.filter((booking: any) => {
      // Search filter
      const searchMatch = searchQuery === "" || booking.orderId?.toLowerCase().includes(searchQuery.toLowerCase()) || booking.user?.name?.toLowerCase().includes(searchQuery.toLowerCase()) || booking.bookingParticipants?.some((bp: any) => bp.participant?.name?.toLowerCase().includes(searchQuery.toLowerCase()));

      // Source filter
      const sourceMatch = sourceFilter === "all" || booking.source?.name === sourceFilter;

      // Status filter (participant departStatus)
      const statusMatch = statusFilter === "all" || booking.bookingParticipants?.some((bp: any) => (bp.departStatus || "pending") === statusFilter);

      // Status keberlangsungan filter
      const statusKeberlangsunganMatch = statusKeberlangsunganFilter === "all" || booking.departStatus === statusKeberlangsunganFilter;

      return searchMatch && sourceMatch && statusMatch && statusKeberlangsunganMatch;
    });
  }, [data, searchQuery, sourceFilter, statusFilter, statusKeberlangsunganFilter]);

  // Get participant counts by status
  const participantCounts = useMemo(() => {
    if (!filteredBookings) return { total: 0, bertagihan: 0, reschedule: 0, refund: 0 };

    let total = 0;
    let bertagihan = 0;
    let reschedule = 0;
    let refund = 0;

    filteredBookings.forEach((booking: any) => {
      const count = booking.bookingParticipants?.length || 0;
      total += count;

      if (booking.departStatus === "reschedule") {
        reschedule += count;
      } else if (booking.departStatus === "refund") {
        refund += count;
      } else {
        bertagihan += count;
      }
    });

    return { total, bertagihan, reschedule, refund };
  }, [filteredBookings]);

  // Fetch latest price change reason for the trip and filter by booking source
  useEffect(() => {
    if (data?.trip?.id && data?.bookings) {
      fetch(`${API_URL}/price-change-logs/trip/${data.trip.id}`, {
        headers: {
          Authorization: `Bearer ${getSession()}`,
        },
      })
        .then((res) => res.json())
        .then((response) => {
          if (response.logs && response.logs.length > 0) {
            // Map each booking to its relevant price change log based on source
            const priceChangeMap: Record<number, any> = {};

            data.bookings.forEach((booking: any) => {
              // Map booking source to priceField
              let targetPriceField = "price"; // default
              const sourceName = booking.source?.name;

              if (sourceName === "Marketplace") {
                targetPriceField = "marketplacePrice";
              } else if (sourceName === "OTA") {
                targetPriceField = "otaPrice";
              } else if (sourceName === "Agen") {
                targetPriceField = "agentPrice";
              } else if (sourceName === "Aplikasi" || sourceName === "Sales/Admin") {
                targetPriceField = "price";
              }

              // Find the latest log that matches this priceField
              const relevantLog = response.logs.find((log: any) => log.priceField === targetPriceField);

              if (relevantLog) {
                priceChangeMap[booking.id] = relevantLog;
              }
            });

            setPriceChangeReasons(priceChangeMap);
          }
        })
        .catch((err) => {
          console.error("Error fetching price history:", err);
        });
    }
  }, [data?.trip?.id, data?.bookings]);

  const handleShowBukti = (image: string) => {
    setSelectedImage(image);
    setShowBuktiTransaksiModal(true);
  };

  const renderBadge = (status: string) => {
    switch (status) {
      case "bertagihan":
        return <span className="px-3 py-1 bg-[#15D77C] text-white rounded-full text-sm">Bertagihan</span>;
      case "reschedule":
        return <span className="px-3 py-1 bg-[#057CAF] text-white rounded-full text-sm">Reschedule</span>;
      case "refund":
        return <span className="px-3 py-1 bg-[#9EA2AE] text-white rounded-full text-sm">Terlambat Lapor</span>;
      case "cancel":
        return <span className="px-3 py-1 bg-[#FF3D00] text-white rounded-full text-sm">Cancel</span>;
      default:
        return <span className="px-3 py-1 bg-gray-300 text-gray-800 rounded-full text-sm">{status}</span>;
    }
  };

  const labelChip = (type: string) => {
    switch (type) {
      case "pic":
        return <span className="p-1 bg-brand-500 text-white rounded-sm text-xs">PIC</span>;
      case "employee":
        return <span className="p-1 bg-black text-white rounded-sm text-xs">Karyawan</span>;
      case "influencer":
        return <span className="p-1 bg-[#F98500] text-white rounded-sm text-xs">Influencer</span>;
      case "giveaway":
        return <span className="p-1 bg-[#15D77C] text-white rounded-sm text-xs">Giveaway</span>;
      default:
        return <></>;
    }
  };

  const renderPrice = (items?: any[], price?: number) => {
    const detailItems = items ?? [];
    const priceOrderSameAsPublicPrice = detailItems[0]?.price === Number(price);

    if (!priceOrderSameAsPublicPrice && detailItems?.length > 0) {
      return detailItems[0]?.price;
    }

    return (price ?? 0) > 0 ? String(price ?? 0) : "-";
  };

  const renderParticipantStatusBadge = (status: string) => {
    switch (status) {
      case "pending":
        return <span className="px-3 py-1 bg-[#F5A623] text-white rounded-full text-sm">Menunggu</span>;
      case "depart":
        return <span className="px-3 py-1 bg-[#15D77C] text-white rounded-full text-sm">Berangkat</span>;
      case "reschedule":
        return <span className="px-3 py-1 bg-[#057CAF] text-white rounded-full text-sm">Reschedule</span>;
      case "refund":
        return <span className="px-3 py-1 bg-[#9EA2AE] text-white rounded-full text-sm">Refund</span>;
      case "move":
        return <span className="px-3 py-1 bg-[#F98500] text-white rounded-full text-sm">Ganti Destinasi</span>;
      case "cancel":
        return <span className="px-3 py-1 bg-[#FF3D00] text-white rounded-full text-sm">Batal</span>;
      default:
        return <span className="px-3 py-1 bg-gray-300 text-gray-800 rounded-full text-sm">{status}</span>;
    }
  };

  return (
    <>
      <PageBreadcrumb pageTitle="Detail Transaksi" showTitle={false} />

      <div className="bg-white p-4 sm:p-6 rounded-lg">
        <PageMeta title="Payment Detail - Travel Buddies Admin Panel" description="View payment details here" />
        <PageTitle hasBack pageTitle="Detail Transaksi" />

        {/* Filters */}
        <div className="mt-4 sm:mt-6 flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4">
          <div className="flex flex-col sm:flex-row gap-3 w-full lg:w-auto">
            {/* Source Pembelian Filter */}
            <div className="flex flex-col gap-1 w-full sm:w-auto">
              <label className="text-sm text-gray-600">Source Pembelian</label>
              <select value={sourceFilter} onChange={(e) => setSourceFilter(e.target.value)} className="border border-gray-300 rounded-lg px-4 py-2.5 sm:py-2 w-full sm:min-w-[150px] text-sm focus:ring-2 focus:ring-blue-500 focus:border-transparent">
                <option value="all">Semua</option>
                <option value="Sales/Admin">Sales/Admin</option>
                <option value="Aplikasi">Aplikasi</option>
                <option value="Agen">Agen</option>
                <option value="OTA">OTA</option>
                <option value="Marketplace">Marketplace</option>
              </select>
            </div>

            {/* Status Filter */}
            <div className="flex flex-col gap-1 w-full sm:w-auto">
              <label className="text-sm text-gray-600">Status</label>
              <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="border border-gray-300 rounded-lg px-4 py-2.5 sm:py-2 w-full sm:min-w-[150px] text-sm focus:ring-2 focus:ring-blue-500 focus:border-transparent">
                <option value="all">Semua</option>
                <option value="pending">Menunggu</option>
                <option value="depart">Berangkat</option>
                <option value="reschedule">Reschedule</option>
                <option value="refund">Refund</option>
                <option value="move">Ganti Destinasi</option>
                <option value="cancel">Batal</option>
              </select>
            </div>

            {/* Commented Search Filter */}
            {/* <div className="flex flex-col gap-1">
          <label className="text-sm text-gray-600">Pencarian</label>
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-4 h-4" />
            <input
              type="text"
              placeholder="Cari berdasarkan..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="border border-gray-300 rounded-lg pl-10 pr-4 py-2 min-w-[200px]"
            />
          </div>
        </div> */}
          </div>

          {/* Status Keberangkatan Badge */}
          <div className="flex flex-col gap-1 w-full lg:w-auto">
            <label className="text-sm text-gray-600">Status Keberangkatan</label>
            <div className="flex items-center min-h-[42px] w-full sm:w-auto">
              {data?.status === "depart" && <span className="w-full sm:w-auto text-center px-4 py-2 border-2 border-[#15D77C] text-[#15D77C] rounded-full text-sm font-medium">● Berangkat</span>}
              {data?.status === "full" && <span className="w-full sm:w-auto text-center px-4 py-2 border-2 border-[#057CAF] text-[#057CAF] rounded-full text-sm font-medium">● Penuh</span>}
              {data?.status === "pending" && <span className="w-full sm:w-auto text-center px-4 py-2 border-2 border-[#F5A623] text-[#F5A623] rounded-full text-sm font-medium">● Menunggu Kuota</span>}
              {data?.status === "cancel" && <span className="w-full sm:w-auto text-center px-4 py-2 border-2 border-[#FF3D00] text-[#FF3D00] rounded-full text-sm font-medium">● Batal</span>}
              {data?.status === "done" && <span className="w-full sm:w-auto text-center px-4 py-2 border-2 border-[#9EA2AE] text-[#9EA2AE] rounded-full text-sm font-medium">● Selesai</span>}
              {!data?.status && <span className="w-full sm:w-auto text-center px-4 py-2 border-2 border-gray-300 text-gray-600 rounded-full text-sm font-medium">-</span>}
            </div>
          </div>
        </div>

        {/* Trip Info */}
        <div className="mt-4 sm:mt-6 bg-gray-50 p-4 rounded-lg grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Nama Trip</span>
            <span className="font-semibold text-sm sm:text-base break-words">{data?.trip?.title || "-"}</span>
          </div>
          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Tanggal Trip</span>
            <span className="font-semibold text-sm sm:text-base">{data?.date ? dayjs(data.date).format("DD-MM-YYYY") : "-"}</span>
          </div>

          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Tanggal Berakhir Trip</span>
            <span className="font-semibold text-sm sm:text-base">
              {data?.date
                ? dayjs(data.date)
                    .add(data?.trip?.days - 1, "days")
                    .format("DD-MM-YYYY")
                : "-"}
            </span>
          </div>

          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Durasi Trip</span>
            <span className="font-semibold text-sm sm:text-base">{data?.trip?.days} hari</span>
          </div>
          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Jenis Trip</span>
            <span className="font-semibold text-sm sm:text-base">{data?.trip?.type === "open" ? "Open Trip" : "Private Trip"}</span>
          </div>
          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Total Peserta</span>
            <span className="font-semibold text-sm sm:text-base">{participantCounts.total}</span>
          </div>
        </div>

        {/* Total Summary Cards */}
        <div className="mt-4 sm:mt-6 grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div className="bg-white border-2 border-gray-200 p-4 rounded-lg">
            <div className="text-xs sm:text-sm text-gray-600 mb-2">Total All CMS</div>
            <div className="text-xl sm:text-2xl font-bold text-gray-900 break-words">{formatRupiah(totals.totalAllCMS)}</div>
          </div>

          <div className="bg-white border-2 border-gray-200 p-4 rounded-lg">
            <div className="text-xs sm:text-sm text-gray-600 mb-2">Total Non-Apps</div>
            <div className="text-xl sm:text-2xl font-bold text-gray-900 break-words">{formatRupiah(totals.totalNonApps)}</div>
          </div>
        </div>

        {/* Summary Cards */}
        <div className="mt-4 sm:mt-6 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          <div className="bg-white border-2 border-gray-200 p-4 rounded-lg">
            <div className="text-xs sm:text-sm text-gray-600 mb-2">Total CMS (Apps)</div>
            <div className="text-xl sm:text-2xl font-bold text-gray-900 break-words">{formatRupiah(totals.totalCMS)}</div>
            <div className="text-xs text-gray-500 mt-1">Data dari data CMS</div>
          </div>

          <div className="bg-white border-2 border-gray-200 p-4 rounded-lg">
            <div className="text-xs sm:text-sm text-gray-600 mb-2">Total Xendit</div>
            <div className="text-xl sm:text-2xl font-bold text-gray-900 break-words">{formatRupiah(totals.totalXendit)}</div>
            <div className="text-xs text-gray-500 mt-1">Data dari data xendit</div>
          </div>

          <div className={`border-2 ${totals.selisih !== 0 ? "bg-[#FFD604] " : "border-gray-200"} p-4 rounded-lg`}>
            <div className="flex items-center gap-2 mb-2 justify-between">
              <div className="text-xs sm:text-sm text-gray-600">Selisih</div>
              {totals.selisih !== 0 && (
                <div className="p-2 bg-red-300 rounded-full">
                  <AlertTriangle className="w-4 h-4 text-red-600" />
                </div>
              )}
            </div>
            <div className={`text-xl sm:text-2xl font-bold ${totals.selisih !== 0 ? "text-yellow-600" : "text-gray-900"} break-words`}>+{formatRupiah(totals.selisih)}</div>
            <div className="text-xs text-gray-500 mt-1">{totals.selisih === 0 ? "Tidak ada fee" : "Ada perbedaan data"}</div>
          </div>
        </div>

        {/* Booking Details - Each booking with participants and transaction details */}
        <div className="mt-6 sm:mt-8">
          {filteredBookings.map((booking: any, index: number) => (
            <div key={index} className="mb-8">
              {/* Booking Header */}
              <div className="flex items-center gap-2 mb-4">
                <div className="flex items-center gap-2 flex-wrap">
                  <span className="font-semibold text-sm sm:text-base">{booking.user?.name}</span>
                  {booking.user?.phone && (
                    <>
                      <span className="text-gray-400 hidden sm:inline">•</span>
                      <span className="text-xs sm:text-sm text-gray-600 w-full sm:w-auto">{booking.user?.phone}</span>
                    </>
                  )}
                </div>
              </div>

              {/* Participants Table for this booking */}
              <div className="mb-4 overflow-x-auto">
                {/* Participants Count Summary */}
                <div className="border border-gray-200 rounded-t-xl px-4 py-3 flex flex-col gap-3">
                  <div className="flex flex-col lg:flex-row justify-between w-full gap-3">
                    <div className="flex items-center gap-2">
                      <span className="text-xs sm:text-sm text-gray-600">Peserta :</span>
                      <span className="font-bold text-sm sm:text-base">{booking.bookingParticipants?.length || 0} Orang</span>
                    </div>

                    <div className="flex flex-wrap items-center gap-3">
                      <div className="flex items-center gap-1 sm:gap-2">
                        <div className="w-2 h-2 rounded-full bg-[#15D77C] flex-shrink-0"></div>
                        <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "depart").length || 0} Berangkat</span>
                      </div>
                      <div className="flex items-center gap-1 sm:gap-2">
                        <div className="w-2 h-2 rounded-full bg-[#F5A623] flex-shrink-0"></div>
                        <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "pending").length || 0} Menunggu</span>
                      </div>
                      <div className="flex items-center gap-1 sm:gap-2">
                        <div className="w-2 h-2 rounded-full bg-[#057CAF] flex-shrink-0"></div>
                        <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "reschedule").length || 0} Reschedule</span>
                      </div>
                      <div className="flex items-center gap-1 sm:gap-2">
                        <div className="w-2 h-2 rounded-full bg-[#FF3D00] flex-shrink-0"></div>
                        <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "refund").length || 0} Refund</span>
                      </div>
                      <div className="flex items-center gap-1 sm:gap-2">
                        <div className="w-2 h-2 rounded-full bg-[#F5A623] flex-shrink-0"></div>
                        <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "move").length || 0} Pindah Destinasi</span>
                      </div>
                      <div className="flex items-center gap-1 sm:gap-2">
                        <div className="w-2 h-2 rounded-full bg-[#9EA2AE] flex-shrink-0"></div>
                        <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "cancel").length || 0} Batal</span>
                      </div>
                    </div>
                  </div>
                </div>

                {/* Table - Horizontal scroll on mobile */}
                <div className="overflow-x-auto">
                  <table className="min-w-full border-collapse text-[#383b46]">
                    <thead>
                      <tr className="bg-[#E9F5FF]">
                        <th className="px-3 sm:px-4 py-3 text-center text-xs sm:text-sm font-semibold whitespace-nowrap">No</th>
                        <th className="px-3 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap">Nama Peserta</th>
                        <th className="px-3 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap">No Hp</th>
                        <th className="px-3 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap">Tanggal Order</th>
                        <th className="px-3 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap">Status</th>
                        <th className="px-3 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap">Notes</th>
                        <th className="px-3 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap"></th>
                      </tr>
                    </thead>
                    <tbody>
                      {booking.bookingParticipants?.map((bp: any, participantIdx: number) => {
                        return (
                          <tr key={participantIdx} className="hover:bg-gray-50">
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm">
                              <div className="flex justify-center items-center">{participantIdx === 0 ? <div className="bg-[#0097D8] text-white rounded-full w-7 h-7 sm:w-8 sm:h-8 flex items-center justify-center font-bold text-xs sm:text-sm">{participantIdx + 1}</div> : participantIdx + 1}</div>
                            </td>
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm">
                              <div className="flex flex-col items-start gap-2">
                                <span className="break-words">{bp.participant?.name}</span>
                                {bp.label && labelChip(bp.label)}
                              </div>
                            </td>
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm">{bp.participant?.phone || "-"}</td>
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm whitespace-nowrap">{booking.createdAt ? dayjs(booking.createdAt).format("DD-MM-YYYY HH:mm") : "-"}</td>
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm">{renderParticipantStatusBadge(bp.departStatus || "pending")}</td>
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm">{bp.departStatusReason || "-"}</td>
                            <td className="px-3 sm:px-4 py-3 text-xs sm:text-sm"></td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              </div>

              {/* Transaction Details Section */}
              <div className="bg-gray-100 p-4 sm:p-6 rounded-lg border-gray-300">
                <div className="flex flex-col lg:flex-row w-full gap-6 lg:gap-12">
                  {/* Left Column - Payment Details */}
                  <div className="w-full lg:w-1/2">
                    <h3 className="font-semibold text-base sm:text-lg mb-3">Detail Pembayaran</h3>

                    {/* Additional Items */}
                    <div className="rounded-lg mb-4">
                      <h4 className="font-semibold text-sm sm:text-base mb-2">Additional Item</h4>
                      {booking.additional_order && booking.additional_order.length > 0 ? (
                        booking.additional_order.map((item: any, itemIdx: number) => {
                          const additionalPrice = booking?.orderDetail?.find((od: any) => od?.id?.split("additional-")[1] === String(item.additionalId))?.price || booking?.payment?.[0]?.rawResponse?.items?.find((paymentItem: any) => paymentItem.name === item.name)?.price || 0;

                          return (
                            <div key={itemIdx} className="flex flex-col sm:flex-row sm:items-center py-1 gap-1 sm:gap-2">
                              <span className="text-xs sm:text-sm w-full sm:w-56 break-words">
                                {item.name} (x{item.quantity})
                              </span>
                              <span className="hidden sm:inline">:</span>
                              <span className="text-xs sm:text-sm font-semibold">{formatRupiah(additionalPrice * item.quantity)}</span>
                            </div>
                          );
                        })
                      ) : (
                        <div className="text-xs sm:text-sm text-gray-500">-</div>
                      )}
                    </div>

                    {/* Price Breakdown */}
                    <div className="space-y-2 mb-4">
                      <h4 className="font-semibold text-sm sm:text-base mb-2">Harga Utama</h4>

                      <div className="flex flex-col sm:flex-row sm:items-center py-1 gap-1 sm:gap-2">
                        <span className="text-xs sm:text-sm w-full sm:w-56 break-words">Harga Normal - Dewasa (x{booking.slots})</span>
                        <span className="hidden sm:inline">:</span>
                        <span className="text-xs sm:text-sm font-semibold">{formatRupiah(parseInt(renderPrice(booking?.payment[0]?.rawResponse?.items, booking?.orderDetail !== null ? booking?.orderDetail[0]?.price : 0)) * booking.slots)}</span>
                      </div>

                      {booking.source.name === "Aplikasi" && (
                        <div className="flex flex-col sm:flex-row sm:items-center py-1 gap-1 sm:gap-2">
                          <span className="text-xs sm:text-sm w-full sm:w-56 break-words">Kode Unik</span>
                          <span className="hidden sm:inline">:</span>
                          <span className="text-xs sm:text-sm font-semibold">{formatRupiah(booking?.payment[0]?.rawResponse?.items?.find((i: any) => i.name === "Unique number")?.price)}</span>
                        </div>
                      )}

                      {booking.promoDiscountAmount && booking.promoDiscountAmount > 0 ? (
                        <div className="flex flex-col sm:flex-row sm:items-center py-1 gap-1 sm:gap-2">
                          <span className="text-xs sm:text-sm w-full sm:w-56 break-words">Promo</span>
                          <span className="hidden sm:inline">:</span>
                          <span className="text-xs sm:text-sm font-semibold">-{formatRupiah(booking.promoDiscountAmount)}</span>
                        </div>
                      ) : null}

                      {/* Price Change Reason Section */}
                      {priceChangeReasons[booking.id] && (
                        <div className="mt-4 pt-4 border-t border-gray-200">
                          <button
                            onClick={() =>
                              setExpandedPriceReasons((prev) => ({
                                ...prev,
                                [booking.id]: !prev[booking.id],
                              }))
                            }
                            className="flex items-center gap-2 text-blue-600 hover:text-blue-800 text-xs sm:text-sm font-medium"
                          >
                            {expandedPriceReasons[booking.id] ? <ChevronUp size={16} /> : <ChevronDown size={16} />}
                            Lihat Alasan Perubahan Harga
                          </button>

                          {expandedPriceReasons[booking.id] && (
                            <div className="mt-3 bg-blue-50 border border-blue-200 rounded-lg p-3 sm:p-4">
                              <h5 className="font-semibold text-xs sm:text-sm mb-2 text-blue-900">Detail Perubahan Harga</h5>
                              <div className="space-y-2 text-xs sm:text-sm">
                                <div className="flex flex-col sm:flex-row gap-1 sm:gap-2">
                                  <span className="text-gray-600 w-full sm:w-32">Jenis Harga:</span>
                                  <span className="font-medium break-words">
                                    {priceChangeReasons[booking.id].priceField === "price" && "Harga Normal"}
                                    {priceChangeReasons[booking.id].priceField === "basePrice" && "Harga Dasar"}
                                    {priceChangeReasons[booking.id].priceField === "promoPrice" && "Harga Promo"}
                                    {priceChangeReasons[booking.id].priceField === "otaPrice" && "Harga OTA"}
                                    {priceChangeReasons[booking.id].priceField === "agentPrice" && "Harga Agen"}
                                    {priceChangeReasons[booking.id].priceField === "marketplacePrice" && "Harga Marketplace"}
                                  </span>
                                </div>
                                <div className="flex flex-col sm:flex-row gap-1 sm:gap-2">
                                  <span className="text-gray-600 w-full sm:w-32">Harga Awal:</span>
                                  <span className="font-medium break-words">{priceChangeReasons[booking.id].oldPrice ? formatRupiah(priceChangeReasons[booking.id].oldPrice) : "Rp 0"}</span>
                                </div>
                                <div className="flex flex-col sm:flex-row gap-1 sm:gap-2">
                                  <span className="text-gray-600 w-full sm:w-32">Harga Final:</span>
                                  <span className="font-medium text-green-600 break-words">{priceChangeReasons[booking.id].newPrice ? formatRupiah(priceChangeReasons[booking.id].newPrice) : "Rp 0"}</span>
                                </div>
                                <div className="flex flex-col sm:flex-row gap-1 sm:gap-2">
                                  <span className="text-gray-600 w-full sm:w-32">Alasan:</span>
                                  <span className="font-medium text-gray-900 break-words">{priceChangeReasons[booking.id].reason}</span>
                                </div>
                                <div className="flex flex-col sm:flex-row gap-1 sm:gap-2">
                                  <span className="text-gray-600 w-full sm:w-32">Diubah Oleh:</span>
                                  <span className="text-gray-700 break-words">{priceChangeReasons[booking.id].changedByUser?.name || "-"}</span>
                                </div>
                                <div className="flex flex-col sm:flex-row gap-1 sm:gap-2">
                                  <span className="text-gray-600 w-full sm:w-32">Tanggal:</span>
                                  <span className="text-gray-700 break-words">{dayjs(priceChangeReasons[booking.id].createdAt).format("DD-MM-YYYY HH:mm")}</span>
                                </div>
                              </div>
                            </div>
                          )}
                        </div>
                      )}
                    </div>
                  </div>

                  {/* Right Column - Transaction Proof */}
                  <div className="w-full lg:w-1/2">
                    <h3 className="font-semibold text-base sm:text-lg mb-3">Bukti Transaksi</h3>

                    {/* Payment Proof */}
                    <div className="rounded-lg mb-4">
                      <div className="flex flex-col sm:flex-row sm:items-center py-1 gap-1 sm:gap-2">
                        <span className="text-xs sm:text-sm w-full sm:w-44">Metode Pembayaran</span>
                        <span className="hidden sm:inline">:</span>
                        <span className="text-xs sm:text-sm font-semibold break-words">{booking.payment?.[0]?.method}</span>
                      </div>
                      <div className="flex flex-col sm:flex-row sm:items-center py-1 gap-1 sm:gap-2">
                        <span className="text-xs sm:text-sm w-full sm:w-44">Source Pembelian</span>
                        <span className="hidden sm:inline">:</span>
                        <div className="bg-brand-500 text-white px-2 py-1 rounded text-xs sm:text-sm w-fit">{booking.source?.name}</div>
                      </div>

                      {booking.source.name !== "Aplikasi" && (
                        <div className="flex flex-col sm:flex-row py-3 gap-2 sm:items-start">
                          <span className="text-xs sm:text-sm w-full sm:w-44 flex-none">Bukti Transaksi</span>
                          <span className="hidden sm:inline">:</span>
                          <div className="flex flex-col sm:flex-row items-start gap-3 w-full">
                            {booking.paymentProof?.map((proof: any, proofIdx: number) => (
                              <div key={proofIdx} className="flex items-center gap-2 w-full sm:w-auto">
                                <img onClick={() => handleShowBukti(proof.url)} src={proof.url} alt={proof.url} className="max-w-[35px] object-fit cursor-pointer hover:opacity-80 transition-opacity" />
                                <div className="flex flex-col gap-1">
                                  <span className="text-xs sm:text-sm break-words">{proof.note ?? "-"}</span>
                                </div>
                              </div>
                            ))}
                          </div>
                        </div>
                      )}
                    </div>
                  </div>
                </div>

                <div className="border-t border-gray-200 w-full py-4"></div>

                {/* Total Transaction */}
                <div className="mt-2">
                  <h4 className="font-semibold text-sm sm:text-base mb-3">Total Transaksi</h4>
                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
                    <div className="flex flex-col">
                      <span className="text-xs text-gray-600 mb-1">CMS Amount</span>
                      <span className="text-sm sm:text-base font-bold break-words">{formatRupiah(booking.finalPrice ?? booking.totalPrice ?? 0)}</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-xs text-gray-600 mb-1">Xendit Vat</span>
                      <span className="text-sm sm:text-base font-bold break-words">{booking.source?.name === "Aplikasi" ? formatRupiah(booking.xenditVat) : "-"}</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-xs text-gray-600 mb-1">Xendit Fee</span>
                      <span className="text-sm sm:text-base font-bold break-words">{booking.source?.name === "Aplikasi" ? formatRupiah(booking.xenditFee) : "-"}</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-xs text-gray-600 mb-1">Xendit Amount</span>
                      <span className="text-sm sm:text-base font-bold break-words">{booking.source?.name === "Aplikasi" ? formatRupiah(booking.xenditNetAmount ?? booking.finalPrice ?? booking.totalPrice ?? 0) : "-"}</span>
                    </div>
                    <div className="flex flex-col">
                      <span className="text-xs text-gray-600 mb-1">Selisih</span>
                      <span className={`text-sm sm:text-base font-bold ${booking.source?.name === "Aplikasi" && booking.xenditFee ? "text-red-600" : "text-green-600"}`}>
                        {booking.source?.name === "Aplikasi" && booking.xenditFee ? (
                          <div className="flex items-center gap-2 flex-wrap">
                            <AlertTriangle className="w-4 h-4 text-red-600 flex-shrink-0" />
                            <span>Tidak Match</span>
                          </div>
                        ) : (
                          <div className="flex items-center gap-2 flex-wrap">
                            <CheckCircle className="w-4 h-4 text-green-600 flex-shrink-0" />
                            <span>Match</span>
                          </div>
                        )}
                      </span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Total Transaksi */}
        <div className="mt-6 bg-gray-100 p-4 sm:p-6 rounded-lg">
          <h2 className="text-lg sm:text-xl font-semibold mb-4">Total Transaksi</h2>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 sm:gap-6">
            <div className="flex flex-col">
              <span className="text-xs sm:text-sm text-gray-600 mb-1">Total CMS Amount</span>
              <span className="text-base sm:text-lg font-bold break-words">{formatRupiah(totals.totalCMS)}</span>
            </div>
            <div className="flex flex-col">
              <span className="text-xs sm:text-sm text-gray-600 mb-1">Total Xendit Amount</span>
              <span className="text-base sm:text-lg font-bold break-words">{formatRupiah(totals.totalXendit)}</span>
            </div>
            <div className="flex flex-col">
              <span className="text-xs sm:text-sm text-gray-600 mb-1">Total Fee Xendit</span>
              <span className={`text-base sm:text-lg font-bold ${totals.selisih !== 0 ? "text-yellow-600" : "text-gray-900"} break-words`}>{formatRupiah(totals.selisih)}</span>
            </div>
          </div>
        </div>
      </div>

      {/* Bukti Transaksi Modal */}
      <Transition appear show={showBuktiTransaksiModal} as={Fragment}>
        <Dialog as="div" className="relative z-99" onClose={() => setShowBuktiTransaksiModal(false)}>
          <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
            <div className="fixed inset-0 bg-black/25" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-2 sm:p-4 text-center">
              <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
                <Dialog.Panel className="w-full max-w-md transform overflow-hidden rounded-2xl bg-white p-4 sm:p-6 text-left align-middle shadow-xl transition-all">
                  <div className="mt-2 flex justify-center">
                    <img src={selectedImage} className="max-w-full max-h-[70vh] sm:max-h-[35rem] object-contain" alt="Bukti Transaksi" />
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
