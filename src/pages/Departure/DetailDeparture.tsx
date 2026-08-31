import { Link, useNavigate, useParams } from "react-router";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import { useDepartureById } from "../../services/departure/use-departure-detail";
import dayjs from "dayjs";
import React, { useState, useMemo, Fragment, useEffect } from "react";
import { formatRupiah } from "../../utils/format-rupiah";
import { AlertTriangle, Check, CheckCircle, Pencil, Edit, ChevronsUpDown, CheckIcon, Trash, Save, Copy, X, Eye } from "lucide-react";
import PageTitle from "../../components/common/PageTitle";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Dialog, Transition, Listbox } from "@headlessui/react";
import { useUpdateParticipantStatus } from "../../services/bookings/use-update-participant-status";
import toast from "react-hot-toast";
import { CrewModal } from "./components/CrewModal";
import { Crew } from "../Crew/type";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";
import { useAuth } from "../../context/AuthContext";
import { ChangeStatusModal } from "./components/ChangeStatusModal";
import Button from "../../components/ui/button/Button";
import PriceHistoryTable from "../../components/tables/PriceHistoryTable";

interface SelectProps {
  id: string;
  label: string;
}

const statuses = [
  { id: "depart", label: "Berangkat" },
  { id: "full", label: "Penuh" },
  { id: "pending", label: "Menunggu Kuota" },
  { id: "cancel", label: "Batal" },
  { id: "done", label: "Selesai" },
];

function StatusDropdown({ selected, onChangeStatus, seeOnly }: { selected?: SelectProps; onChangeStatus: (val: any) => void; seeOnly: boolean }) {
  const renderBadge = (id: string) => {
    switch (id) {
      case "depart":
        return <div className="w-2 h-2 rounded-full bg-[#15D77C]" />;
      case "full":
        return <div className="w-2 h-2 rounded-full bg-[#23b3f1]" />;
      case "pending":
        return <div className="w-2 h-2 rounded-full bg-[#D7BD15]" />;
      case "cancel":
        return <div className="w-2 h-2 rounded-full bg-[#FF3D00]" />;
      case "done":
        return <div className="w-2 h-2 rounded-full bg-[#9EA2AE]" />;
      default:
        return <div className="w-2 h-2 rounded-full bg-[#9EA2AE]" />;
    }
  };

  return (
    <Listbox disabled={seeOnly} value={selected} onChange={onChangeStatus}>
      <div className="relative mt-1">
        <Listbox.Button className={`w-56 relative cursor-default rounded-lg bg-white py-2 pl-3 pr-10 text-left shadow-md focus:outline-none focus-visible:border-indigo-500 focus-visible:ring-2 focus-visible:ring-white/75 focus-visible:ring-offset-2 focus-visible:ring-offset-orange-300 sm:text-sm ${seeOnly ? "cursor-not-allowed" : "cursor-pointer"}`}>
          <span className="flex items-center gap-2">
            {renderBadge(selected?.id ?? "")}
            {selected?.label}
          </span>
          <span className="pointer-events-none absolute inset-y-0 right-0 flex items-center pr-2">
            <ChevronsUpDown className="h-5 w-5 text-gray-400" aria-hidden="true" />
          </span>
        </Listbox.Button>
        <Transition as={Fragment} leave="transition ease-in duration-100" leaveFrom="opacity-100" leaveTo="opacity-0">
          <Listbox.Options className="absolute overflow-y-auto z-10 mt-1 max-h-60 w-full rounded-md bg-white py-1 text-base shadow-lg ring-1 ring-black/5 focus:outline-none sm:text-sm">
            {statuses.map((status, statusIdx) => (
              <Listbox.Option key={statusIdx} className={({ active }) => `relative cursor-default select-none py-2 pl-10 pr-4 ${active ? "bg-amber-100 text-amber-900" : "text-gray-900"}`} value={status}>
                {({ selected }) => (
                  <>
                    <span className={`flex items-center gap-2 ${selected ? "font-medium" : "font-normal"}`}>
                      {renderBadge(status.id)}
                      {status.label}
                    </span>
                    {selected ? (
                      <span className="absolute inset-y-0 left-0 flex items-center pl-3 text-amber-600">
                        <Check className="h-5 w-5" aria-hidden="true" />
                      </span>
                    ) : null}
                  </>
                )}
              </Listbox.Option>
            ))}
          </Listbox.Options>
        </Transition>
      </div>
    </Listbox>
  );
}

export default function DetailDeparture() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { logout } = useAuth();
  const { permissions } = useStoredPermissions();
  const { data, refetch } = useDepartureById(Number(id));
  const isSalesAdmin = data?.bookings.find((d) => d.source.id === 6);
  const createNewData = {
    tripId: data?.trip?.id,
    tripTitle: data?.trip?.title,
    date: data?.date,
  };
  const { mutate: updateParticipantStatus, isPending: isUpdatingStatus } = useUpdateParticipantStatus();

  const [searchQuery, setSearchQuery] = useState("");
  const [sourceFilter, setSourceFilter] = useState("all");
  const [statusFilter, setStatusFilter] = useState("all");
  const [paymentStatusFilter, setPaymentStatusFilter] = useState("all");
  const [statusKeberlangsunganFilter, setStatusKeberlangsunganFilter] = useState("all");
  const [selectedImage, setSelectedImage] = useState("");
  const [showBuktiTransaksiModal, setShowBuktiTransaksiModal] = useState(false);
  const [updatingParticipantId, setUpdatingParticipantId] = useState<number | null>(null);

  // Crew-related state
  const [isOpenCrewModal, setIsOpenCrewModal] = useState(false);
  const [queries, setQueries] = useState<string[]>([]);
  const [resultCrews, setResultCrews] = useState<Record<number, Crew[]>>({});
  const [crews, setCrews] = useState<Crew[]>([
    {
      id: null,
      name: "",
      phone: "",
    },
  ]);

  // Status change state
  const [selected, setSelected] = useState<SelectProps | null>(null);
  const [tempStatus, setTempStatus] = useState<SelectProps | null>(null);
  const [changeStatusModal, setChangeStatusModal] = useState(false);
  const [isLoadingOnSubmitStatus, setIsLoadingOnSubmitStatus] = useState(false);
  const [statusReason, setStatusReason] = useState("");
  const [errorReason, setErrorReason] = useState("");
  const [documentationData, setDocumentationData] = useState([""]);
  const seeOnly = !permissions?.includes("departure.update");
  const canEditBooking = permissions?.includes("booking.update");
  const canCreateBooking = permissions?.includes("booking.create");
  const [selectedBookingId, setSelectedBookingId] = useState<number | null>(null);

  // Participant status change modal state
  const [isOpenParticipantModal, setIsOpenParticipantModal] = useState(false);
  const [participantStatusReason, setParticipantStatusReason] = useState("");
  const [errorParticipantReason, setErrorParticipantReason] = useState("");
  const [selectedParticipantId, setSelectedParticipantId] = useState<number | null>(null);
  const [tempParticipantStatus, setTempParticipantStatus] = useState("");
  const [isLoadingParticipantStatus, setIsLoadingParticipantStatus] = useState(false);
  const [cancelModal, setCancelModal] = useState(false);

  // Price history state
  const [priceHistory, setPriceHistory] = useState<any[]>([]);
  const [loadingPriceHistory, setLoadingPriceHistory] = useState(false);

  useEffect(() => {
    if (data?.documentationLink?.length) {
      setDocumentationData(data?.documentationLink);
    }
  }, [data]);

  useEffect(() => {
    if (data?.status) {
      setSelected(statuses?.find((s) => s?.id === data?.status) ?? null);
    }
  }, [data?.status]);

  // Fetch price history when trip data is available
  useEffect(() => {
    if (data?.trip?.id) {
      setLoadingPriceHistory(true);
      fetch(`${API_URL}/price-change-logs/trip/${data.trip.id}`, {
        headers: {
          Authorization: `Bearer ${getSession()}`,
        },
      })
        .then((res) => res.json())
        .then((response) => {
          setPriceHistory(response.logs || []);
          setLoadingPriceHistory(false);
        })
        .catch((err) => {
          console.error("Error fetching price history:", err);
          setLoadingPriceHistory(false);
        });
    }
  }, [data?.trip?.id]);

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

      // Payment status filter (adminPaymentStatus)
      const paymentStatusMatch = paymentStatusFilter === "all" || booking.adminPaymentStatus === paymentStatusFilter;

      // Status keberlangsungan filter
      const statusKeberlangsunganMatch = statusKeberlangsunganFilter === "all" || booking.departStatus === statusKeberlangsunganFilter;

      return searchMatch && sourceMatch && statusMatch && paymentStatusMatch && statusKeberlangsunganMatch;
    });
  }, [data, searchQuery, sourceFilter, statusFilter, paymentStatusFilter, statusKeberlangsunganFilter]);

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

  const handleShowBukti = (image: string) => {
    setSelectedImage(image);
    setShowBuktiTransaksiModal(true);
  };

  // Initialize crews from data
  useEffect(() => {
    if (!data) return;
    if (data?.crews) {
      setCrews(data.crews);
    }
  }, [data?.crews]);

  // Crew search debounce
  useEffect(() => {
    const handler = setTimeout(() => {
      queries.forEach((query, index) => {
        if (!query?.trim()) return;

        fetch(`${API_URL}/crews?q=${query}`)
          .then((res) => res.json())
          .then((data) => {
            setResultCrews((prev) => ({
              ...prev,
              [index]: data.items,
            }));
          })
          .catch((err) => console.error("fetch crew error", err));
      });
    }, 1000);

    return () => clearTimeout(handler);
  }, [queries]);

  const handleOpenCrewModal = () => {
    setIsOpenCrewModal(true);
  };

  const handleSelectCrew = (crew: Crew, index: number) => {
    setCrews((prev) => {
      const updated = [...prev];
      updated[index] = crew;
      return updated;
    });

    setQueries((prev) => {
      const updated = [...prev];
      updated[index] = "";
      return updated;
    });
  };

  const handleBlurCrew = (index: number) => {
    const selected = crews[index];

    if (!selected) {
      setQueries((prev) => {
        const updated = [...prev];
        updated[index] = "";
        return updated;
      });

      setResultCrews((prev) => ({
        ...prev,
        [index]: [],
      }));
    }
  };

  const onDeleteCrew = (index: number) => {
    const newArr = crews?.filter((_, crewIdx) => crewIdx !== index);
    if (crews?.length > 1) {
      setCrews(newArr);
    }
  };

  const addCrew = () => {
    setCrews([
      ...crews,
      {
        id: null,
        name: "",
        phone: "",
      },
    ]);
  };

  const handleQueryChange = (index: number, value: string) => {
    setQueries((prev) => {
      const updated = [...prev];
      updated[index] = value;
      return updated;
    });
  };

  const onSaveCrews = async () => {
    const payload = {
      crewIds: crews?.map((c) => c.id),
    };
    const res = await fetch(`${API_URL}/departures/crews/${id}`, {
      method: "POST",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Authorization: `Bearer ${getSession()}`,
      },
      body: JSON.stringify(payload),
    });

    const responseData = await res.json();

    if (res.ok) {
      toast.success("Berhasil menyimpan data crew", {
        position: "top-center",
      });
      setTimeout(() => {
        setIsOpenCrewModal(false);
        refetch();
      }, 1000);
    } else {
      if (res.status === 403) {
        logout();
      }
      toast.error(responseData?.error ?? `Gagal menyimpan data crew pada tanggal keberangkatan`, {
        position: "top-center",
      });
    }
  };

  // Initialize status from data
  useEffect(() => {
    if (data?.status) {
      setSelected(statuses?.find((s) => s?.id === data?.status) ?? null);
    }
  }, [data?.status]);

  const onChangeStatus = (val: any, bookingId?: number) => {
    if (val?.id === "depart" && crews.length === 0) {
      toast.error("Crew harus diisi sebelum berangkat.", { position: "top-center" });
      return;
    }
    setChangeStatusModal(true);
    setTempStatus(val);
    if (bookingId) {
      setSelectedBookingId(bookingId);
    } else {
      setSelectedBookingId(null);
      setErrorReason("");
    }
  };

  const onSubmitChangeStatus = async () => {
    const payload = {
      status: tempStatus?.id,
      statusReason,
    };
    setIsLoadingOnSubmitStatus(true);
    try {
      if ((selectedBookingId && statusReason?.length === 0) || (tempStatus?.id === "cancel" && statusReason?.length === 0)) {
        setErrorReason("Alasan pembatalan status wajib diisi!");
        return;
      }

      const url = `${API_URL}/departures/status/${id}`;
      const res = await fetch(url, {
        method: "PUT",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
        body: JSON.stringify(payload),
      });

      const responseData = await res.json();

      if (res.ok) {
        setSelected(tempStatus);
        toast.success("Berhasil mengubah status", {
          position: "top-center",
        });
        setTimeout(() => {
          setStatusReason("");
          setChangeStatusModal(false);
          refetch();
        }, 1000);
      } else {
        if (res.status === 403) {
          logout();
        }
        toast.error(responseData?.error ?? `Gagal mengubah status tanggal keberangkatan`, {
          position: "top-center",
        });
      }
      setIsLoadingOnSubmitStatus(false);
    } catch (error) {
      setIsLoadingOnSubmitStatus(false);
    } finally {
      setIsLoadingOnSubmitStatus(false);
    }
  };

  const handleParticipantStatusChange = (participantId: number, newStatus: string) => {
    // Open modal to optionally provide reason
    setSelectedParticipantId(participantId);
    setTempParticipantStatus(newStatus);
    setParticipantStatusReason("");
    setErrorParticipantReason("");
    setIsOpenParticipantModal(true);
  };

  const onSubmitParticipantStatusChange = () => {
    if (!selectedParticipantId || !tempParticipantStatus) return;

    setIsLoadingParticipantStatus(true);
    setUpdatingParticipantId(selectedParticipantId);

    updateParticipantStatus(
      {
        participantId: selectedParticipantId,
        departStatus: tempParticipantStatus,
        departStatusReason: participantStatusReason || undefined, // Optional reason
      },
      {
        onSuccess: () => {
          toast.success("Status peserta berhasil diupdate");
          refetch();
          setUpdatingParticipantId(null);
          setIsOpenParticipantModal(false);
          setSelectedParticipantId(null);
          setTempParticipantStatus("");
          setParticipantStatusReason("");
          setIsLoadingParticipantStatus(false);
        },
        onError: (error: any) => {
          toast.error(error?.message || "Gagal mengupdate status peserta");
          setUpdatingParticipantId(null);
          setIsLoadingParticipantStatus(false);
        },
      },
    );
  };

  const labelChip = (type: string, bookingHasNoPIC: boolean, participantIdx: number) => {
    if (bookingHasNoPIC && participantIdx === 0) {
      return <span className="p-1 bg-brand-500 text-white rounded-sm text-xs">PIC</span>;
    }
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

  // Docs functions
  const onSaveDocumentation = async () => {
    const payload = {
      links: documentationData,
    };
    const res = await fetch(`${API_URL}/departures/documentation-link/${id}`, {
      method: "PUT",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Authorization: `Bearer ${getSession()}`,
      },
      body: JSON.stringify(payload),
    });

    const data = await res.json();

    if (res.ok) {
      toast.success("Berhasil menyimpan data link dokumentasi", {
        position: "top-center",
      });
      setTimeout(() => {
        refetch();
      }, 1000);
    } else {
      if (res.status === 403) {
        logout();
      }
      toast.error(data?.error ?? `Gagal menyimpan data dokumentasi link pada tanggal keberangkatan`, {
        position: "top-center",
      });
    }
  };

  const onChangeDocLink = (e: any, index: number) => {
    const updated = documentationData?.map((doc, docIdx) => {
      if (docIdx === index) {
        return e.target.value;
      }
      return doc;
    });
    setDocumentationData(updated);
  };

  const onDeleteDoc = (index: number) => {
    const deleted = documentationData?.filter((_, docIdx) => docIdx !== index);
    setDocumentationData(deleted);
  };

  const onAddDocLink = () => {
    setDocumentationData((prev) => [...prev, ""]);
  };

  const copyDepartureToClipboard = (departure: any) => {
    // Departure info
    const header = `
    Trip: ${departure.trip.title}
    Tanggal: ${new Date(departure.date).toLocaleDateString("id-ID")}
    Jumlah peserta: ${departure?.bookings?.reduce((sum: any, item: any) => sum + item.bookingParticipants.length, 0)} pax
    `;

    // Bookings
    const bookingText =
      departure.bookings && departure.bookings.length > 0
        ? departure.bookings
            .map((b: any, idx: number) => {
              // Participants
              const participantsText = b.bookingParticipants.map((p: any, i: number) => `${i + 1}. ${p.participant.name} (${p.participant.gender})\n   KTP: ${p.participant.noKtp}\n   Phone: ${p.participant.phone}\n`).join("\n");

              // Additionals
              const additionals = b.additional_order && b.additional_order.length > 0 ? b.additional_order.map((a: any) => `- ${a.name} ${a.quantity}`).join("\n") : "-";
              return `👥 PIC ${idx + 1}, ${additionals}:
${participantsText}`;
            })
            .join("\n")
        : "No bookings yet.";

    // Final message
    const message = `${header}
========================
${bookingText}
`;

    // Copy to clipboard
    navigator.clipboard
      .writeText(message)
      .then(() => {
        toast.success("Data keberangkatan berhasil disalin!", {
          position: "top-center",
        });
      })
      .catch((err) => {
        console.error("Failed to copy: ", err);
      });
  };

  return (
    <>
      <PageBreadcrumb pageTitle="Detail Transaksi" showTitle={false} />
      <div className="bg-white p-4 md:p-6 rounded-lg">
        <PageMeta title="Payment Detail - Travel Buddies Admin Panel" description="View payment details here" />
        <PageTitle
          hasBack
          // backUrl="/departure"
          pageTitle="Detail Keberangkatan"
          rightSlot={
            <div className="hidden sm:flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:gap-4 justify-end w-full sm:w-auto">
              {!seeOnly && (
                <Button onClick={() => copyDepartureToClipboard(data)} variant="outline-blue" className="w-full sm:w-auto text-sm">
                  <Copy className="w-4 h-4" />
                  <span className="ml-2">Salin</span>
                </Button>
              )}
              {canCreateBooking && (
                <Button disabled={!canCreateBooking} onClick={() => navigate(`/departure/new?tripTitle=${createNewData?.tripTitle}&tripId=${createNewData?.tripId}&tripDate=${createNewData?.date}`)} variant="outline-blue" startIcon={<img src="/images/icons/plus.svg" alt="plus" />} className="w-full sm:w-auto text-sm">
                  <span className="hidden sm:inline">Tambah Data Keberangkatan</span>
                  <span className="sm:hidden">Tambah Data</span>
                </Button>
              )}
            </div>
          }
        />

        <div className="sm:hidden flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:gap-4 justify-end w-full sm:w-auto">
          {!seeOnly && (
            <Button onClick={() => copyDepartureToClipboard(data)} variant="outline-blue" className="w-full sm:w-auto text-sm">
              <Copy className="w-4 h-4" />
              <span className="ml-2">Salin</span>
            </Button>
          )}
          {canCreateBooking && (
            <Button disabled={!canCreateBooking} onClick={() => navigate(`/departure/new?tripTitle=${createNewData?.tripTitle}&tripId=${createNewData?.tripId}&tripDate=${createNewData?.date}`)} variant="outline-blue" startIcon={<img src="/images/icons/plus.svg" alt="plus" />} className="w-full sm:w-auto text-sm">
              <span className="hidden sm:inline">Tambah Data Keberangkatan</span>
              <span className="sm:hidden">Tambah Data</span>
            </Button>
          )}
        </div>

        {/* Filters */}
        <div className="mt-6 flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4">
          <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 w-full lg:w-auto">
            <div className="flex flex-col gap-1 w-full sm:w-auto">
              <label className="text-xs sm:text-sm text-gray-600">Source Pembelian</label>
              <select value={sourceFilter} onChange={(e) => setSourceFilter(e.target.value)} className="border border-gray-300 rounded-lg px-3 sm:px-4 py-2 text-sm w-full sm:min-w-[150px]">
                <option value="all">Semua</option>
                <option value="Sales/Admin">Sales/Admin</option>
                <option value="Aplikasi">Aplikasi</option>
                <option value="Agen">Agen</option>
                <option value="OTA">OTA</option>
                <option value="Marketplace">Marketplace</option>
              </select>
            </div>

            <div className="flex flex-col gap-1 w-full sm:w-auto">
              <label className="text-xs sm:text-sm text-gray-600">Status</label>
              <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="border border-gray-300 rounded-lg px-3 sm:px-4 py-2 text-sm w-full sm:min-w-[150px]">
                <option value="all">Semua</option>
                <option value="pending">Menunggu</option>
                <option value="depart">Berangkat</option>
                <option value="reschedule">Reschedule</option>
                <option value="refund">Refund</option>
                <option value="move">Ganti Destinasi</option>
                <option value="cancel">Batal</option>
              </select>
            </div>

            <div className="flex flex-col gap-1 w-full sm:w-auto">
              <label className="text-xs sm:text-sm text-gray-600">Status Pembayaran</label>
              <select value={paymentStatusFilter} onChange={(e) => setPaymentStatusFilter(e.target.value)} className="border border-gray-300 rounded-lg px-3 sm:px-4 py-2 text-sm w-full sm:min-w-[150px]">
                <option value="all">Semua</option>
                <option value="PAID">Lunas</option>
                <option value="UNPAID">Belum Dibayar</option>
                <option value="DP">DP</option>
                <option value="REFUND">Refund</option>
                <option value="CANCEL">Cancel</option>
              </select>
            </div>
          </div>

          <div className="flex flex-col gap-1 w-full lg:w-auto">
            <label className="text-xs sm:text-sm text-gray-600">Status Keberangkatan</label>
            <div className="flex flex-col sm:flex-row items-start sm:items-center gap-2 sm:gap-4">
              <StatusDropdown selected={selected ?? { id: "", label: "" }} onChangeStatus={onChangeStatus} seeOnly={!permissions?.includes("departure.update")} />
              {data?.status === "cancel" && (
                <div onClick={() => setCancelModal(true)} className="flex gap-2 text-blue-500 underline cursor-pointer text-sm">
                  Alasan pembatalan
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Trip Info */}
        <div className="mt-6 bg-gray-50 p-3 sm:p-4 rounded-lg grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Nama Trip</span>
            <span className="font-semibold text-sm sm:text-base">{data?.trip?.title || "-"}</span>
          </div>
          <div className="flex flex-col">
            <span className="text-xs sm:text-sm text-gray-600">Tanggal Trip</span>
            <span className="font-semibold text-sm sm:text-base">{data?.date ? dayjs(data.date).format("DD-MM-YYYY") : "-"}</span>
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

        {/* Crew Info */}
        <div className="mt-3 bg-gray-50 p-3 sm:p-4 rounded-lg flex flex-col lg:flex-row items-start lg:items-center justify-between gap-4 w-full lg:w-[60%]">
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4 flex-1 w-full">
            <div className="flex flex-col">
              <span className="text-xs sm:text-sm text-gray-600">Nama Crew</span>
              <span className="font-semibold text-sm sm:text-base break-words">{data?.crews && data.crews.length > 0 ? data.crews.map((c) => c.name).join(", ") : "-"}</span>
            </div>
            <div className="flex flex-col">
              <span className="text-xs sm:text-sm text-gray-600">Jenis Penanganan</span>
              <span className="font-semibold text-sm sm:text-base">{data?.departureType || "-"}</span>
            </div>
            <div className="flex flex-col">
              <span className="text-xs sm:text-sm text-gray-600">No Handphone</span>
              <span className="font-semibold text-sm sm:text-base break-words">{data?.crews && data.crews.length > 0 ? data.crews.map((c) => c.phone).join(", ") : "-"}</span>
            </div>
          </div>
          {permissions?.includes("departure.update") && (
            <Button onClick={handleOpenCrewModal} variant="outline-blue" className="w-full sm:w-auto">
              <Edit size={16} />
              <span className="ml-2">Edit</span>
            </Button>
          )}
        </div>

        {/* Price History Section */}
        <div className="mt-6 bg-white border border-gray-200 rounded-lg p-4 sm:p-6">
          <h3 className="text-base sm:text-lg font-semibold mb-4">Riwayat Perubahan Harga</h3>
          {loadingPriceHistory ? (
            <div className="text-center py-8 text-gray-500 text-sm sm:text-base">Memuat riwayat harga...</div>
          ) : (
            <div className="overflow-x-auto -mx-4 sm:mx-0">
              <div className="inline-block min-w-full align-middle px-4 sm:px-0">
                <PriceHistoryTable logs={priceHistory} />
              </div>
            </div>
          )}
        </div>

        {/* Booking Details - Each booking with participants and transaction details */}
        <div className="mt-8">
          {filteredBookings.map((booking: any, index: number) => {
            return (
              <div key={index} className="mb-8">
                {/* Booking Header */}
                <div className="flex flex-col sm:flex-row items-start sm:items-center gap-2 mb-4">
                  <div className="flex items-center gap-2 flex-wrap">
                    <span className="font-semibold text-sm sm:text-base">{booking.user?.name}</span>
                    {booking.user?.phone && (
                      <>
                        <span className="text-gray-400">•</span>
                        <span className="text-xs sm:text-sm text-gray-600">{booking.user?.phone}</span>
                      </>
                    )}
                  </div>
                </div>

                {/* Participants Table for this booking */}
                <div className="mb-4 overflow-x-auto -mx-4 sm:mx-0">
                  <div className="inline-block min-w-full align-middle">
                    {/* Participants Count Summary */}
                    <div className="border border-gray-200 rounded-t-xl px-3 sm:px-4 py-2 flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4 min-w-max sm:min-w-0">
                      <div className="flex flex-col sm:flex-row justify-between w-full gap-3 sm:gap-2">
                        <div className="flex items-center gap-2">
                          <span className="text-xs sm:text-sm text-gray-600">Peserta :</span>
                          <span className="font-bold text-sm sm:text-base">{booking.bookingParticipants?.length || 0} Orang</span>
                        </div>

                        <div className="flex flex-wrap items-center gap-2 sm:gap-3">
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <div className="w-2 h-2 rounded-full bg-[#15D77C]"></div>
                            <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "depart").length || 0} Berangkat</span>
                          </div>
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <div className="w-2 h-2 rounded-full bg-[#F5A623]"></div>
                            <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "pending").length || 0} Menunggu</span>
                          </div>
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <div className="w-2 h-2 rounded-full bg-[#057CAF]"></div>
                            <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "reschedule").length || 0} Reschedule</span>
                          </div>
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <div className="w-2 h-2 rounded-full bg-[#FF3D00]"></div>
                            <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "refund").length || 0} Refund</span>
                          </div>
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <div className="w-2 h-2 rounded-full bg-[#F5A623]"></div>
                            <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "move").length || 0} Pindah Destinasi</span>
                          </div>
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <div className="w-2 h-2 rounded-full bg-[#9EA2AE]"></div>
                            <span className="text-xs sm:text-sm whitespace-nowrap">{booking.bookingParticipants?.filter((bp: any) => (bp.departStatus || "pending") === "cancel").length || 0} Batal</span>
                          </div>
                        </div>
                      </div>
                    </div>

                    <div className="overflow-x-auto">
                      <table className="min-w-full border-collapse text-[#383b46]">
                        <thead>
                          <tr className="bg-[#E9F5FF]">
                            <th className="px-2 sm:px-4 py-3 text-center text-xs sm:text-sm font-semibold whitespace-nowrap w-12 sm:w-16">No</th>
                            <th className="px-2 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap min-w-[120px] sm:min-w-[150px]">Nama Peserta</th>
                            <th className="px-2 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap min-w-[100px] sm:min-w-[120px]">No Hp</th>
                            <th className="px-2 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap min-w-[140px] sm:min-w-[160px]">Tanggal Order</th>
                            <th className="px-2 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap min-w-[200px] sm:min-w-[250px]">Email</th>
                            <th className="px-2 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap min-w-[110px] sm:min-w-[130px]">Status</th>
                            <th className="px-2 sm:px-4 py-3 text-left text-xs sm:text-sm font-semibold whitespace-nowrap min-w-[100px] sm:min-w-[120px]">Notes</th>
                            <th className="px-2 sm:px-4 py-3 text-center text-xs sm:text-sm font-semibold whitespace-nowrap w-10 sm:w-auto">Action</th>
                          </tr>
                        </thead>
                        <tbody>
                          {booking.bookingParticipants?.map((bp: any, participantIdx: number) => {
                            const bookingIsAllParticipant = booking.bookingParticipants?.every((bp: any) => bp.label === "participant");
                            return (
                              <tr key={participantIdx} className="hover:bg-gray-50">
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm w-12 sm:w-16">
                                  <div className="flex justify-center items-center">{participantIdx === 0 ? <div className="bg-[#0097D8] text-white rounded-full w-6 h-6 sm:w-8 sm:h-8 flex items-center justify-center font-bold text-xs sm:text-sm">{participantIdx + 1}</div> : participantIdx + 1}</div>
                                </td>
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm min-w-[120px] sm:min-w-[150px]">
                                  <div className="flex flex-col items-start gap-2">
                                    <span className="break-words">{bp.participant?.name}</span>
                                    {bp.label && labelChip(bp.label, bookingIsAllParticipant, participantIdx)}
                                  </div>
                                </td>
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm whitespace-nowrap min-w-[100px] sm:min-w-[120px]">{bp.participant?.phone || "-"}</td>
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm whitespace-nowrap min-w-[140px] sm:min-w-[160px]">{booking.createdAt ? `${dayjs(booking.createdAt).format("DD-MM-YYYY HH:mm")} WIB` : "-"}</td>
                                <td className="px-2 sm:px-4 py-3 text-sm min-w-[200px] sm:min-w-[250px]">
                                  <div className="break-all max-w-[200px] sm:max-w-[250px]">{bp.participant?.email || "-"}</div>
                                </td>
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm min-w-[110px] sm:min-w-[130px]">
                                  <select value={bp.departStatus || "pending"} onChange={(e) => handleParticipantStatusChange(bp.id, e.target.value)} disabled={updatingParticipantId === bp.id || data?.status !== "cancel"} className="border border-gray-300 rounded-lg px-2 sm:px-3 py-1 sm:py-1.5 text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-brand-500 disabled:opacity-50 disabled:cursor-not-allowed w-full">
                                    {data?.status === "cancel" ? (
                                      <>
                                        <option value="reschedule">Reschedule</option>
                                        <option value="refund">Refund</option>
                                        <option value="move">Ganti Destinasi</option>
                                        <option value="cancel">Batal</option>
                                      </>
                                    ) : (
                                      <>
                                        <option value="pending">Menunggu</option>
                                        <option value="depart">Berangkat</option>
                                        <option value="full">Penuh</option>
                                        <option value="done">Selesai</option>
                                        <option value="cancel">Batal</option>
                                      </>
                                    )}
                                  </select>
                                </td>
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm min-w-[100px] sm:min-w-[120px]">
                                  <span className="break-words">{bp.departStatusReason || "-"}</span>
                                </td>
                                <td className="px-2 sm:px-4 py-3 text-xs sm:text-sm w-10 sm:w-auto">
                                  {participantIdx === 0 && (
                                    <Link to={`/departure/${id}/${booking.id}`}>
                                      <button className="bg-white text-brand-500 ring ring-brand-500 rounded-full px-2 sm:px-4 py-1.5 sm:py-2 text-xs sm:text-sm flex items-center justify-center min-w-[36px]" title="Lihat Detail">
                                        <Eye className="w-4 h-4 sm:hidden" />
                                        <span className="hidden sm:inline whitespace-nowrap">Lihat Detail</span>
                                      </button>
                                    </Link>
                                  )}
                                </td>
                              </tr>
                            );
                          })}
                        </tbody>
                      </table>
                    </div>
                  </div>
                </div>

                {/* Transaction Details Section */}
                <div className="bg-gray-100 p-4 sm:p-6 rounded-lg border-gray-300 pt-4">
                  <div className="flex flex-col lg:flex-row w-full gap-6 lg:gap-12">
                    <div className="w-full lg:w-1/2">
                      <h3 className="font-semibold mb-3 text-sm sm:text-base">Detail Pembayaran</h3>

                      {/* Additional Items */}
                      <div className="rounded-lg mb-4">
                        <h4 className="font-semibold mb-2 text-sm">Additional Item</h4>
                        {booking.additional_order && booking.additional_order.length > 0 ? (
                          booking.additional_order.map((item: any, itemIdx: number) => {
                            const additionalPrice = booking?.orderDetail?.find((od: any) => od?.id?.split("additional-")[1] === String(item.additionalId))?.price || booking?.payment?.[0]?.rawResponse?.items?.find((paymentItem: any) => paymentItem.name === item.name)?.price || 0;

                            return (
                              <div key={itemIdx} className="flex flex-col sm:flex-row py-1 gap-1 sm:gap-2">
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
                        <h4 className="font-semibold mb-2 text-sm">Harga Utama</h4>

                        <div className="flex flex-col sm:flex-row text-xs sm:text-sm gap-1 sm:gap-2">
                          <span className="text-xs sm:text-sm w-full sm:w-56 break-words">Harga Normal - Dewasa (x{booking.slots})</span>
                          <span className="hidden sm:inline">:</span>
                          <span className="font-semibold">{formatRupiah(parseInt(renderPrice(booking?.payment[0]?.rawResponse?.items, booking?.orderDetail !== null ? booking?.orderDetail[0]?.price : 0)) * booking.slots)}</span>
                        </div>

                        {booking.source.name === "Aplikasi" && (
                          <div className="flex flex-col sm:flex-row text-xs sm:text-sm gap-1 sm:gap-2">
                            <span className="text-xs sm:text-sm w-full sm:w-56">Kode Unik</span>
                            <span className="hidden sm:inline">:</span>
                            <span className="font-semibold">{formatRupiah(booking?.payment[0]?.rawResponse?.items?.find((i: any) => i.name === "Unique number")?.price)}</span>
                          </div>
                        )}

                        {booking.promoDiscountAmount && booking.promoDiscountAmount > 0 ? (
                          <div className="flex flex-col sm:flex-row text-xs sm:text-sm gap-1 sm:gap-2">
                            <span className="text-xs sm:text-sm w-full sm:w-56">Promo</span>
                            <span className="hidden sm:inline">:</span>
                            <span className="font-semibold">-{formatRupiah(booking.promoDiscountAmount)}</span>
                          </div>
                        ) : null}
                      </div>
                    </div>

                    <div className="w-full lg:w-1/2">
                      <h3 className="font-semibold mb-3 text-sm sm:text-base">Bukti Transaksi</h3>

                      {/* Payment Proof */}
                      <div className="rounded-lg mb-4">
                        <div className="flex flex-col sm:flex-row py-1 gap-1 sm:gap-2">
                          <span className="text-xs sm:text-sm w-full sm:w-44">Metode Pembayaran</span>
                          <span className="hidden sm:inline">:</span>
                          <span className="text-xs sm:text-sm font-semibold">{booking.payment?.[0]?.method}</span>
                        </div>
                        <div className="flex flex-col sm:flex-row py-1 gap-2 items-start sm:items-center">
                          <span className="text-xs sm:text-sm w-full sm:w-44">Source Pembelian</span>
                          <span className="hidden sm:inline">:</span>
                          <div className="flex flex-wrap gap-2">
                            <div className="bg-brand-500 text-white px-2 py-1 rounded text-xs sm:text-sm">{booking.source?.name}</div>
                            {booking.sourcePlatform && <div className={`${booking.sourcePlatform === "android" ? "bg-green-500" : booking.sourcePlatform === "ios" ? "bg-blue-500" : "bg-gray-500"} text-white px-2 py-1 rounded text-xs sm:text-sm`}>{booking.sourcePlatform === "android" ? "Android" : booking.sourcePlatform === "ios" ? "iOS" : booking.sourcePlatform}</div>}
                          </div>
                        </div>

                        {booking.source.name !== "Aplikasi" && (
                          <div className="flex flex-col sm:flex-row py-3 gap-2 items-start sm:items-center">
                            <span className="text-xs sm:text-sm w-full sm:w-44 flex-none">Bukti Transaksi</span>
                            <span className="hidden sm:inline">:</span>
                            <div className="flex flex-wrap items-center gap-2">
                              {booking.paymentProof?.map((proof: any, proofIdx: number) => (
                                <div key={proofIdx} className="flex items-center gap-2">
                                  <img onClick={() => handleShowBukti(proof.url)} src={proof.url} alt={proof.url} className="w-[35px] h-[35px] object-cover cursor-pointer rounded" />
                                  <div className="flex flex-col gap-2">
                                    <span className="text-xs sm:text-sm break-words">{proof.note ?? "-"}</span>
                                  </div>
                                </div>
                              ))}

                              {booking.adminPaymentStatus !== null && (
                                <div className="flex flex-col gap-y-1 shrink-0">
                                  <div className="inline-flex items-center w-fit">
                                    {booking.adminPaymentStatus === "PAID" ? (
                                      <span className="px-2 sm:px-3 py-1 sm:py-1.5 bg-green-100 text-green-700 text-xs sm:text-sm font-semibold rounded-lg border border-green-300 whitespace-nowrap">✓ Lunas</span>
                                    ) : booking.adminPaymentStatus === "UNPAID" ? (
                                      <span className="px-2 sm:px-3 py-1 sm:py-1.5 bg-orange-100 text-orange-700 text-xs sm:text-sm font-semibold rounded-lg border border-orange-300 whitespace-nowrap">✕ Belum Dibayar</span>
                                    ) : booking.adminPaymentStatus === "DP" ? (
                                      <span className="px-2 sm:px-3 py-1 sm:py-1.5 bg-blue-100 text-blue-700 text-xs sm:text-sm font-semibold rounded-lg border border-blue-300 whitespace-nowrap">⊙ DP</span>
                                    ) : booking.adminPaymentStatus === "REFUND" ? (
                                      <span className="px-2 sm:px-3 py-1 sm:py-1.5 bg-yellow-100 text-yellow-700 text-xs sm:text-sm font-semibold rounded-lg border border-yellow-300 whitespace-nowrap">↺ Refund</span>
                                    ) : (
                                      <span className="px-2 sm:px-3 py-1 sm:py-1.5 bg-red-100 text-red-700 text-xs sm:text-sm font-semibold rounded-lg border border-red-300 whitespace-nowrap">✕ Cancel</span>
                                    )}
                                  </div>
                                </div>
                              )}
                            </div>
                          </div>
                        )}
                      </div>
                    </div>
                  </div>

                  <div className="border-t border-gray-200 w-full py-4"></div>

                  {/* Total Transaction */}
                  <div className="">
                    <h4 className="font-semibold mb-3 text-sm sm:text-base">Total Transaksi</h4>
                    <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3 sm:gap-4">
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
                      <div className="flex flex-col col-span-2 sm:col-span-3 lg:col-span-1">
                        <span className="text-xs text-gray-600 mb-1">Selisih</span>
                        <span className={`text-sm sm:text-base font-bold ${booking.source?.name === "Aplikasi" && booking.xenditFee ? "text-red-600" : "text-green-600"}`}>
                          {booking.source?.name === "Aplikasi" && booking.xenditFee ? (
                            <div className="flex items-center gap-2">
                              <AlertTriangle className="w-3 h-3 sm:w-4 sm:h-4 text-red-600 flex-shrink-0" />
                              <span className="text-xs sm:text-sm">Tidak Match</span>
                            </div>
                          ) : (
                            <div className="flex items-center gap-2">
                              <CheckCircle className="w-3 h-3 sm:w-4 sm:h-4 text-green-600 flex-shrink-0" />
                              <span className="text-xs sm:text-sm">Match</span>
                            </div>
                          )}
                        </span>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            );
          })}
        </div>

        {/* Dokumentasi */}
        <div className="mt-6">
          {/* Top section */}
          <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
            <div className="flex flex-col gap-1">
              <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Dokumentasi</h2>
              <p className="mt-1 text-xs sm:text-sm text-gray-600">Harap masukan link dokumentasi ketika trip sudah selesai.</p>
            </div>
            {!seeOnly && (
              <button onClick={onAddDocLink} className="flex items-center gap-2 py-2 sm:py-3 px-3 sm:px-4 text-sm sm:text-base text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto justify-center sm:justify-start whitespace-nowrap">
                <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                <span className="hidden sm:inline">Tambah Link Dokumentasi</span>
                <span className="sm:hidden">Tambah Link</span>
              </button>
            )}
          </div>

          {/* Doc fields */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6 mt-4">
            {documentationData?.map((doc, index) => (
              <div key={index} className="flex flex-col gap-2">
                <label htmlFor={`doc_${index}`} className="text-xs sm:text-sm font-medium">
                  Link Dokumentasi {index + 1}
                </label>
                <div className="flex items-center gap-2">
                  <input onChange={(e) => onChangeDocLink(e, index)} type="text" value={doc} id={`doc_${index}`} className="w-full p-2 border border-[#E5E7EA] rounded-lg text-xs sm:text-sm" placeholder="Masukkan link dokumentasi disini" disabled={seeOnly} />
                  {!seeOnly && (
                    <div onClick={() => onDeleteDoc(index)} className="cursor-pointer bg-[#FFE2E2] p-2 rounded-lg flex-shrink-0">
                      <Trash color="#FF3D00" size={18} className="sm:w-5 sm:h-5" />
                    </div>
                  )}
                </div>
              </div>
            ))}
          </div>

          {/* Save button */}
          {!seeOnly && (
            <div className="flex mt-6 w-full justify-end">
              <button onClick={onSaveDocumentation} className="bg-[#F98500] p-2.5 sm:p-3 text-white rounded-lg flex items-center gap-2 text-xs sm:text-sm w-full sm:w-auto justify-center">
                <Save color="#FFF" size={18} className="sm:w-5 sm:h-5" />
                <span>Simpan Perubahan</span>
              </button>
            </div>
          )}
        </div>
      </div>
      {/* Bukti Transaksi Modal */}
      <Transition appear show={showBuktiTransaksiModal} as={Fragment}>
        <Dialog as="div" className="relative z-99" onClose={() => setShowBuktiTransaksiModal(false)}>
          <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
            <div className="fixed inset-0 bg-black/25" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4 text-center">
              <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
                <Dialog.Panel className="w-full max-w-md transform overflow-hidden rounded-2xl bg-white p-6 text-left align-middle shadow-xl transition-all">
                  <div className="mt-2 flex justify-center">
                    <img src={selectedImage} className="max-h-[35rem]" alt="Bukti Transaksi" />
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>
      {/* Change Status Modal */}
      <ChangeStatusModal
        isOpen={changeStatusModal}
        value={statusReason}
        errorReason={errorReason}
        handleCloseModal={() => setChangeStatusModal(false)}
        handleReasonChange={(e) => {
          setStatusReason(e.target.value);
          if (e.target.value?.length > 0) {
            setErrorReason("");
          }
        }}
        onSubmitChangeStatus={onSubmitChangeStatus}
        isLoadingOnSubmit={isLoadingOnSubmitStatus}
      />
      {/* Participant Status Change Modal */}
      <ChangeStatusModal
        isOpen={isOpenParticipantModal}
        value={participantStatusReason}
        errorReason={errorParticipantReason}
        handleCloseModal={() => setIsOpenParticipantModal(false)}
        handleReasonChange={(e) => {
          setParticipantStatusReason(e.target.value);
          if (e.target.value?.length > 0) {
            setErrorParticipantReason("");
          }
        }}
        onSubmitChangeStatus={onSubmitParticipantStatusChange}
        isLoadingOnSubmit={isLoadingParticipantStatus}
      />
      {/* Crew Modal */}
      <CrewModal crews={crews} handleCloseModal={() => setIsOpenCrewModal(false)} isOpen={isOpenCrewModal} queries={queries} resultCrews={resultCrews} handleBlurCrew={handleBlurCrew} handleSelectCrew={handleSelectCrew} onDeleteCrew={onDeleteCrew} addCrew={addCrew} handleQueryChange={handleQueryChange} onSaveCrews={onSaveCrews} />
      <Transition appear show={cancelModal} as={Fragment}>
        <Dialog as="div" className="relative z-99" onClose={() => setCancelModal(false)}>
          <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
            <div className="fixed inset-0 bg-black/25" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4 text-center">
              <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
                <Dialog.Panel className="w-full max-w-xl transform overflow-hidden rounded-2xl bg-white p-6 text-left align-middle shadow-xl transition-all">
                  <Dialog.Title>
                    <div className="flex justify-between items-center">
                      <h2 className="font-bold text-[20px]">Alasan Pembatalan</h2>
                      <X className="cursor-pointer" onClick={() => setCancelModal(false)} />
                    </div>
                  </Dialog.Title>
                  <div className="mt-4 flex">
                    <p>{data?.statusReason}</p>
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
