import { API_URL } from "../../constants/constants";
import { Combobox } from "@headlessui/react";
import {
  CalendarIcon,
  Check,
  ChevronDown,
  Copy,
  Minus,
  Plus,
  Search,
  ArrowLeft,
  UploadCloud,
  Trash2,
  User,
  Users,
  Mail,
  CreditCard,
  MapPin,
  XCircle,
  Clock,
  Cake,
  Image,
  CheckCircle,
  Building2,
  Wallet,
  Smartphone,
  ChevronRight,
  X,
  Hourglass,
  Star,
  Eye,
  Info,
  ChevronLeft,
  AlertTriangle,
  Calendar,
} from "lucide-react";
import { useEffect, useState, useRef, useCallback } from "react";
import { useNavigate, useLocation } from "react-router";
import toast from "react-hot-toast";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";
import { createBookingAgentSubmission } from "../../services/bookings/use-booking-agent-submissions";
import { useTripList } from "../../services/trips/use-trip-list";
import { getBookingSummary, BookingSummaryResponse } from "../../services/bookings/use-booking-summary";
import { getSession } from "../../utils/session";
import { http } from "../../utils/http";
import { useAuth } from "../../context/AuthContext";
import dayjs from "dayjs";
import "dayjs/locale/id"; // Import locale Indonesia

// Set locale ke Indonesia (lakukan sekali di awal file atau di komponen utama)
dayjs.locale("id");

// ─── Types ───────────────────────────────────────────────────────────────────

interface ParticipantRow {
  name: string;
  phone: string;
  email: string;
  noKtp: string;
  gender: string;
  dateOfBirth: string;
  meetingPoint: string;
  isPic: boolean;
}

interface ParticipantErrors {
  name?: string;
  phone?: string;
  email?: string;
  noKtp?: string;
  meetingPoint?: string;
}

interface AdditionalItem {
  additionalId: number;
  label: string;
  price: number;
  unit: string;
  qty: number;
  isRequired: boolean;
}

interface PaymentMethod {
  id: string;
  label: string;
  image: string;
}

// ─── Step Indicator ──────────────────────────────────────────────────────────

const STEPS = [
  { num: 1, label: "Pilih Trip" },
  { num: 2, label: "Pilih Jadwal" },
  { num: 3, label: "Data Peserta" },
  { num: 4, label: "Pembayaran" },
];

function StepIndicator({ current }: { current: number }) {
  return (
    <div className="bg-white rounded-xl border border-gray-100 shadow-sm p-5 mb-8">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        {/* Steps List */}
        <div className="flex items-center justify-between overflow-x-auto flex-1">
          {STEPS.map((step, idx) => {
            const isCompleted = step.num < current;
            const isActive = step.num === current;

            return (
              <div key={step.num} className="flex items-center flex-1">
                {/* Step circle + label */}
                <div className="flex items-center gap-2.5">
                  <div
                    className={`w-8 h-8 rounded-full flex items-center justify-center text-sm font-semibold shrink-0 transition-all ${
                      isCompleted
                        ? "bg-green-500 text-white"
                        : isActive
                          ? "bg-primary-600 text-white"
                          : "bg-gray-200 text-gray-500"
                    }`}
                  >
                    {isCompleted ? <Check size={16} /> : step.num}
                  </div>
                  <span
                    className={`text-sm font-medium whitespace-nowrap ${
                      isActive ? "text-gray-900" : isCompleted ? "text-gray-600" : "text-gray-400"
                    }`}
                  >
                    {step.label}
                  </span>
                </div>

                {/* Connector line */}
                {idx < STEPS.length - 1 && (
                  <div className={`flex-1 h-[2px] mx-4 ${step.num < current ? "bg-primary-500" : "bg-gray-200"}`} />
                )}
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

function formatRupiah(n: number | undefined | null) {
  if (typeof n !== "number") return "Rp 0";
  return `Rp ${n.toLocaleString("id-ID")}`;
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

function calculateAgentPrice(
  price: number | string | undefined | null,
  commissionPercentage: number | undefined | null,
  _agentPrice?: number | string | undefined | null,
) {
  const basePrice = Number(price || 0);
  if (!basePrice) return 0;
  const pct = Number(commissionPercentage || 0);
  // 1. If agent has commissionPercentage, calculate from trip.price
  if (pct > 0) {
    return Math.round(basePrice * (1 - pct / 100));
  }
  // 2. Fallback to trip.price
  return basePrice;
}

// ─── Counter Component ──────────────────────────────────────────────────────

function Counter({
  value,
  onChange,
  min = 0,
  max,
  size = "sm",
  variant = "default",
  disabledIncrement,
  disabledDecrement,
}: {
  value: number;
  onChange: (v: number) => void;
  min?: number;
  max?: number;
  size?: "sm" | "lg";
  variant?: "default" | "split";
  disabledIncrement?: boolean;
  disabledDecrement?: boolean;
}) {
  const isLg = size === "lg";
  const isSplit = variant === "split";

  if (isSplit) {
    return (
      <div className="flex items-center gap-2">
        <button
          type="button"
          disabled={disabledDecrement || value <= min}
          onClick={() => onChange(Math.max(min, value - 1))}
          className={`disabled:cursor-not-allowed disabled:text-gray-200 disabled:bg-gray-100 ${isLg ? "w-10 h-10 rounded-xl" : "w-7 h-7 rounded-lg"} flex items-center justify-center border border-gray-200 text-gray-500 hover:bg-gray-50 transition-colors bg-white`}
        >
          <Minus size={isLg ? 18 : 12} />
        </button>
        <div className={`${isLg ? "w-8 text-xl" : "w-5 text-xs"} text-center font-semibold text-gray-800`}>{value}</div>
        <button
          type="button"
          disabled={disabledIncrement || (max !== undefined && value >= max)}
          onClick={() => onChange(value + 1)}
          className={`disabled:cursor-not-allowed disabled:text-gray-200 disabled:bg-gray-100 ${isLg ? "w-10 h-10 rounded-xl" : "w-7 h-7 rounded-lg"} flex items-center justify-center border border-gray-200 text-gray-500 hover:bg-gray-50 transition-colors bg-white`}
        >
          <Plus size={isLg ? 18 : 12} />
        </button>
      </div>
    );
  }

  return (
    <div className="flex items-center gap-0">
      <button
        type="button"
        disabled={disabledDecrement || value <= min}
        onClick={() => onChange(Math.max(min, value - 1))}
        className={`disabled:cursor-not-allowed disabled:text-gray-200 ${isLg ? "w-12 h-12 rounded-l-xl" : "w-8 h-8 rounded-l-lg"} flex items-center justify-center border border-gray-200 text-gray-500 hover:bg-gray-50 transition-colors bg-white`}
      >
        <Minus size={isLg ? 18 : 14} />
      </button>
      <div
        className={`${isLg ? "w-16 h-12 text-xl" : "w-10 h-8 text-sm"} flex items-center justify-center border-t border-b border-gray-200 font-semibold text-gray-800 bg-white`}
      >
        {value}
      </div>
      <button
        type="button"
        disabled={disabledIncrement || (max !== undefined && value >= max)}
        onClick={() => onChange(value + 1)}
        className={`disabled:cursor-not-allowed disabled:text-gray-200 ${isLg ? "w-12 h-12 rounded-r-xl" : "w-8 h-8 rounded-r-lg"} flex items-center justify-center border border-gray-200 text-gray-500 hover:bg-gray-50 transition-colors bg-white`}
      >
        <Plus size={isLg ? 18 : 14} />
      </button>
    </div>
  );
}

// ─── Slot Sold Out Warning Modal ─────────────────────────────────────────────

function SlotSoldOutModal({
  onResetDateAndTrip,
}: {
  onResetDateAndTrip: () => void;
}) {
  return (
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm z-50 flex items-center justify-center p-4 animate-in fade-in duration-200">
      <div className="bg-white rounded-3xl p-6 sm:p-8 max-w-md w-full shadow-2xl border border-gray-100 text-center space-y-5 animate-in zoom-in-95 duration-200">
        <div className="w-16 h-16 rounded-2xl bg-red-50 text-red-500 flex items-center justify-center mx-auto shadow-inner">
          <AlertTriangle size={32} />
        </div>

        <div className="space-y-2">
          <h3 className="font-extrabold text-gray-900 text-xl tracking-tight">
            Slot Keberangkatan Habis
          </h3>
          <p className="text-gray-500 text-sm leading-relaxed px-2">
            Maaf, slot peserta untuk tanggal yang Anda pilih saat ini sudah <span className="font-bold text-red-600">habis / penuh terisi</span> oleh pemesan lain.
          </p>
        </div>

        <div className="pt-2">
          <button
            type="button"
            onClick={onResetDateAndTrip}
            className="w-full py-3.5 px-5 bg-gradient-to-r from-primary-600 to-indigo-600 hover:from-primary-700 hover:to-indigo-700 text-white font-bold rounded-2xl shadow-lg shadow-primary-500/25 active:scale-[0.98] transition-all flex items-center justify-center gap-2"
          >
            <Calendar size={18} />
            <span>Ubah Tanggal Keberangkatan</span>
          </button>
        </div>
      </div>
    </div>
  );
}

// ─── Payment Method Modal ───────────────────────────────────────────────────

interface SubOption {
  id: string;
  name: string;
  image: string;
}

interface PaymentMethodOption {
  id: string;
  name: string;
  icon: any;
  color: string;
  image?: string;
  description?: string;
  banks?: SubOption[];
  options?: SubOption[];
}

function PaymentMethodModal({
  onClose,
  onSelectPayment,
  totalPrice = 0,
}: {
  onClose: () => void;
  onSelectPayment: (p: PaymentMethod) => void;
  totalPrice?: number;
}) {
  const QRIS_MAX_AMOUNT = 10_000_000;
  const isQrisDisabled = totalPrice >= QRIS_MAX_AMOUNT;
  const [selectedMethod, setSelectedMethod] = useState<string | null>(null);
  const [selectedSub, setSelectedSub] = useState<{ methodId: string; sub: SubOption } | null>(null);

  const paymentMethods: PaymentMethodOption[] = [
    {
      id: "va",
      name: "Virtual Account",
      icon: Building2,
      color: "primary",
      banks: [
        { id: "BCA", name: "BCA", image: "/images/payment-method/bca.png" },
        { id: "MANDIRI", name: "Mandiri", image: "/images/payment-method/mandiri.png" },
        { id: "BNI", name: "BNI", image: "/images/payment-method/bni.png" },
        { id: "BRI", name: "BRI", image: "/images/payment-method/bri.png" },
        { id: "BJB", name: "BJB", image: "/images/payment-method/bjb.png" },
        { id: "SAHABAT_SAMPOERNA", name: "Sahabat Sampoerna", image: "/images/payment-method/sampoerna.png" },
        { id: "PERMATA", name: "Permata", image: "/images/payment-method/permata.png" },
        { id: "CIMB", name: "CIMB Niaga", image: "/images/payment-method/cimb-niaga.png" },
      ],
    },
    {
      id: "ewallet",
      name: "E-Wallet",
      icon: Wallet,
      color: "purple",
      options: [
        { id: "OVO", name: "OVO", image: "/images/payment-method/ovo.png" },
        { id: "ASTRAPAY", name: "AstraPay", image: "/images/payment-method/astra-pay.png" },
      ],
    },
    {
      id: "paylater",
      name: "Paylater",
      icon: Hourglass,
      color: "amber",
      options: [{ id: "AKULAKU", name: "Akulaku", image: "/images/payment-method/akulaku.png" }],
    },
    {
      id: "QRIS",
      name: "QRIS",
      image: "/images/payment-method/qris.png",
      icon: Smartphone,
      color: "emerald",
      description: "Scan & bayar dengan semua e-wallet",
    },
  ];

  const getColorClasses = (color: string) => {
    const colors: any = {
      primary: "bg-primary-50 text-primary-500",
      purple: "bg-purple-50 text-purple-600",
      emerald: "bg-emerald-50 text-emerald-600",
      amber: "bg-amber-50 text-amber-600",
    };
    return colors[color] || colors.primary;
  };

  const handleConfirm = () => {
    if (selectedSub) {
      onSelectPayment({
        id: selectedSub.sub.id,
        label: selectedSub.sub.name,
        image: selectedSub.sub.image,
      });
      onClose();
    } else if (selectedMethod) {
      const method = paymentMethods.find((m) => m.id === selectedMethod);
      if (method && !method.banks && !method.options) {
        onSelectPayment({
          id: method.id,
          label: method.name,
          image: method.image || "",
        });
        onClose();
      }
    }
  };

  return (
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-[100] p-4">
      <div className="bg-white rounded-3xl shadow-2xl w-full max-w-md max-h-[90vh] overflow-hidden flex flex-col animate-in fade-in zoom-in duration-200">
        <div className="px-6 py-5 border-b border-gray-100 flex items-center justify-between">
          <div>
            <h2 className="text-xl font-bold text-gray-900">Pilih Metode Pembayaran</h2>
            <p className="text-sm text-gray-500 mt-0.5">Pilih cara bayar yang Anda inginkan</p>
          </div>
          <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-full transition-colors text-gray-400">
            <X size={20} />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto p-6 space-y-4">
          {paymentMethods.map((method) => {
            const isExpanded = selectedMethod === method.id;
            const hasSub = method.banks || method.options;
            const subItems = method.banks || method.options;
            const isMethodQrisDisabled = isQrisDisabled && method.id.toUpperCase() === "QRIS";

            return (
              <div
                key={method.id}
                className={`border rounded-2xl overflow-hidden transition-all duration-200 ${isMethodQrisDisabled ? "opacity-50" : isExpanded ? "border-primary-500 ring-4 ring-primary-50" : "border-gray-100"}`}
              >
                <button
                  onClick={() => {
                    if (isMethodQrisDisabled) return;
                    if (hasSub) {
                      setSelectedMethod(isExpanded ? null : method.id);
                    } else {
                      setSelectedMethod(method.id);
                      setSelectedSub(null);
                      onSelectPayment({
                        id: method.id,
                        label: method.name,
                        image: method.image || "",
                      });
                      onClose();
                    }
                  }}
                  disabled={isMethodQrisDisabled}
                  className={`w-full p-4 flex items-center gap-4 transition-colors text-left ${isMethodQrisDisabled ? "cursor-not-allowed bg-gray-50" : "hover:bg-gray-50"}`}
                >
                  {method.image ? (
                    <img src={method.image} alt="" className={`w-12 h-12 object-contain ${isMethodQrisDisabled ? "grayscale" : ""}`} />
                  ) : (
                    <div
                      className={`w-12 h-12 rounded-xl flex items-center justify-center shrink-0 ${getColorClasses(method.color)}`}
                    >
                      <method.icon size={24} />
                    </div>
                  )}
                  <div className="flex-1">
                    <p className={`font-bold ${isMethodQrisDisabled ? "text-gray-400" : "text-gray-900"}`}>{method.name}</p>
                    {isMethodQrisDisabled ? (
                      <p className="text-xs text-red-500 mt-0.5">Tidak tersedia untuk transaksi ≥ Rp10.000.000</p>
                    ) : method.description ? (
                      <p className="text-xs text-gray-500 mt-0.5">{method.description}</p>
                    ) : null}
                  </div>
                  {hasSub && !isMethodQrisDisabled && (
                    <ChevronRight
                      size={18}
                      className={`text-gray-400 transition-transform ${isExpanded ? "rotate-90" : ""}`}
                    />
                  )}
                </button>

                {isExpanded && subItems && (
                  <div className="bg-gray-50 px-4 py-4 border-t border-gray-100">
                    <div className="grid grid-cols-2 gap-2">
                      {subItems.map((sub) => (
                        <button
                          key={sub.id}
                          onClick={() => setSelectedSub({ methodId: method.id, sub })}
                          className={`p-3 rounded-xl border-2 transition-all text-left flex items-center gap-2 ${
                            selectedSub?.sub.id === sub.id
                              ? "border-primary-500 bg-white shadow-md shadow-primary-100"
                              : "border-transparent bg-white hover:border-gray-200"
                          }`}
                        >
                          <img src={sub.image} alt="" className="w-8 h-8 object-contain" />
                          <span className="text-xs font-bold text-gray-800">{sub.name}</span>
                          {selectedSub?.sub.id === sub.id && <Check size={14} className="ml-auto text-primary-600" />}
                        </button>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            );
          })}
        </div>

        <div className="p-6 border-t border-gray-100">
          <button
            onClick={handleConfirm}
            disabled={
              !selectedSub &&
              (!selectedMethod ||
                paymentMethods.find((m) => m.id === selectedMethod)?.banks ||
                paymentMethods.find((m) => m.id === selectedMethod)?.options)
            }
            className="w-full py-4 bg-gray-900 text-white rounded-2xl font-bold text-sm shadow-xl shadow-gray-200 hover:bg-gray-800 disabled:bg-gray-100 disabled:text-gray-400 disabled:shadow-none transition-all active:scale-95"
          >
            Konfirmasi Pembayaran
          </button>
        </div>
      </div>
    </div>
  );
}

// ─── Main Component ──────────────────────────────────────────────────────────

interface CreateBookingProps {
  initialSelectedTrip?: any;
  onBackToStep1?: () => void;
  tripType?: "open" | "private";
}

export default function CreateBooking({ initialSelectedTrip, onBackToStep1, tripType }: CreateBookingProps = {}) {
  const navigate = useNavigate();
  const location = useLocation();
  const { user } = useAuth();
  const agentCommission = user?.agent?.commissionPercentage ?? user?.agent?.commisionPercentage ?? 0;

  // ── Session Storage Persistence ──
  const STORAGE_KEY = "createBooking_draft";

  const loadDraft = () => {
    try {
      const raw = sessionStorage.getItem(STORAGE_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch {
      return null;
    }
  };

  const isDraftCleared = useRef(false);

  const saveDraft = (patch: Record<string, any>) => {
    if (isDraftCleared.current) return;
    try {
      const existing = loadDraft() || {};
      sessionStorage.setItem(STORAGE_KEY, JSON.stringify({ ...existing, ...patch }));
    } catch {
      /* ignore */
    }
  };

  const draft = loadDraft();
  const passedTrip = initialSelectedTrip || location.state?.selectedTrip || draft?.selectedTrip;

  const initialStep =
    draft?.currentStep && draft.currentStep > 1
      ? draft.currentStep
      : passedTrip
      ? 2
      : 1;

  const [currentStep, setCurrentStep] = useState(initialStep);
  const [isSubmitting, setIsSubmitting] = useState(false);

  // ── Helpers ──
  const createDefaultParticipant = (isPic = false): ParticipantRow => ({
    name: "",
    phone: "",
    email: "",
    noKtp: "",
    gender: "",
    dateOfBirth: "",
    meetingPoint: "",
    isPic,
  });

  // ── Step 1: Pilih Trip ──
  const [searchTerm, setSearchTerm] = useState("");
  const [debouncedSearchTerm, setDebouncedSearchTerm] = useState("");
  const [filterDestination, setFilterDestination] = useState("");
  const [filterDate, setFilterDate] = useState<Date | null>(null);

  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearchTerm(searchTerm);
    }, 700);
    return () => clearTimeout(handler);
  }, [searchTerm]);

  const { data: tripListData, isLoading: isLoadingSearch } = useTripList({
    q: debouncedSearchTerm,
    pageSize: 8,
  });
  const searchItems = tripListData?.items ?? [];

  // Top 10 trips
  const [top10Trips, setTop10Trips] = useState<any[]>(draft?.top10Trips ?? []);
  const [isLoadingTop10, setIsLoadingTop10] = useState(false);

  useEffect(() => {
    const fetchTop10 = async () => {
      setIsLoadingTop10(true);
      try {
        const data = await http<any>("/trips/top-10?source=agent");
        setTop10Trips(data?.items ?? []);
      } catch (err) {
        console.error("Failed to fetch top 10 trips", err);
      } finally {
        setIsLoadingTop10(false);
      }
    };
    fetchTop10();
  }, []);

  // Use search results when searching, otherwise show top 10
  const isSearching = debouncedSearchTerm.trim().length > 0;
  const tripItems = isSearching ? searchItems : top10Trips;
  const isLoadingTrips = isSearching ? isLoadingSearch : isLoadingTop10;

  const formatViews = (n: number) => {
    if (n >= 1000000) return `${(n / 1000000).toFixed(1)}jt`;
    if (n >= 1000) return `${(n / 1000).toFixed(1)}rb`;
    return String(n);
  };

  const [selectedTrip, setSelectedTrip] = useState<any | null>(draft?.selectedTrip ?? null);
  const [date, setDate] = useState<Date | null>(draft?.date ? new Date(draft.date) : null);
  const [dateId, setDateId] = useState<number | null>(draft?.dateId ?? null);
  const [enabledDates, setEnabledDates] = useState<Date[]>((draft?.enabledDates ?? []).map((d: string) => new Date(d)));
  const [participantCount, setParticipantCount] = useState(draft?.participantCount ?? 1);
  const [childCount, setChildCount] = useState(draft?.childCount ?? 0);
  const [additionalItems, setAdditionalItems] = useState<AdditionalItem[]>(draft?.additionalItems ?? []);
  const [selectedTripType, setSelectedTripType] = useState<"open" | "private">(draft?.selectedTripType ?? tripType ?? "open");

  // ── Step 2: Partisipan ──
  const [participants, setParticipants] = useState<ParticipantRow[]>(
    draft?.participants ?? [createDefaultParticipant(true)],
  );
  const [participantErrors, setParticipantErrors] = useState<ParticipantErrors[]>([]);

  // ── Step 3: Review ──
  const [summaryData, setSummaryData] = useState<BookingSummaryResponse | null>(draft?.summaryData ?? null);
  const [isLoadingSummary, setIsLoadingSummary] = useState(false);
  const [isSwitchingType, setIsSwitchingType] = useState(false);
  const [isFetchingTrip, setIsFetchingTrip] = useState(false);
  const [summaryError, setSummaryError] = useState<string | null>(null);

  // ── Step 4: Review & Pembayaran States ──
  const [selectedPaymentMethod, setSelectedPaymentMethod] = useState<PaymentMethod | null>(
    draft?.selectedPaymentMethod ?? null,
  );
  const [isPaymentModalOpen, setIsPaymentModalOpen] = useState(false);
  const [copied, setCopied] = useState(false);
  const [paymentProofFile, setPaymentProofFile] = useState<File | null>(null);

  const [selectedPaymentScheme, setSelectedPaymentScheme] = useState<"FULL" | "DP">(
    draft?.selectedPaymentScheme ?? "FULL"
  );
  const [customDpInput, setCustomDpInput] = useState<string>(
    draft?.customDpInput ?? ""
  );

  const availableDateInfo = selectedTrip?.availableDates?.find((tripDate: any) => String(tripDate?.id) === String(dateId));
  const blockedStatuses = ["done", "cancel", "refund"];
  const canBookingByStatus = !blockedStatuses.includes(availableDateInfo?.status?.toLowerCase());

  const [isSlotSoldOutModalOpen, setIsSlotSoldOutModalOpen] = useState(false);

  const handleResetDateAndTrip = () => {
    setIsSlotSoldOutModalOpen(false);
    setDate(null);
    setDateId(null);
    setParticipantCount(1);
    setSummaryData(null);
    setSummaryError(null);
    setCurrentStep(1);
  };

  // ── Auto-open Slot Sold Out Modal when selected date is full / 0 slots ──
  useEffect(() => {
    if (dateId && selectedTripType !== "private") {
      const isFull =
        availableDateInfo?.remaining === 0 ||
        availableDateInfo?.status?.toLowerCase() === "full" ||
        availableDateInfo?.status?.toLowerCase() === "done" ||
        availableDateInfo?.status?.toLowerCase() === "cancel";

      if (isFull) {
        setIsSlotSoldOutModalOpen(true);
      }
    }
  }, [dateId, availableDateInfo?.remaining, availableDateInfo?.status, selectedTripType]);

  // Clamp additional items when participantCount changes
  useEffect(() => {
    setAdditionalItems((prev) =>
      prev.map((item) => ({
        ...item,
        qty: item.isRequired ? participantCount : Math.min(item.qty, participantCount),
      })),
    );
  }, [participantCount]);

  // ── Auto-refresh Trip Data (Background Sync for real-time quota & slot updates) ──
  const refreshTripData = useCallback(async (tripId: number) => {
    try {
      const data = await http<any>(`/trips/${tripId}?source=agent`);
      if (data) {
        setSelectedTrip((prev: any) => ({
          ...(prev || {}),
          ...data,
        }));

        const parsedDates = data?.availableDates?.map((d: any) => new Date(d.date)) ?? [];
        setEnabledDates(parsedDates);

        // Build & set additional items if not populated yet
        setAdditionalItems((prevItems) => {
          if (prevItems && prevItems.length > 0) return prevItems;
          const tripAdditionals: AdditionalItem[] = (data?.additionals ?? []).map((ad: any) => {
            const dest = data?.destinations?.[0];
            const detail = dest?.additionals?.find((a: any) => a.id === ad.additionalId);
            return {
              additionalId: ad.additionalId,
              label: detail?.name ?? `Additional #${ad.additionalId}`,
              price: ad.price ?? 0,
              unit: detail?.unit ?? "Pax",
              qty: ad.isRequired ? participantCount : 0,
              isRequired: ad.isRequired ?? false,
            };
          });
          return tripAdditionals;
        });
      }
    } catch (err) {
      console.error("Gagal refresh data trip:", err);
    }
  }, [participantCount]);

  // Auto-clear draft if tripType is private but selectedTrip is not a guarantee trip
  useEffect(() => {
    if (tripType === "private" && selectedTrip) {
      const isGuaranteeTrip = Boolean(
        selectedTrip.isTripGuarantee ||
          (Array.isArray(selectedTrip.guaranteeTiers) && selectedTrip.guaranteeTiers.length > 0)
      );
      if (!isGuaranteeTrip) {
        clearDraft();
        if (onBackToStep1) {
          onBackToStep1();
        }
      }
    }
  }, [tripType, selectedTrip, onBackToStep1]);

  // Redirect to active search route if currentStep is 1 and onBackToStep1 is not provided
  useEffect(() => {
    if (currentStep === 1 && !onBackToStep1) {
      const targetPath =
        selectedTripType === "private" || tripType === "private"
          ? "/booking/private-trip/create"
          : "/booking/open-trip/create";
      navigate(targetPath, { replace: true });
    }
  }, [currentStep, onBackToStep1, selectedTripType, tripType, navigate]);

  // Background refresh on mount, window focus, visibilitychange & cross-tab BroadcastChannel (Zero interval overhead)
  useEffect(() => {
    if (!selectedTrip?.id) return;
    refreshTripData(selectedTrip.id);

    const onSync = () => refreshTripData(selectedTrip.id);
    window.addEventListener("focus", onSync);
    document.addEventListener("visibilitychange", onSync);

    // Cross-tab notification listener (triggers instantly if booking occurs in another tab)
    let channel: BroadcastChannel | null = null;
    try {
      if (typeof BroadcastChannel !== "undefined") {
        channel = new BroadcastChannel("trip_slot_channel");
        channel.onmessage = (event) => {
          if (event.data?.type === "SLOTS_UPDATED" || event.data?.tripId === selectedTrip.id) {
            refreshTripData(selectedTrip.id);
          }
        };
      }
    } catch {
      /* ignore */
    }

    return () => {
      window.removeEventListener("focus", onSync);
      document.removeEventListener("visibilitychange", onSync);
      if (channel) channel.close();
    };
  }, [selectedTrip?.id, refreshTripData]);

  // ── Fetch Summary Prices dynamically ──
  useEffect(() => {
    if (!selectedTrip || !dateId || participantCount < 1) {
      setSummaryData(null);
      setSummaryError(null);
      return;
    }

    const fetchSummary = async () => {
      setIsLoadingSummary(true);
      try {
        const isVirtual = typeof dateId === "string" && dateId.startsWith("private-");
        const res = await getBookingSummary({
          tripId: selectedTrip.id,
          tripDateId: isVirtual ? null : (Number(dateId) || null),
          date: date ? dayjs(date).format("YYYY-MM-DD") : null,
          slots: participantCount,
          additional_order: additionalItems
            .filter((i) => i.qty > 0)
            .map((i) => ({
              additionalId: i.additionalId,
              quantity: i.qty,
              name: i.label,
              price: i.price,
            })),
          sourceId: 3, // Agent
          agentId: user?.agent?.id || null,
          paymentScheme: selectedPaymentScheme,
          customDpAmount: selectedPaymentScheme === "DP" ? Number(customDpInput) || undefined : undefined,
        });
        setSummaryData(res);
        setSummaryError(null);

        if (res?.remainingSlots !== undefined && res.remainingSlots !== null && dateId) {
          setSelectedTrip((prev: any) => {
            if (!prev || !prev.availableDates) return prev;
            return {
              ...prev,
              availableDates: prev.availableDates.map((d: any) =>
                String(d.id) === String(dateId) ? { ...d, remaining: res.remainingSlots } : d
              ),
            };
          });
        }
      } catch (err: any) {
        console.error("Gagal mendapatkan summary booking:", err);
        setSummaryData(null);
        setSummaryError(err.message || "Gagal mendapatkan estimasi biaya");

        if (err?.remainingSlots !== undefined && err.remainingSlots !== null && dateId) {
          setSelectedTrip((prev: any) => {
            if (!prev || !prev.availableDates) return prev;
            return {
              ...prev,
              availableDates: prev.availableDates.map((d: any) =>
                String(d.id) === String(dateId) ? { ...d, remaining: err.remainingSlots } : d
              ),
            };
          });
        }
      } finally {
        setIsLoadingSummary(false);
      }
    };

    const debounceTimer = setTimeout(() => {
      fetchSummary();
    }, 300);

    return () => clearTimeout(debounceTimer);
  }, [
    selectedTrip?.id,
    dateId,
    participantCount,
    JSON.stringify(
      additionalItems
        .filter((i) => i.qty > 0)
        .map((i) => ({ id: i.additionalId, qty: i.qty }))
    ),
    selectedPaymentScheme,
    customDpInput,
  ]);

  const clearDraft = () => {
    isDraftCleared.current = true;
    try {
      sessionStorage.removeItem(STORAGE_KEY);
    } catch {
      /* ignore */
    }
    setCurrentStep(1);
    setSelectedTrip(null);
    setDate(null);
    setDateId(null);
    setEnabledDates([]);
    setParticipantCount(1);
    setAdditionalItems([]);
    setSelectedTripType("open");
    setParticipants([createDefaultParticipant(true)]);
    setParticipantErrors([]);
    setSummaryData(null);
    setSummaryError(null);
    setSelectedPaymentMethod(null);
    setSelectedPaymentScheme("FULL");
    setCustomDpInput("");
  };

  // ── Persist state to sessionStorage on changes ──
  useEffect(() => {
      saveDraft({
        currentStep,
        selectedTrip,
        date: date?.toISOString() ?? null,
        dateId,
        enabledDates: enabledDates.map((d) => d.toISOString()),
        participantCount,
        additionalItems,
        participants,
        selectedPaymentMethod,
        summaryData,
        selectedTripType,
        selectedPaymentScheme,
        customDpInput,
      });
    }, [
      currentStep,
      selectedTrip,
      date,
      dateId,
      enabledDates,
      participantCount,
      additionalItems,
      participants,
      selectedPaymentMethod,
      summaryData,
      selectedTripType,
      selectedPaymentScheme,
      customDpInput,
    ]);

    // Reset and auto-calculate DP minimum amount when trip or participant count changes
    useEffect(() => {
      if (selectedTrip?.dpMinimumAmount) {
        setCustomDpInput(String(Number(selectedTrip.dpMinimumAmount) * participantCount));
      } else {
        setCustomDpInput("");
      }
    }, [selectedTrip?.id, participantCount]);

  const handleSwitchTripType = async (type: "open" | "private") => {
    if (!selectedTrip) return;
    setIsLoadingSummary(true);
    setIsSwitchingType(true);
    try {
      const data = await http<any>(`/trips/${selectedTrip.id}?source=agent`);
      setSelectedTrip(data);
      setSelectedTripType(type);

      // Reset date selection
      updateSelectedDate(null, null);
      setSummaryData(null);
      setSummaryError(null);

      let defaultCount = 1;
      let initialParticipants = [createDefaultParticipant(true)];

      if (type === "private") {
        const minPaxTier = data?.guaranteeTiers?.sort((a: any, b: any) => a.pax - b.pax)[0];
        defaultCount = minPaxTier ? minPaxTier.pax : 2;
        initialParticipants = Array.from({ length: defaultCount }, (_, i) =>
          createDefaultParticipant(i === 0)
        );
        setSelectedPaymentScheme("FULL");
      }

      setParticipantCount(defaultCount);
      setParticipants(initialParticipants);

      const parsedDates = data?.availableDates?.map((d: any) => new Date(d.date)) ?? [];
      setEnabledDates(parsedDates);

      // Reset date selection and force user to select a date manually when switching tabs
      updateSelectedDate(null, null);

      const tripAdditionals: AdditionalItem[] = (data?.additionals ?? []).map((ad: any) => {
        const dest = data?.destinations?.[0];
        const detail = dest?.additionals?.find((a: any) => a.id === ad.additionalId);
        return {
          additionalId: ad.additionalId,
          label: detail?.name ?? `Additional #${ad.additionalId}`,
          price: ad.price ?? 0,
          unit: detail?.unit ?? "Pax",
          qty: ad.isRequired ? defaultCount : 0,
          isRequired: ad.isRequired ?? false,
        };
      });
      setAdditionalItems(tripAdditionals);
    } catch (err) {
      console.error("Failed to switch trip type", err);
    } finally {
      setIsLoadingSummary(false);
      setIsSwitchingType(false);
    }
  };

  // ── Calendar Step 2 ──
  const [currentMonth, setCurrentMonth] = useState(new Date());
  const monthNames = [
    "Januari",
    "Februari",
    "Maret",
    "April",
    "Mei",
    "Juni",
    "Juli",
    "Agustus",
    "September",
    "Oktober",
    "November",
    "Desember",
  ];
  const dayNames = ["Min", "Sen", "Sel", "Rab", "Kam", "Jum", "Sab"];

  const getDaysInMonth = (date: Date) => {
    const year = date.getFullYear();
    const month = date.getMonth();
    const firstDay = new Date(year, month, 1);
    const lastDay = new Date(year, month + 1, 0);
    const daysInMonth = lastDay.getDate();
    const startingDayOfWeek = firstDay.getDay();
    return { daysInMonth, startingDayOfWeek, year, month };
  };

  const isTooSoonFromToday = (y: number, m: number, d: number, minDays: number = 2) => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const targetDate = new Date(y, m, d);
    targetDate.setHours(0, 0, 0, 0);

    const diffInDays = (targetDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24);
    return diffInDays >= 0 && diffInDays < minDays;
  };

  const isDateAvailable = (year: number, month: number, day: number) => {
    const dateStr = `${year}-${String(month + 1).padStart(2, "0")}-${String(day).padStart(2, "0")}`;

    // Jika Private Trip - Bisa pilih semua tanggal kecuali blackout
    if (selectedTripType === "private") {
      // 1. Disable today and past dates, and dates too soon (H+2 minimum)
      const now = new Date();
      const todayMidnight = new Date(now.getFullYear(), now.getMonth(), now.getDate());
      const targetDate = new Date(year, month, day);
      if (targetDate <= todayMidnight) return false;
      if (isTooSoonFromToday(year, month, day, 2)) return false;

      // 2. Disable tomorrow's date if today is after 15:00
      const tomorrowMidnight = new Date(todayMidnight);
      tomorrowMidnight.setDate(todayMidnight.getDate() + 1);
      if (targetDate.getTime() === tomorrowMidnight.getTime()) {
        if (now.getHours() >= 15) {
          return false;
        }
      }

      // 3. Blackout dates check - Hanya blackout yang membatasi
      const isBlackedOut = selectedTrip?.blackoutDates?.some((bd: any) => {
        return dayjs(bd.date).format("YYYY-MM-DD") === dateStr;
      });
      if (isBlackedOut) return false;

      // 4. Private Trip: Semua tanggal yang lolos blackout dan validasi tanggal tersedia
      return true;
    }

    // Normal Open Trip: Hanya ambil availableDates yang isGuarantee false (kecuali jika trip isTripGuarantee true)
    return selectedTrip?.availableDates?.some((item: any) => {
      // Skip jika isGuarantee true (Private Trip dates)
      if (!selectedTrip?.isTripGuarantee && item.isGuarantee) return false;

      // Hanya izinkan status pending
      if (item.status?.toLowerCase() !== "pending") return false;

      // Hanya izinkan jika slot masih tersedia
      if (item.remaining !== undefined && item.remaining <= 0) return false;

      const itemDate = new Date(item.date);
      const itemDateStr = `${itemDate.getFullYear()}-${String(itemDate.getMonth() + 1).padStart(2, "0")}-${String(itemDate.getDate()).padStart(2, "0")}`;
      return itemDateStr === dateStr;
    });
  };

  const getDateData = (year: number, month: number, day: number) => {
    const isGuaranteeTrip = selectedTripType === "private";
    if (isGuaranteeTrip) {
      const dateStr = `${year}-${String(month + 1).padStart(2, "0")}-${String(day).padStart(2, "0")}`;
      return {
        id: `private-${dateStr}`,
        date: dateStr,
        isGuarantee: true,
        remaining: 15,
        status: "pending",
        price: 0,
      };
    }

    // Open Trip: cari di availableDates yang isGuarantee false
    return selectedTrip?.availableDates?.find((item: any) => {
      if (item.isGuarantee) return false;
      const d = new Date(item.date);
      return d.getFullYear() === year && d.getMonth() === month && d.getDate() === day;
    });
  };

  const updateSelectedDate = (dateObj: Date | null, dateIdVal: any) => {
    setDate(dateObj);
    setDateId(dateIdVal);
    if (dateObj) {
      setCurrentMonth(new Date(dateObj.getFullYear(), dateObj.getMonth(), 1));
    }
  };

  const getNearestSelectableDate = (trip: any, type: "open" | "private") => {
    if (!trip || !trip.availableDates) return null;

    if (type === "open") {
      const openDates = trip.availableDates
        .filter((d: any) => {
          if (d.isGuarantee) return false;

          const dateObj = new Date(d.date);
          const isPast = dateObj < new Date(new Date().setHours(0, 0, 0, 0));
          if (isPast) return false;

          const isFull = d.remaining <= 0;
          if (isFull) return false;

          const isNotPending = d.status?.toLowerCase() !== "pending";
          if (isNotPending) return false;

          return true;
        })
        .sort((a: any, b: any) => new Date(a.date).getTime() - new Date(b.date).getTime());

      return openDates[0] || null;
    } else {
      const privateDates = trip.availableDates
        .filter((d: any) => {
          const dateObj = new Date(d.date);
          const isPast = dateObj < new Date(new Date().setHours(0, 0, 0, 0));
          if (isPast) return false;

          const isNotPending = d.status?.toLowerCase() !== "pending";
          if (isNotPending) return false;

          // H+2 rule
          const today = new Date();
          today.setHours(0, 0, 0, 0);
          const diffInDays = (dateObj.getTime() - today.getTime()) / (1000 * 60 * 60 * 24);
          if (diffInDays < 2) return false;

          // Tomorrow rule (15:00)
          const tomorrowMidnight = new Date(today);
          tomorrowMidnight.setDate(today.getDate() + 1);
          if (dateObj.getTime() === tomorrowMidnight.getTime() && new Date().getHours() >= 15) {
            return false;
          }

          // Blackout dates check
          const dateStr = `${dateObj.getFullYear()}-${String(dateObj.getMonth() + 1).padStart(2, "0")}-${String(dateObj.getDate()).padStart(2, "0")}`;
          const isBlackedOut = trip.blackoutDates?.some((bd: any) => {
            return dayjs(bd.date).format("YYYY-MM-DD") === dateStr;
          });
          if (isBlackedOut) return false;

          return true;
        })
        .sort((a: any, b: any) => new Date(a.date).getTime() - new Date(b.date).getTime());

      if (privateDates.length > 0) {
        const found = privateDates[0];
        const dateStr = dayjs(found.date).format("YYYY-MM-DD");
        return {
          ...found,
          id: `private-${dateStr}`,
        };
      }

      const today = new Date();
      today.setHours(0, 0, 0, 0);
      let targetDate = new Date(today);
      targetDate.setDate(today.getDate() + 2); // Start with H+2
      
      let foundDate = null;
      for (let i = 0; i < 365; i++) {
        const dateStr = dayjs(targetDate).format("YYYY-MM-DD");
        const isBlackedOut = trip.blackoutDates?.some((bd: any) => {
          return dayjs(bd.date).format("YYYY-MM-DD") === dateStr;
        });
        if (!isBlackedOut) {
          foundDate = {
            id: `private-${dateStr}`,
            date: dateStr,
            isGuarantee: true,
            remaining: 15,
            status: "pending",
            price: 0,
          };
          break;
        }
        targetDate.setDate(targetDate.getDate() + 1);
      }
      return foundDate;
    }
  };

  const generateUniqueNumber = () => {
    return Math.floor(Math.random() * 401) + 100;
  };

  // ── Sync participants with participantCount ──
  useEffect(() => {
    setParticipants((prev) => {
      const newRows = [...prev];
      if (newRows.length < participantCount) {
        for (let i = newRows.length; i < participantCount; i++) {
          newRows.push(createDefaultParticipant(i === 0 && !newRows.some((p) => p.isPic)));
        }
      } else if (newRows.length > participantCount) {
        const sliced = newRows.slice(0, participantCount);
        // Ensure at least one PIC exists
        if (sliced.length > 0 && !sliced.some((p) => p.isPic)) {
          sliced[0].isPic = true;
        }
        return sliced;
      }
      // Ensure at least one PIC exists even if count didn't change (e.g. initial load)
      if (newRows.length > 0 && !newRows.some((p) => p.isPic)) {
        newRows[0].isPic = true;
      }
      return newRows;
    });

    setParticipantErrors((prev) => {
      const newErrors = [...prev];
      if (newErrors.length < participantCount) {
        for (let i = newErrors.length; i < participantCount; i++) {
          newErrors.push({});
        }
      } else if (newErrors.length > participantCount) {
        return newErrors.slice(0, participantCount);
      }
      return newErrors;
    });
  }, [participantCount]);

  const handleSelectPic = (idx: number) => {
    setParticipants((prev) =>
      prev.map((p, i) => ({
        ...p,
        isPic: i === idx,
      })),
    );
  };

  const handleSelectTrip = async (trip: any) => {
    setIsFetchingTrip(true);
    try {
      const data = await http<any>(`/trips/${trip.id}?source=agent`);
      const parsedDates = data?.availableDates?.map((d: any) => new Date(d.date)) ?? [];
      setEnabledDates(parsedDates);

      // Clear draft states and sessionStorage if selected trip ID changes
      if (selectedTrip?.id && selectedTrip.id !== data.id) {
        setDate(null);
        setDateId(null);
        setParticipantCount(1);
        setAdditionalItems([]);
        setSelectedTripType("open");
        setParticipants([createDefaultParticipant(true)]);
        setParticipantErrors([]);
        setSummaryData(null);
        setSummaryError(null);
        setSelectedPaymentMethod(null);
        setSelectedPaymentScheme("FULL");
        setCustomDpInput("");
        try {
          sessionStorage.removeItem(STORAGE_KEY);
        } catch {
          /* ignore */
        }
      }

      setSelectedTrip(data);
      setSelectedTripType("open");
      setParticipantCount(1);

      // Set default date ke tanggal terdekat dan tersedia untuk open trip
      const nearestDate = getNearestSelectableDate(data, "open");
      if (nearestDate) {
        updateSelectedDate(new Date(nearestDate.date), nearestDate.id);
      } else {
        updateSelectedDate(null, null);
      }

      setParticipants([createDefaultParticipant(true)]);

      // Build additional items from trip data
      const tripAdditionals: AdditionalItem[] = (data?.additionals ?? []).map((ad: any) => {
        const dest = data?.destinations?.[0];
        const detail = dest?.additionals?.find((a: any) => a.id === ad.additionalId);
        return {
          additionalId: ad.additionalId,
          label: detail?.name ?? `Additional #${ad.additionalId}`,
          price: ad.price ?? 0,
          unit: detail?.unit ?? "Pax",
          qty: ad.isRequired ? participantCount : 0,
          isRequired: ad.isRequired ?? false,
        };
      });
      setAdditionalItems(tripAdditionals);
    } catch (err) {
      console.error(err);
    } finally {
      setIsFetchingTrip(false);
    }
  };

  const handleDateSelect = (selected: Date | undefined) => {
    if (!selected) {
      setDate(null);
      setDateId(null);
      setParticipantCount(1);
      return;
    }
    const found = selectedTrip?.availableDates?.find((d: any) => dayjs(d.date).isSame(selected, "day"));
    setDateId(found?.id ?? null);
    setDate(selected);
    setParticipantCount(1);
  };

  const handleBlur = () => {
    setTimeout(() => {
      if (isSelectedDestination) {
        setIsSelectedDestination(false);
        return;
      }
      setIsFocusDestination(false);
    }, 0);
  };

  // ── Price calculation ──
  // Untuk Private Trip, harga tier dikenakan potongan agen statis 10%
  const getPrivatePrice = () => {
    const isGuaranteeTrip = selectedTripType === "private";
    if (isGuaranteeTrip && selectedTrip?.guaranteeTiers && selectedTrip.guaranteeTiers.length > 0) {
      const sortedTiers = [...selectedTrip.guaranteeTiers].sort((a: any, b: any) => b.pax - a.pax);
      const matchedTier = sortedTiers.find((t: any) => participantCount >= t.pax);
      let rawPrice = 0;
      if (matchedTier) {
        rawPrice = Number(matchedTier.price);
      } else {
        const lowestTier = sortedTiers[sortedTiers.length - 1];
        rawPrice = Number(lowestTier.price);
      }
      return Math.round(rawPrice * (1 - (agentCommission || 0) / 100));
    }
    return null;
  };

  const privatePrice = getPrivatePrice();

  // Priority: (1) Private tier price (dengan potongan komisi agen) jika private trip, (2) trip.price * commission, (3) trip.agentPrice, (4) trip.price
  const pricePerPax =
    selectedTripType === "private"
      ? (privatePrice !== null ? privatePrice : Math.round(Number(selectedTrip?.price || 0) * (1 - (agentCommission || 0) / 100)))
      : calculateAgentPrice(selectedTrip?.price, agentCommission, selectedTrip?.agentPrice);

  const effectivePrice = pricePerPax;
  const additionalTotal = additionalItems.reduce((sum, item) => sum + item.price * item.qty, 0);
  const subtotalTrip = effectivePrice * participantCount;
  const totalPrice = subtotalTrip + additionalTotal;

  // ── Unified SummaryPrices Component (used across all steps) ──
  const SummaryPrices = ({
    variant = "default",
  }: {
    variant?: "default" | "compact";
    isStep3?: boolean;
    isStep4?: boolean;
  }) => {
    if (isLoadingSummary) {
      return (
        <div className="space-y-4 animate-pulse w-full">
          <div className="h-4 bg-gray-200 rounded w-1/3"></div>
          <div className="space-y-2.5">
            <div className="h-3 bg-gray-200 rounded w-full"></div>
            <div className="h-3 bg-gray-200 rounded w-5/6"></div>
          </div>
          <div className="pt-4 border-t border-gray-100 flex justify-between">
            <div className="h-4 bg-gray-200 rounded w-1/4"></div>
            <div className="h-5 bg-gray-200 rounded w-1/3"></div>
          </div>
        </div>
      );
    }

    if (summaryData) {
      const filteredDetails = summaryData.item_details.filter((item) =>
        selectedPaymentScheme === "FULL" ? item.id !== "admin-fee-dp" : true
      );

      return (
        <div className="space-y-2.5">
          {filteredDetails.map((item, idx) => {
            const isUnique = item.id === "unique-number";
            const price = item.price ?? 0;
            const quantity = item.quantity ?? 1;
            return (
              <div key={`${item.id}-${idx}`} className="flex justify-between text-sm">
                <span className={`${isUnique ? "text-orange-600 font-medium italic" : "text-primary-600"}`}>
                  {item.name} {quantity > 1 ? <span className="text-gray-400 text-xs">x{quantity}</span> : ""}
                </span>
                <span className={`${isUnique ? "text-orange-600 font-medium" : "text-gray-800"}`}>
                  {isUnique ? "+" : ""}
                  {formatRupiah(price * quantity)}
                </span>
              </div>
            );
          })}
          {selectedPaymentScheme === "DP" && summaryData.dpAmount && (
            <div className="flex justify-between text-sm font-semibold mt-2 pt-2 border-t border-dashed border-gray-100">
              <span className="text-gray-600">Total Pembayaran Pertama (DP)</span>
              <span className="text-gray-900">{formatRupiah(summaryData.dpAmount)}</span>
            </div>
          )}
          {selectedPaymentScheme === "DP" && summaryData.remainingAmount && (
            <div className="flex justify-between text-xs text-gray-500 mt-1">
              <span>Sisa Pelunasan (H-{selectedTrip?.dpRepaymentDaysBefore ?? 14})</span>
              <span>{formatRupiah(summaryData.remainingAmount)}</span>
            </div>
          )}
          <div className="border-t border-gray-200 mt-3 pt-3">
            <div className="flex justify-between">
              <span className="font-bold text-gray-900">
                {selectedPaymentScheme === "DP" ? "Total Harga Booking" : "Grand Total"}
              </span>
              <span className="font-bold text-primary-600">
                {formatRupiah(
                  selectedPaymentScheme === "FULL"
                    ? (summaryData.basePublicPrice ?? summaryData.final_amount ?? summaryData.totalAmount)
                    : (summaryData.final_amount ?? summaryData.totalAmount)
                )}
              </span>
            </div>
          </div>
        </div>
      );
    }

    // Steps 1-2: Use locally calculated prices as fallback
    return (
      <div className="space-y-4">
        <div className="flex justify-between items-center text-sm">
          <span className="text-primary-600">Subtotal Trip</span>
          <span className="font-bold text-gray-900">{formatRupiah(subtotalTrip)}</span>
        </div>

        <div className="flex justify-between items-center text-sm text-gray-400">
          <span className="text-gray-500">Harga per pax</span>
          <span className="text-gray-600">
            {formatRupiah(effectivePrice)} × {participantCount} pax
          </span>
        </div>

        {additionalTotal > 0 && (
          <div className="flex justify-between items-center text-sm">
            <span className="text-primary-600">Total Tambahan</span>
            <span className="font-bold text-gray-900">{formatRupiah(additionalTotal)}</span>
          </div>
        )}
        {additionalItems
          .filter((item) => item.qty > 0)
          .map((item, idx) => (
            <div
              key={`summary-add-${item.additionalId || idx}`}
              className="flex justify-between items-center text-sm text-gray-400"
            >
              <span className="text-gray-500 flex items-center gap-1.5">
                {item.label}
                <span className="text-gray-400 text-xs">x{item.qty}</span>
              </span>
              <span className="text-gray-600">{formatRupiah(item.price * item.qty)}</span>
            </div>
          ))}
        <div className="pt-4 border-t border-gray-100 flex justify-between items-center">
          <span className={variant === "compact" ? "font-bold text-gray-900" : "text-lg font-bold text-gray-900"}>
            Estimasi Total
          </span>
          <span className={variant === "compact" ? "font-bold text-primary-600" : "text-2xl font-black text-primary-600"}>
            {formatRupiah(totalPrice)}
          </span>
        </div>
      </div>
    );
  };

  // ── Additional item handlers ──
  const updateAdditionalQty = (id: number, qty: number) => {
    setAdditionalItems((prev) =>
      prev.map((item) => {
        if (item.additionalId !== id) return item;
        if (item.isRequired) return { ...item, qty: participantCount };
        return { ...item, qty: Math.max(0, qty) };
      }),
    );
  };

  // ── Step navigation ──
  const goNext = async () => {
    if (selectedTripType !== "private" && (availableDateInfo?.remaining === 0 || availableDateInfo?.status?.toLowerCase() === "full")) {
      setIsSlotSoldOutModalOpen(true);
      return;
    }

    if (currentStep === 2) {
      if (!selectedTrip) {
        toast.error("Pilih trip terlebih dahulu", { position: "top-center" });
        return;
      }
      if (!date) {
        toast.error("Pilih tanggal keberangkatan", { position: "top-center" });
        return;
      }
      if (participantCount < 1) {
        toast.error("Jumlah peserta minimal 1", { position: "top-center" });
        return;
      }
      if (isLoadingSummary) {
        toast.error("Sedang menghitung estimasi biaya...", { position: "top-center" });
        return;
      }
      if (summaryError) {
        toast.error(summaryError, { position: "top-center" });
        return;
      }
      if (!summaryData) {
        toast.error("Gagal mendapatkan estimasi biaya", { position: "top-center" });
        return;
      }
    }

    if (currentStep === 3) {
      // Validate PIC data (first participant)
      const pic = participants[0];
      if (!pic) {
        toast.error("Data PIC tidak ditemukan", { position: "top-center" });
        return;
      }

      const picErrors: ParticipantErrors = {};
      if (!pic.name.trim()) picErrors.name = "Nama PIC wajib diisi";

      const phoneTrim = pic.phone.trim();
      if (!phoneTrim) {
        picErrors.phone = "Nomor HP PIC wajib diisi";
      } else {
        if (phoneTrim.startsWith("0")) {
          if (!phoneTrim.startsWith("08")) {
            picErrors.phone = "No HP lokal harus diawali 08";
          } else if (phoneTrim.length < 9 || phoneTrim.length > 13) {
            picErrors.phone = "No HP lokal harus antara 9-13 digit";
          }
        } else {
          const digitsOnly = phoneTrim.replace(/\+/g, "");
          if (!/^\+?[0-9]+$/.test(phoneTrim)) {
            picErrors.phone = "No HP hanya boleh berisi angka dan diawali '+'";
          } else if (digitsOnly.length < 9 || digitsOnly.length > 15) {
            picErrors.phone = "No HP internasional/kode negara harus antara 9-15 digit";
          }
        }
      }

      // Email optional, validate format only if filled
      if (pic.email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(pic.email.trim())) {
        picErrors.email = "Format email tidak valid";
      }

      // noKtp optional, validate length only if filled
      if (pic.noKtp.trim() && pic.noKtp.length !== 16) {
        picErrors.noKtp = "No KTP harus 16 digit";
      }

      const newErrors: ParticipantErrors[] = [
        picErrors,
        ...Array.from({ length: participantCount - 1 }, () => ({} as ParticipantErrors))
      ];

      setParticipantErrors(newErrors);

      const hasErrors = Object.keys(picErrors).length > 0;
      if (hasErrors) {
        toast.error("Mohon periksa kembali data PIC", { position: "top-center" });
        return;
      }
    }

    if (currentStep === 4) {
      // Final Step: Bayar
      await handleSubmit();
      return;
    }

    setCurrentStep((s) => Math.min(s + 1, 4));
  };

  const goBack = () => {
    if (onBackToStep1 && currentStep <= 2) {
      onBackToStep1();
      return;
    }

    if (currentStep === 1) {
      clearDraft();
      navigate("/booking");
      return;
    }

    // Reset data ketika kembali dari Step 2 ke Step 1
    if (currentStep === 2) {
      setParticipantCount(1);
      setParticipants([createDefaultParticipant(true)]);
      setDate(null);
      setDateId(null);
    }

    setCurrentStep((s) => Math.max(s - 1, 1));
  };

  // ── Copy bank account ──
  const handleCopy = () => {
    navigator.clipboard.writeText("8820 1234 5678 90");
    setCopied(true);
    toast.success("Nomor rekening disalin", { position: "top-center" });
    setTimeout(() => setCopied(false), 2000);
  };

  // ── Submit ──
  const handleSubmit = async () => {
    // Open window synchronously on user click to bypass popup blockers
    const paymentWindow = window.open("", "_blank");
    if (paymentWindow) {
      paymentWindow.document.write(`
        <!DOCTYPE html>
        <html>
          <head>
            <title>Mengarahkan ke Xendit...</title>
            <meta name="viewport" content="width=device-width, initial-scale=1.0" />
            <style>
              body {
                margin: 0;
                display: flex;
                justify-content: center;
                align-items: center;
                min-height: 100vh;
                font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
                background-color: #f8fafc;
                color: #334155;
              }
              .card {
                text-align: center;
                padding: 32px 24px;
                background: #ffffff;
                border-radius: 16px;
                box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1), 0 2px 4px -2px rgba(0,0,0,0.1);
                max-width: 360px;
                width: 90%;
              }
              .spinner {
                width: 44px;
                height: 44px;
                border: 4px solid #e2e8f0;
                border-top-color: #2563eb;
                border-radius: 50%;
                animation: spin 0.8s linear infinite;
                margin: 0 auto 20px;
              }
              @keyframes spin {
                to { transform: rotate(360deg); }
              }
              h2 {
                margin: 0 0 8px;
                font-size: 18px;
                font-weight: 600;
                color: #0f172a;
              }
              p {
                margin: 0;
                font-size: 14px;
                color: #64748b;
              }
            </style>
          </head>
          <body>
            <div class="card">
              <div class="spinner"></div>
              <h2>Mengarahkan ke Pembayaran</h2>
              <p>Mohon tunggu sebentar, kami sedang me-redirect Anda ke Xendit...</p>
            </div>
          </body>
        </html>
      `);
    }

    setIsSubmitting(true);
    try {
      const allParticipants = participants.map((p, idx) => {
        if (idx === 0) {
          return {
            name: p.name.trim(),
            phone: p.phone.trim(),
            email: p.email?.trim() || undefined,
            noKtp: p.noKtp.trim() || `ktp-agent-${Date.now()}-${Math.floor(Math.random() * 1000)}`,
            gender: p.gender || undefined,
            dateOfBirth: p.dateOfBirth || undefined,
            meetingPoint: p.meetingPoint || undefined,
            label: "pic" as const,
          };
        }
        return {
          name: p.name.trim() || `Peserta ${idx + 1}`,
          phone: p.phone.trim() || undefined,
          email: p.email?.trim() || undefined,
          noKtp: p.noKtp.trim() || `ktp-agent-${Date.now()}-${idx}-${Math.floor(Math.random() * 1000)}`,
          gender: p.gender || undefined,
          dateOfBirth: p.dateOfBirth || undefined,
          meetingPoint: p.meetingPoint || undefined,
          label: "participant" as const,
        };
      });

      const payload = {
        slots: participantCount,
        participants: allParticipants,
        meetingPoint: participants[0]?.meetingPoint ? [participants[0].meetingPoint] : [],
        tripDateId: dateId,
        additional_order: additionalItems
          .filter((i) => i.qty > 0)
          .map((i) => ({
            additionalId: i.additionalId,
            quantity: i.qty,
            name: i.label,
            price: i.price,
          })),
        paymentMethod: selectedPaymentMethod?.id?.toLocaleUpperCase(),
        sourcePlatform: "Agen",
        paymentScheme: selectedPaymentScheme,
        customDpAmount: selectedPaymentScheme === "DP" ? Number(customDpInput) || undefined : undefined,
      };

      const res = await fetch(`${API_URL}/bookings/create-agent/${selectedTrip.id}`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
        body: JSON.stringify(payload),
      });

      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Gagal membuat booking");

      const createdBookingId = data.bookingId || data.id || data.booking?.id;
      const invoiceUrl = data.payment?.invoice_url || data.invoice_url || data.invoiceUrl || data.paymentUrl;

      clearDraft();
      try {
        if (typeof BroadcastChannel !== "undefined") {
          const channel = new BroadcastChannel("trip_slot_channel");
          channel.postMessage({ type: "SLOTS_UPDATED", tripId: selectedTrip?.id });
          channel.close();
        }
      } catch {
        /* ignore */
      }
      toast.success("Booking berhasil dibuat", { position: "top-center" });

      if (invoiceUrl && paymentWindow) {
        paymentWindow.location.href = invoiceUrl;
      } else if (paymentWindow) {
        paymentWindow.close();
      }

      if (createdBookingId) {
        navigate(`/booking/${createdBookingId}`);
      } else {
        navigate("/booking");
      }
    } catch (err: any) {
      if (paymentWindow) paymentWindow.close();
      toast.error(err.message || "Gagal membuat booking");
    } finally {
      setIsSubmitting(false);
    }
  };

  // ── Trip info string ──
  const tripDuration = selectedTrip?.duration ? `${selectedTrip.duration}` : null;

  // ── Badge Info Status Trip ──
  const getStatusTrip = (status: string) => {
    switch (status?.toLocaleLowerCase()?.trim()) {
      case "pending":
        return {
          title: "Menunggu",
          className: "bg-yellow-100 text-yellow-700 border-yellow-300",
        };
      case "full":
        return {
          title: "Penuh",
          className: "bg-red-100 text-red-700 border-red-300",
        };
      case "depart":
        return {
          title: "Berangkat",
          className: "bg-primary-100 text-primary-700 border-primary-300",
        };
      case "done":
        return {
          title: "Selesai",
          className: "bg-green-100 text-green-700 border-green-300",
        };
      case "cancel":
        return {
          title: "Cancel",
          className: "bg-gray-100 text-gray-600 border-gray-300",
        };
      default:
        return {
          title: "Unknown",
          className: "bg-gray-100 text-gray-500 border-gray-200",
        };
    }
  };

  const getKuotaTrip = (remaining: number) => {
    if (remaining === 0) {
      return {
        title: "Penuh",
        className: "bg-red-100 text-red-700 border-red-300",
      };
    }

    if (["done", "refund", "cancel"].includes(availableDateInfo?.status?.toLowerCase())) {
      return {
        title: "-",
        className: "bg-gray-100 text-gray-500 border-gray-300",
      };
    }

    if (remaining <= 5) {
      return {
        title: "Kuota Terbatas < 5",
        className: "bg-yellow-100 text-yellow-700 border-yellow-300",
      };
    }

    // sisa pasti > 5
    if (remaining > 5) {
      return {
        title: "Available",
        className: "bg-green-100 text-green-700 border-green-300",
      };
    }

    return {
      title: "-",
      className: "bg-gray-100 text-gray-700 border-gray-300",
    };
  };

  // ─── Render ────────────────────────────────────────────────────────────────
  return (
    <>
      {(isSwitchingType || isFetchingTrip) && (
        <div className="fixed inset-0 bg-slate-900/40 backdrop-blur-[2px] z-[9999] flex flex-col items-center justify-center">
          <div className="bg-white/90 backdrop-blur-md p-6 rounded-2xl shadow-xl flex flex-col items-center gap-4 border border-white/20 scale-[1.02] transition-transform duration-200">
            <div className="animate-spin rounded-full h-10 w-10 border-4 border-primary-100 border-t-primary-600"></div>
            <p className="text-sm font-semibold text-slate-800 animate-pulse">Memperbarui data trip...</p>
          </div>
        </div>
      )}
      <div className="max-w-7xl mx-auto px-4 sm:px-0 md:mb-26">
        <div className="flex flex-col gap-1 mb-8">
          <h1 className="text-xl font-bold text-gray-900">Booking Baru</h1>
          <p className="text-sm text-primary-500">Buat booking trip baru</p>
        </div>

        <StepIndicator current={currentStep} />

        {/* ════════════════════ Step 1: Pilih Trip ════════════════════ */}
        {currentStep === 1 && (
          <div className="space-y-6">
            {/* Search & Filters */}
            <div className="bg-white p-5 rounded-xl border border-gray-100 shadow-sm space-y-4">
              <div className="flex flex-col md:flex-row gap-4">
                {/* Search Input */}
                <div className="flex-1 relative">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                    <Search size={18} className="text-gray-400" />
                  </div>
                  <input
                    type="text"
                    placeholder="Cari nama trip atau destinasi..."
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    className="w-full pl-10 pr-4 py-2.5 bg-gray-50 border border-gray-200 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-500 transition-all text-sm"
                  />
                </div>
              </div>
            </div>

            {/* Trip Grid */}
            {isLoadingTrips ? (
              <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6 animate-pulse">
                {[...Array(8)].map((_, i) => (
                  <div key={i} className="bg-gray-100 h-80 rounded-2xl"></div>
                ))}
              </div>
            ) : (
              <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
                {tripItems.map((trip: any) => {
                  const agentPrice = calculateAgentPrice(
                    trip.price,
                    agentCommission,
                    trip.agentPrice,
                    trip.guaranteeTiers,
                  );
                  const tripImage = trip.image || trip.images?.[0]?.images?.[0] || "";
                  const isSelected = selectedTrip?.id === trip.id;

                  return (
                    <div
                      key={trip.id}
                      className={`group cursor-pointer flex flex-col h-full rounded-2xl overflow-hidden transition-all duration-300 shadow-md hover:shadow-2xl bg-white ${
                        isSelected ? "ring-2 ring-primary-500 ring-offset-2 shadow-primary-200" : ""
                      }`}
                      onClick={() => handleSelectTrip(trip)}
                    >
                      {/* IMAGE SECTION */}
                      <div className="relative w-full h-48 md:h-52 overflow-hidden bg-gray-100">
                        {tripImage ? (
                          <img
                            src={tripImage}
                            alt={trip.title}
                            className="w-full h-full object-cover transition-transform duration-700 ease-out group-hover:scale-110"
                            onError={(e) => {
                              (e.target as HTMLImageElement).src = "";
                              (e.target as HTMLImageElement).style.display = "none";
                            }}
                          />
                        ) : (
                          <div className="w-full h-full flex items-center justify-center text-gray-200">
                            <Image size={40} strokeWidth={1.5} />
                          </div>
                        )}

                        {/* Selected overlay */}
                        {isSelected && (
                          <div className="absolute inset-0 bg-primary-600/20 flex items-center justify-center">
                            <div className="bg-primary-600 text-white rounded-full p-2 shadow-lg">
                              <Check size={20} strokeWidth={3} />
                            </div>
                          </div>
                        )}

                        {/* VIEW COUNT BADGE (TOP RIGHT) */}
                        {trip.views > 0 && (
                          <div className="absolute top-3 right-3">
                            <div className="bg-black/60 backdrop-blur-md text-white rounded-full px-2.5 py-1 flex items-center gap-1 text-[10px] font-medium border border-white/20">
                              <Eye size={12} className="stroke-[2.5px]" />
                              <span>{formatViews(trip.views)} Dilihat</span>
                            </div>
                          </div>
                        )}

                        {/* DURATION BADGE (BOTTOM RIGHT) */}
                        {trip.days && (
                          <div className="absolute bottom-3 right-3">
                            <div className="bg-[#FE5E00] text-white rounded-full px-2.5 py-1 flex items-center gap-1.5 text-xs font-bold shadow-lg border border-white/20">
                              <Clock size={12} className="stroke-[3px]" />
                              <span>{trip.days} Hari</span>
                            </div>
                          </div>
                        )}
                      </div>

                      {/* CONTENT SECTION */}
                      <div className="p-4 flex flex-col flex-1 gap-2">
                        {/* TITLE & SUBTITLE */}
                        <div className="flex flex-col gap-0.5">
                          <h3 className="text-sm font-bold text-gray-900 leading-tight group-hover:text-[#FE5E00] transition-colors line-clamp-2 min-h-[2.25rem]">
                            {trip.cardTitle || trip.title}
                          </h3>
                          {trip.subtitle && <p className="text-[11px] text-gray-500 line-clamp-1">{trip.subtitle}</p>}
                        </div>

                        {/* RATING & SOCIAL PROOF */}
                        <div className="flex items-center gap-2 mt-auto">
                          {trip.rating && (
                            <div className="flex items-center gap-1 text-[#FFD600]">
                              <Star size={14} fill="currentColor" />
                              <span className="text-xs font-bold text-gray-900">{trip.rating}</span>
                            </div>
                          )}
                          {trip.buyers > 0 && (
                            <span className="text-[10px] text-gray-400">
                              • {trip.buyers > 50 ? `${formatViews(trip.buyers)}+` : formatViews(trip.buyers)} user
                              telah membeli
                            </span>
                          )}
                        </div>

                        {/* PRICING */}
                        <div className="flex items-center justify-between pt-2 border-t border-gray-50">
                          <div className="flex flex-col">
                            <span className="text-[8px] text-gray-400 uppercase font-bold tracking-wider">
                              Harga Agent
                            </span>
                            <span className="text-base font-extrabold text-gray-900">{formatRupiah(agentPrice)}</span>
                          </div>
                          <div
                            className={`px-3 py-1.5 rounded-lg text-[10px] font-bold transition-all ${
                              isSelected
                                ? "bg-primary-600 text-white shadow-lg shadow-primary-200"
                                : "bg-gray-50 text-gray-600 border border-gray-100 group-hover:bg-primary-600 group-hover:text-white group-hover:border-primary-600 group-hover:shadow-md"
                            }`}
                          >
                            {isSelected ? "✓ Terpilih" : "Pilih"}
                          </div>
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}

            {tripItems.length === 0 && !isLoadingTrips && (
              <div className="text-center py-20 bg-gray-50 rounded-2xl border-2 border-dashed border-gray-200">
                <Search size={40} className="mx-auto text-gray-300 mb-4" />
                <p className="text-gray-500 font-medium">Tidak ada trip yang ditemukan</p>
                <button onClick={() => setSearchTerm("")} className="text-primary-600 text-sm mt-2 hover:underline">
                  Reset pencarian
                </button>
              </div>
            )}
          </div>
        )}

        {/* ════════════════════ Step 2: Data Peserta ════════════════════ */}
        {currentStep === 2 && selectedTrip && (
          <div className="space-y-6">
            {/* Selected Trip Summary (Sticky/Top) */}
            <div className="bg-white p-5 rounded-xl border border-primary-100 shadow-sm flex items-center justify-between gap-4">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 bg-primary-50 rounded-lg flex items-center justify-center text-primary-500">
                  <MapPin size={24} />
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <p className="text-[10px] text-gray-400 uppercase font-semibold">Trip Dipilih</p>
                    {selectedTripType === "private" ? (
                      <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-orange-100 text-orange-700 border border-orange-200 shadow-sm">
                        Private Trip
                      </span>
                    ) : (
                      <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-primary-100 text-primary-700 border border-primary-200 shadow-sm">
                        Open Trip
                      </span>
                    )}
                  </div>
                  <h4 className="font-bold text-gray-900 mt-1">{selectedTrip.title}</h4>
                  <div className="flex items-center gap-3 text-xs text-gray-500 mt-0.5">
                    <span className="flex items-center gap-1">
                      <CalendarIcon size={12} />
                      {date ? dayjs(date).format("DD MMM YYYY") : "Belum pilih tanggal"}
                    </span>
                    <span className="flex items-center gap-1">
                      <Clock size={12} />
                      {selectedTrip.days}D{Math.max(0, selectedTrip.days - 1)}N
                    </span>
                    <span className="flex items-center gap-1">
                      <User size={12} />
                      {participantCount} pax
                    </span>
                    <span className="font-medium text-primary-600">{formatRupiah(pricePerPax)}/pax</span>
                  </div>
                </div>
              </div>
              <button
                disabled={isSubmitting}
                onClick={() => {
                  if (isSubmitting) return;
                  clearDraft();
                  if (onBackToStep1) {
                    onBackToStep1();
                  } else {
                    const targetPath =
                      selectedTripType === "private" || tripType === "private"
                        ? "/booking/private-trip/create"
                        : "/booking/open-trip/create";
                    navigate(targetPath);
                  }
                }}
                className={`inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-semibold border border-gray-200 rounded-lg text-gray-600 hover:bg-gray-50 transition-colors ${isSubmitting ? "opacity-50 cursor-not-allowed" : ""}`}
              >
                <Copy size={14} />
                Ubah Trip
              </button>
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
              {/* Left Column: Controls */}
              <div className="lg:col-span-5 lg:sticky lg:top-24 space-y-6">
                <div className="bg-white p-6 rounded-2xl border border-gray-100 shadow-sm space-y-6">


                  {/* Private Trip Pricing Tier Grid */}
                  {selectedTripType === "private" && selectedTrip?.guaranteeTiers && selectedTrip.guaranteeTiers.length > 0 && (
                    <div className="space-y-3 pb-4 border-b border-gray-200">
                      <div className="flex items-center justify-between">
                        <div>
                          <p className="text-xs font-bold text-gray-800">Pilih Jumlah Peserta (Private Trip)</p>
                          <p className="text-[11px] text-gray-500">Harga per pax otomatis menyesuaikan jumlah peserta:</p>
                        </div>
                        <span className="text-[11px] font-semibold text-primary bg-primary-50 px-2.5 py-1 rounded-full border border-primary-100">
                          Harga / Pax
                        </span>
                      </div>
                      <div className="flex flex-wrap gap-1.5">
                        {selectedTrip.guaranteeTiers
                          .sort((a: any, b: any) => a.pax - b.pax)
                          .map((tier: any) => {
                            const isActive = participantCount === tier.pax;
                            const tierPrice = Math.round(
                              Number(tier.price || 0) * (1 - (agentCommission || 0) / 100)
                            );
                            return (
                              <button
                                key={tier.id}
                                type="button"
                                onClick={() => {
                                  setParticipantCount(tier.pax);
                                }}
                                className={`px-3.5 py-1.5 rounded-full text-xs font-medium transition-all duration-200 cursor-pointer ${
                                  isActive
                                    ? "bg-primary text-white shadow-sm scale-[1.02]"
                                    : "bg-gray-50 text-gray-600 border border-gray-200 hover:border-primary-300 hover:bg-primary-50 hover:text-primary"
                                }`}
                              >
                                {tier.pax} Pax · {formatRupiah(tierPrice)} / pax
                              </button>
                            );
                          })}
                      </div>
                    </div>
                  )}

                  {/* Titik Kumpul (Meeting Point) */}
                  <div className="">
                    <div className="bg-gray-50 -mx-6 px-6 pb-3 border-b border-gray-200">
                      <h3 className="font-bold text-gray-900">Daftar Meeting Point</h3>
                    </div>
                    <div className="pt-4 flex flex-col gap-3">
                      {selectedTrip?.destinations?.[0]?.destinationMeetingPoints?.length > 0 ? (
                        selectedTrip.destinations[0].destinationMeetingPoints.map((mp: any) => (
                          <div
                            key={mp.id}
                            className="bg-white p-3 rounded-lg border border-gray-200 flex justify-between items-center bg-primary-50/30 border-[#25A6DD]/30"
                          >
                            <div>
                              <p className="font-bold text-gray-900 text-sm">
                                {mp.meetingPoint?.location || `Meeting Point #${mp.id}`}
                              </p>
                            </div>
                            <div className="text-[#25A6DD] font-bold text-sm flex items-center gap-1.5">
                              <Clock size={16} />
                              {mp.time || "06:00 WIB"}
                            </div>
                          </div>
                        ))
                      ) : (
                        <div className="text-center py-6 text-gray-400 text-sm">
                          <MapPin size={24} className="mx-auto mb-2" />
                          <p>Tidak ada meeting point tersedia</p>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              </div>

              {/* Right Column: Dynamic Content */}
              <div className="lg:col-span-7">
                <div className="space-y-6">
                  {/* Calendar, Pax & Pricing Section - Digabung dalam satu card */}
                  <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden">
                    {/* Header */}
                    <div className="bg-gray-50/80 px-6 py-4 border-b border-gray-100">
                      <h3 className="font-bold text-gray-900 text-lg flex items-center gap-2">
                        <CalendarIcon size={20} className="text-primary-500" />
                        Pilih Tanggal & Detail Pesanan
                      </h3>
                    </div>

                    <div className="p-6 md:p-8 space-y-6">
                      {/* Calendar Selection - Minimalis Modern dengan relative positioning */}
                      <div className="relative">
                        <div
                          className="flex items-center justify-between p-4 bg-gray-50/80 rounded-xl border border-gray-200 cursor-pointer hover:border-primary-400 hover:bg-gray-50 transition-all duration-200 group"
                          onClick={() => {
                            const popover = document.getElementById("calendar-popover-modern");
                            const chevron = document.getElementById("chevron-datepicker-modern");
                            if (popover) {
                              const isHidden = popover.classList.contains("hidden");
                              if (isHidden) {
                                popover.classList.remove("hidden");
                                popover.style.display = "block";
                                if (chevron) {
                                  chevron.classList.add("rotate-180");
                                }
                              } else {
                                popover.classList.add("hidden");
                                popover.style.display = "none";
                                if (chevron) {
                                  chevron.classList.remove("rotate-180");
                                }
                              }
                            }
                          }}
                        >
                          <div className="flex items-center gap-4">
                            <div className="w-10 h-10 rounded-xl bg-primary-50 flex items-center justify-center text-primary-500 group-hover:bg-primary-100 transition-colors">
                              <CalendarIcon size={20} />
                            </div>
                            <div>
                              <span className="text-[10px] font-bold text-gray-400 uppercase tracking-widest block mb-0.5">
                                Tanggal Berangkat
                              </span>
                              <span className="text-gray-900 font-bold text-sm">
                                {date ? dayjs(date).format("dddd, DD MMMM YYYY") : "Pilih Tanggal"}
                              </span>
                            </div>
                          </div>
                          <ChevronDown
                            id="chevron-datepicker-modern"
                            className="text-gray-400 transition-transform duration-300 w-5 h-5 group-hover:text-gray-600"
                          />
                        </div>

                        {/* Calendar Popover */}
                        <div
                          id="calendar-popover-modern"
                          className="hidden mt-2 bg-white border border-gray-200 rounded-xl shadow-xl overflow-hidden"
                          style={{ display: "none" }}
                        >
                          <div className="p-5">
                            <div className="flex items-center justify-between mb-5">
                              <button
                                type="button"
                                onClick={(e) => {
                                  e.stopPropagation();
                                  setCurrentMonth(new Date(currentMonth.getFullYear(), currentMonth.getMonth() - 1));
                                }}
                                className="w-8 h-8 flex items-center justify-center rounded-lg hover:bg-gray-100 text-gray-600 transition-colors"
                              >
                                <ChevronLeft className="w-4 h-4" />
                              </button>
                              <span className="font-bold text-gray-800 text-sm">
                                {monthNames[currentMonth.getMonth()]} {currentMonth.getFullYear()}
                              </span>
                              <button
                                type="button"
                                onClick={(e) => {
                                  e.stopPropagation();
                                  setCurrentMonth(new Date(currentMonth.getFullYear(), currentMonth.getMonth() + 1));
                                }}
                                className="w-8 h-8 flex items-center justify-center rounded-lg hover:bg-gray-100 text-gray-600 transition-colors"
                              >
                                <ChevronRight className="w-4 h-4" />
                              </button>
                            </div>

                            <div className="grid grid-cols-7 gap-1 mb-3">
                              {["Min", "Sen", "Sel", "Rab", "Kam", "Jum", "Sab"].map((day, i) => (
                                <div
                                  key={day}
                                  className={`text-center text-[10px] font-semibold uppercase py-1 ${i === 0 ? "text-red-400" : "text-gray-400"}`}
                                >
                                  {day}
                                </div>
                              ))}
                            </div>

                            <div className="grid grid-cols-7 gap-1">
                              {(() => {
                                const { daysInMonth, startingDayOfWeek, year, month } = getDaysInMonth(currentMonth);
                                const cells = [];

                                for (let i = 0; i < startingDayOfWeek; i++) {
                                  cells.push(<div key={`empty-${i}`} className="h-9" />);
                                }

                                for (let d = 1; d <= daysInMonth; d++) {
                                  const available = isDateAvailable(year, month, d);
                                  const dateData = getDateData(year, month, d);
                                  const isPast = new Date(year, month, d) < new Date(new Date().setHours(0, 0, 0, 0));
                                  const isFull = dateData && !dateData.isGuarantee && dateData.remaining <= 0;
                                  const isNotPending = dateData && dateData.status?.toLowerCase() !== "pending";
                                  const isSelectable = available && !isPast && !isFull && !isNotPending;
                                  const isSelected =
                                    date &&
                                    date.getFullYear() === year &&
                                    date.getMonth() === month &&
                                    date.getDate() === d;

                                  let bgClass = "hover:bg-gray-50";
                                  let textClass = "text-gray-600";
                                  let borderClass = "border-transparent";

                                  if (isSelected) {
                                    bgClass = "bg-primary-600 hover:bg-primary-700";
                                    textClass = "text-white font-semibold";
                                    borderClass = "border-primary-600";
                                  } else if (!isSelectable) {
                                    bgClass = "cursor-not-allowed";
                                    textClass = "text-gray-300";
                                  } else {
                                    bgClass = "hover:bg-primary-50 hover:text-primary-600";
                                  }

                                  cells.push(
                                    <button
                                      key={d}
                                      type="button"
                                      disabled={!isSelectable}
                                      onClick={() => {
                                        const targetDateObj = new Date(year, month, d);
                                        setDate(targetDateObj);
                                        if (dateData) {
                                          setDateId(dateData.id);
                                        } else {
                                          setDateId(null);
                                        }
                                        // Close popover
                                        const popover = document.getElementById("calendar-popover-modern");
                                        const chevron = document.getElementById("chevron-datepicker-modern");
                                        if (popover) {
                                          popover.classList.add("hidden");
                                          popover.style.display = "none";
                                          if (chevron) {
                                            chevron.classList.remove("rotate-180");
                                          }
                                        }
                                      }}
                                      className={`h-9 w-full rounded-lg border text-sm font-medium transition-all duration-200 ${bgClass} ${textClass} ${borderClass}`}
                                    >
                                      {d}
                                      {isSelected && (
                                        <div className="w-1 h-1 bg-white rounded-full mx-auto mt-0.5 opacity-60"></div>
                                      )}
                                    </button>,
                                  );
                                }
                                return cells;
                              })()}
                            </div>
                          </div>
                        </div>
                      </div>

                      {/* Pax Counter: Dewasa & Anak side-by-side */}
                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-4">
                        {/* Dewasa */}
                        <div className="bg-gray-50/80 rounded-xl p-4 border border-gray-100 flex items-center justify-between">
                          <div>
                            <div className="flex items-center gap-2">
                              <Users size={16} className="text-primary-500" />
                              <span className="font-bold text-gray-900 text-sm">Dewasa</span>
                            </div>
                            <span className="text-[12px] text-gray-400">Usia 2 tahun ke atas</span>
                          </div>
                          <div className="flex items-center gap-3">
                            <span className="font-bold text-gray-900 text-sm min-w-[50px] text-right">
                              {participantCount} Orang
                            </span>
                            <div className="flex items-center gap-1 bg-white rounded-lg p-0.5 border border-gray-200 shadow-sm">
                              <button
                                type="button"
                                onClick={() => {
                                  const newCount = Math.max(
                                    selectedTripType === "private" ? 2 : 1,
                                    participantCount - 1,
                                  );
                                  setParticipantCount(newCount);
                                }}
                                disabled={
                                  !canBookingByStatus ||
                                  participantCount === (selectedTripType === "private" ? 2 : 1) ||
                                  !date
                                }
                                className="w-7 h-7 rounded-md flex items-center justify-center font-bold text-gray-600 hover:bg-gray-100 hover:text-gray-800 disabled:opacity-30 disabled:cursor-not-allowed transition-colors"
                              >
                                <Minus size={14} />
                              </button>
                              <button
                                type="button"
                                onClick={() => {
                                  const newCount = participantCount + 1;
                                  setParticipantCount(newCount);
                                }}
                                disabled={
                                  !canBookingByStatus ||
                                  (selectedTripType !== "private" &&
                                    participantCount >= (availableDateInfo?.remaining || 0)) ||
                                  (selectedTripType === "private" && participantCount >= 15) ||
                                  !date
                                }
                                className="w-7 h-7 rounded-md flex items-center justify-center font-bold text-gray-600 hover:bg-gray-100 hover:text-gray-800 disabled:opacity-30 disabled:cursor-not-allowed transition-colors"
                              >
                                <Plus size={14} />
                              </button>
                            </div>
                          </div>
                        </div>

                        {/* Anak - Disabled */}
                        <div className="bg-gray-50/80 rounded-xl p-4 border border-gray-100 flex items-center justify-between">
                          <div>
                            <div className="flex items-center gap-2">
                              <span className="text-sm font-bold text-gray-400">Anak / Bayi</span>
                            </div>
                            <span className="text-[12px] text-gray-400">Di bawah 2 tahun</span>
                          </div>
                          <div className="flex items-center gap-3">
                            <span className="font-bold text-gray-400 text-sm min-w-[50px] text-right">0</span>
                            <div className="flex items-center gap-1 bg-gray-100 rounded-lg p-0.5 border border-gray-200 opacity-50">
                              <button
                                type="button"
                                disabled
                                className="w-7 h-7 rounded-md flex items-center justify-center text-gray-400"
                              >
                                <Minus size={14} />
                              </button>
                              <button
                                type="button"
                                disabled
                                className="w-7 h-7 rounded-md flex items-center justify-center text-gray-400"
                              >
                                <Plus size={14} />
                              </button>
                            </div>
                          </div>
                        </div>
                      </div>

                      {/* Info slot tersisa - Minimalis */}
                      {selectedTripType !== "private" && date && (
                        <div className="flex items-center justify-between text-[11px] bg-primary-50/70 px-4 py-2 rounded-lg border border-primary-100/50 mb-4">
                          <span className="text-primary-700 font-medium flex items-center gap-2">
                            <div className="w-1.5 h-1.5 rounded-full bg-primary-500 animate-pulse"></div>
                            Slot tersisa
                          </span>
                          <span className="text-primary-800 font-bold">{availableDateInfo?.remaining ?? 0}</span>
                        </div>
                      )}

                      {selectedTripType === "private" && date && (
                        <div className="flex items-center justify-between text-[11px] bg-orange-50/70 px-4 py-2 rounded-lg border border-orange-100/50 mb-4">
                          <span className="text-orange-700 font-medium flex items-center gap-2">
                            <div className="w-1.5 h-1.5 rounded-full bg-orange-500"></div>
                            Private Trip
                          </span>
                          <span className="text-orange-800 font-bold">2-15 Pax</span>
                        </div>
                      )}

                      {/* Layanan Tambahan: Pindah ke bawah button increment/decrement & slot info */}
                      <div className="bg-gray-50/50 rounded-xl p-5 border border-gray-100 space-y-4 mb-4">
                        <h4 className="font-bold text-gray-900 text-sm flex items-center gap-2">
                          <Plus size={18} className="text-primary-500" />
                          Layanan Tambahan
                        </h4>
                        {additionalItems.length > 0 ? (
                          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                            {additionalItems.map((item) => (
                              <div
                                key={item.additionalId}
                                className="flex items-center justify-between p-3.5 bg-white rounded-xl border border-gray-100 group hover:border-primary-200 transition-all shadow-sm"
                              >
                                <div>
                                  <div className="flex items-center gap-2">
                                    <p className="text-xs font-bold text-gray-800">{item.label}</p>
                                    {item.isRequired && (
                                      <span className="text-[8px] font-bold text-red-500 bg-red-50 px-1.5 py-0.5 rounded-full uppercase tracking-widest border border-red-100">
                                        Wajib
                                      </span>
                                    )}
                                  </div>
                                  <p className="text-xs font-medium text-primary-600 mt-0.5">{formatRupiah(item.price)}</p>
                                </div>
                                <Counter
                                  variant="split"
                                  value={item.qty}
                                  onChange={(v) => updateAdditionalQty(item.additionalId, v)}
                                  min={item.isRequired ? participantCount : 0}
                                  max={participantCount}
                                  disabledIncrement={item.isRequired || item.qty >= participantCount}
                                  disabledDecrement={item.isRequired}
                                />
                              </div>
                            ))}
                          </div>
                        ) : (
                          <div className="text-center py-4 bg-white/60 rounded-xl border border-dashed border-gray-200">
                            <p className="text-xs text-gray-400">Tidak ada item tambahan tersedia untuk trip ini</p>
                          </div>
                        )}
                      </div>

                      {/* Pricing Breakdown: Di Paling Bawah agar user lebih aware */}
                      <div className="bg-gray-50/80 rounded-xl p-4 border border-gray-100 w-full">
                        {isLoadingSummary ? (
                          <div className="space-y-3 animate-pulse w-full py-2">
                            <div className="h-3 bg-gray-200 rounded w-1/4 mb-1"></div>
                            <div className="h-2.5 bg-gray-200 rounded w-full"></div>
                            <div className="h-2.5 bg-gray-200 rounded w-3/4"></div>
                            <div className="h-5 bg-gray-200 rounded w-full mt-4"></div>
                          </div>
                        ) : summaryData ? (
                          <div>
                            <span className="text-[10px] font-bold text-gray-400 uppercase tracking-widest block mb-3">
                              Ringkasan Biaya
                            </span>
                            <div className="space-y-2">
                              {summaryData.item_details.map((item, idx) => {
                                const isUnique = item.id === "unique-number";
                                const price = item.price ?? 0;
                                const quantity = item.quantity ?? 1;
                                return (
                                  <div key={`${item.id}-${idx}`} className="flex justify-between text-sm">
                                    <span className={isUnique ? "text-orange-600 font-medium italic" : "text-gray-600"}>
                                      {item.name} {quantity > 1 ? <span className="text-gray-400 text-xs">x{quantity}</span> : ""}
                                    </span>
                                    <span className={isUnique ? "text-orange-600 font-medium" : "font-semibold text-gray-800"}>
                                      {isUnique ? "+" : ""}
                                      {formatRupiah(price * quantity)}
                                    </span>
                                  </div>
                                );
                              })}
                            </div>
                            <div className="flex justify-between items-center pt-3 mt-4 border-t border-gray-200/60">
                              <span className="font-bold text-gray-900">Total</span>
                              <span className="font-extrabold text-lg text-primary-600">
                                {formatRupiah(summaryData.final_amount ?? summaryData.totalAmount)}
                              </span>
                            </div>
                          </div>
                        ) : summaryError ? (
                          <div className="text-center py-6 text-red-500 font-semibold text-xs">
                            {summaryError}
                          </div>
                        ) : (
                          <div className="text-center py-6 text-gray-400 text-xs">
                            Pilih tanggal untuk melihat harga
                          </div>
                        )}
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* ════════════════════ Step 3: Data PIC ════════════════════ */}
        {currentStep === 3 && selectedTrip && (
          <div className="max-w-7xl mx-auto space-y-6">
            {/* Selected Trip Summary (Sticky/Top) */}
            <div className="bg-white p-5 rounded-xl border border-primary-100 shadow-sm flex items-center justify-between gap-4">
              <div className="flex items-center gap-4">
                <div className="w-12 h-12 bg-primary-50 rounded-lg flex items-center justify-center text-primary-500">
                  <MapPin size={24} />
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <p className="text-[10px] text-gray-400 uppercase font-semibold">Trip Dipilih</p>
                    {selectedTripType === "private" ? (
                      <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-orange-100 text-orange-700 border border-orange-200 shadow-sm">
                        Private Trip
                      </span>
                    ) : (
                      <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-primary-100 text-primary-700 border border-primary-200 shadow-sm">
                        Open Trip
                      </span>
                    )}
                  </div>
                  <h4 className="font-bold text-gray-900 mt-1">{selectedTrip.title}</h4>
                  <div className="flex items-center gap-3 text-xs text-gray-500 mt-0.5">
                    <span className="flex items-center gap-1">
                      <CalendarIcon size={12} />
                      {date ? dayjs(date).format("DD MMM YYYY") : "Belum pilih tanggal"}
                    </span>
                    <span className="flex items-center gap-1">
                      <Clock size={12} />
                      {selectedTrip.days}D{Math.max(0, selectedTrip.days - 1)}N
                    </span>
                    <span className="flex items-center gap-1">
                      <User size={12} />
                      {participantCount} pax
                    </span>
                  </div>
                </div>
              </div>
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
              {/* Left Column: PIC Data Form */}
              <div className="lg:col-span-7 xl:col-span-6 bg-white rounded-2xl border border-gray-100 shadow-sm p-6 md:p-8 space-y-8">
                <div className="flex items-center justify-between border-b border-gray-100 pb-4">
                  <div className="flex items-center gap-3">
                    <div className="w-8 h-8 rounded-xl bg-primary-600 text-white flex items-center justify-center text-xs font-bold shadow-lg shadow-primary-100">
                      PIC
                    </div>
                    <h3 className="font-bold text-gray-900 text-lg">Data PIC (Person In Charge)</h3>
                  </div>
                  <span className="text-xs font-bold text-primary-600 bg-primary-50 px-2.5 py-1 rounded-full">
                    {participantCount} Peserta
                  </span>
                </div>

                <div className="space-y-10">
                  {participants.slice(0, 1).map((p, idx) => (
                    <div key={idx} className="space-y-6 relative">
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div className="space-y-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Nama Lengkap *
                          </label>
                          <input
                            type="text"
                            value={p.name}
                            onChange={(e) => {
                              const u = [...participants];
                              u[idx] = { ...u[idx], name: e.target.value };
                              setParticipants(u);
                              if (participantErrors[idx]?.name) {
                                const errs = [...participantErrors];
                                errs[idx] = { ...errs[idx], name: undefined };
                                setParticipantErrors(errs);
                              }
                            }}
                            placeholder="Sesuai KTP"
                            className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all ${
                              participantErrors[idx]?.name
                                ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                            }`}
                          />
                          {participantErrors[idx]?.name && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].name}
                            </p>
                          )}
                        </div>
                        <div className="space-y-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Nomor HP *
                          </label>
                          <input
                            type="text"
                            value={p.phone}
                            onChange={(e) => {
                              const value = e.target.value
                                .replace(/[^\d+]/g, "")
                                .replace(/(?!^)\+/g, "")
                                .slice(0, 16);
                              const u = [...participants];
                              u[idx] = { ...u[idx], phone: value };
                              setParticipants(u);
                              if (participantErrors[idx]?.phone) {
                                const errs = [...participantErrors];
                                errs[idx] = { ...errs[idx], phone: undefined };
                                setParticipantErrors(errs);
                              }
                            }}
                            placeholder="0812... atau +62812..."
                            className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all ${
                              participantErrors[idx]?.phone
                                ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                            }`}
                          />
                          {participantErrors[idx]?.phone && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].phone}
                            </p>
                          )}
                        </div>
                        <div className="space-y-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Email
                          </label>
                          <input
                            type="email"
                            value={p.email}
                            onChange={(e) => {
                              const u = [...participants];
                              u[idx] = { ...u[idx], email: e.target.value };
                              setParticipants(u);
                              if (participantErrors[idx]?.email) {
                                const errs = [...participantErrors];
                                errs[idx] = { ...errs[idx], email: undefined };
                                setParticipantErrors(errs);
                              }
                            }}
                            placeholder="email@contoh.com"
                            className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all ${
                              participantErrors[idx]?.email
                                ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                            }`}
                          />
                          {participantErrors[idx]?.email && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].email}
                            </p>
                          )}
                        </div>
                        <div className="space-y-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Nomor KTP
                          </label>
                          <input
                            type="text"
                            value={p.noKtp}
                            onChange={(e) => {
                              const value = e.target.value.replace(/[^0-9]/g, "").slice(0, 16);
                              const u = [...participants];
                              u[idx] = { ...u[idx], noKtp: value };
                              setParticipants(u);
                              if (participantErrors[idx]?.noKtp) {
                                const errs = [...participantErrors];
                                errs[idx] = { ...errs[idx], noKtp: undefined };
                                setParticipantErrors(errs);
                              }
                            }}
                            placeholder="16 digit NIK"
                            className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all ${
                              participantErrors[idx]?.noKtp
                                ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                            }`}
                          />
                          {participantErrors[idx]?.noKtp && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].noKtp}
                            </p>
                          )}
                        </div>
                        <div className="space-y-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Jenis Kelamin
                          </label>
                          <select
                            value={p.gender}
                            onChange={(e) => {
                              const u = [...participants];
                              u[idx] = { ...u[idx], gender: e.target.value };
                              setParticipants(u);
                              if (participantErrors[idx]?.gender) {
                                const errs = [...participantErrors];
                                errs[idx] = { ...errs[idx], gender: undefined };
                                setParticipantErrors(errs);
                              }
                            }}
                            className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all ${
                              participantErrors[idx]?.gender
                                ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                            }`}
                          >
                            <option value="">Pilih Jenis Kelamin</option>
                            <option value="Male">Laki-Laki</option>
                            <option value="Female">Perempuan</option>
                          </select>
                          {participantErrors[idx]?.gender && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].gender}
                            </p>
                          )}
                        </div>
                        <div className="space-y-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Tanggal Lahir
                          </label>
                          <Popover>
                            <PopoverTrigger asChild>
                              <button
                                type="button"
                                className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all flex items-center justify-between ${
                                  participantErrors[idx]?.dateOfBirth
                                    ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                    : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                                }`}
                              >
                                <span className={p.dateOfBirth ? "text-gray-900" : "text-gray-400"}>
                                  {p.dateOfBirth ? dayjs(p.dateOfBirth).format("DD MMMM YYYY") : "Pilih Tanggal"}
                                </span>
                                <CalendarIcon size={16} className="text-gray-400" />
                              </button>
                            </PopoverTrigger>
                            <PopoverContent
                              className="w-auto p-0 bg-white border border-gray-100 shadow-xl rounded-2xl z-[999]"
                              align="start"
                            >
                              <DayPicker
                                mode="single"
                                selected={p.dateOfBirth ? new Date(p.dateOfBirth) : undefined}
                                onSelect={(date) => {
                                  const u = [...participants];
                                  u[idx] = {
                                    ...u[idx],
                                    dateOfBirth: date ? dayjs(date).format("YYYY-MM-DD") : "",
                                  };
                                  setParticipants(u);
                                  if (participantErrors[idx]?.dateOfBirth) {
                                    const errs = [...participantErrors];
                                    errs[idx] = { ...errs[idx], dateOfBirth: undefined };
                                    setParticipantErrors(errs);
                                  }
                                }}
                                captionLayout="dropdown"
                                fromYear={1920}
                                toYear={new Date().getFullYear()}
                                className="p-4"
                              />
                            </PopoverContent>
                          </Popover>
                          {participantErrors[idx]?.dateOfBirth && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].dateOfBirth}
                            </p>
                          )}
                        </div>
                        <div className="space-y-2 md:col-span-2">
                          <label className="text-[11px] font-bold text-gray-400 uppercase tracking-widest">
                            Meeting Point
                          </label>
                          <select
                            value={p.meetingPoint}
                            onChange={(e) => {
                              const u = [...participants];
                              u[idx] = { ...u[idx], meetingPoint: e.target.value };
                              setParticipants(u);
                              if (participantErrors[idx]?.meetingPoint) {
                                const errs = [...participantErrors];
                                errs[idx] = { ...errs[idx], meetingPoint: undefined };
                                setParticipantErrors(errs);
                              }
                            }}
                            className={`w-full px-4 py-3 bg-gray-50 border rounded-xl focus:outline-none focus:ring-2 text-sm transition-all ${
                              participantErrors[idx]?.meetingPoint
                                ? "border-red-500 focus:ring-red-500/10 focus:border-red-500"
                                : "border-gray-200 focus:ring-primary-500/10 focus:border-primary-500"
                            }`}
                          >
                            <option value="">Pilih Meeting Point</option>
                            {(selectedTrip?.destinations?.[0]?.destinationMeetingPoints ?? []).map((mp: any) => (
                              <option key={mp.id} value={String(mp.id)}>
                                {mp.time} — {mp.meetingPoint?.location || `Meeting Point #${mp.id}`}
                              </option>
                            ))}
                          </select>
                          {participantErrors[idx]?.meetingPoint && (
                            <p className="text-[10px] text-red-500 font-bold mt-1 ml-1">
                              {participantErrors[idx].meetingPoint}
                            </p>
                          )}
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {/* Right Column: Pricing Breakdown */}
              <div className="lg:col-span-5 xl:col-span-6 sticky top-6 bg-white rounded-2xl border border-gray-100 shadow-sm p-6 md:p-8">
                <h4 className="font-bold text-gray-900 text-base mb-4 pb-2 border-b border-gray-100 flex items-center gap-2">
                  <CreditCard size={18} className="text-primary-600" />
                  Estimasi Biaya
                </h4>
                <SummaryPrices />
              </div>
            </div>
          </div>
        )}

        {/* ════════════════════ Step 4: Review & Pembayaran ════════════════════ */}
        {currentStep === 4 && selectedTrip && (
          <div className="space-y-6">
                {/* Header Pembayaran */}
                <div className="p-6 md:p-8 bg-primary-600 text-white rounded-2xl shadow-sm border border-primary-500 overflow-hidden">
                  <div className="flex items-center justify-between mb-4">
                    <h3 className="text-xl font-bold">Ringkasan Pembayaran</h3>
                    <div className="px-3 py-1 bg-white/20 backdrop-blur-sm rounded-full text-xs font-bold border border-white/30 flex items-center gap-2">
                      <CreditCard size={12} />
                      Step Terakhir
                    </div>
                  </div>
                  <div className="flex items-center gap-4">
                    <div className="w-14 h-14 bg-white/10 rounded-2xl flex items-center justify-center backdrop-blur-md">
                      <CreditCard size={28} />
                    </div>
                    <div>
                      <p className="text-primary-100 text-[10px] uppercase font-bold tracking-widest leading-none mb-1">
                        {selectedPaymentScheme === "DP" ? "Total Tagihan (DP)" : "Total Tagihan"}
                      </p>
                      <p className="text-3xl font-black">
                        {formatRupiah(
                          selectedPaymentScheme === "DP" && summaryData?.dpAmount
                            ? summaryData.dpAmount
                            : (summaryData?.basePublicPrice ?? summaryData?.final_amount ?? summaryData?.totalAmount ?? totalPrice)
                        )}
                      </p>
                    </div>
                  </div>
                </div>

                <div className="bg-white p-6 md:p-8 rounded-2xl border border-gray-100 shadow-sm space-y-8">
                  {/* Trip Info Card */}
                  <div className="flex flex-col md:flex-row gap-6 p-6 bg-gray-50 rounded-2xl border border-gray-100">
                    <div className="w-20 h-20 bg-white rounded-xl border border-gray-200 flex items-center justify-center text-primary-500 overflow-hidden">
                      {selectedTrip.image ? (
                        <img src={selectedTrip.image} alt="" className="w-full h-full object-cover" />
                      ) : (
                        <MapPin size={32} />
                      )}
                    </div>
                    <div className="flex-1">
                      <div className="flex items-center gap-2">
                        <p className="text-[10px] text-gray-400 uppercase font-bold tracking-widest">Trip Dipilih</p>
                        {selectedTripType === "private" ? (
                          <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-orange-100 text-orange-700 border border-orange-200 shadow-sm">
                            Private Trip
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-primary-100 text-primary-700 border border-primary-200 shadow-sm">
                            Open Trip
                          </span>
                        )}
                      </div>
                      <h4 className="font-bold text-gray-900 text-lg mt-1">{selectedTrip.title}</h4>
                      <div className="flex flex-wrap items-center gap-x-4 gap-y-2 text-xs text-gray-500 mt-2">
                        <span className="flex items-center gap-1.5 font-medium">
                          <CalendarIcon size={14} className="text-primary-500" />
                          {date ? dayjs(date).format("DD MMMM YYYY") : "-"}
                        </span>
                        <span className="flex items-center gap-1.5 font-medium">
                          <Clock size={14} className="text-primary-500" />
                          {selectedTrip.days}D{Math.max(0, selectedTrip.days - 1)}N
                        </span>
                        <span className="flex items-center gap-1.5 font-medium">
                          <Users size={14} className="text-primary-500" />
                          {participantCount} pax
                        </span>
                        <span className="font-bold text-primary-600 bg-primary-50 px-2 py-0.5 rounded-lg">
                          {formatRupiah(pricePerPax)}/pax
                        </span>
                      </div>
                    </div>
                  </div>

                  {/* Jumlah Peserta */}
                  <div className="space-y-4">
                    <h3 className="font-bold text-gray-900 text-lg flex items-center gap-2">
                      <Users size={18} className="text-primary-600" />
                      Jumlah Peserta
                    </h3>
                    <div className="bg-white rounded-2xl border border-gray-200 p-5 md:p-6 space-y-4 shadow-sm">
                      {/* Dewasa */}
                      <div className="flex items-center justify-between py-1">
                        <div>
                          <div className="font-bold text-gray-900 text-sm">Dewasa</div>
                          <div className="text-xs text-gray-400 font-medium mt-0.5">
                            &gt; 10 Tahun ({formatRupiah(pricePerPax)})
                          </div>
                        </div>
                        <div className="flex items-center gap-3">
                          <button
                            type="button"
                            onClick={() => {
                              const newCount = Math.max(
                                selectedTripType === "private" ? 2 : 1,
                                participantCount - 1
                              );
                              setParticipantCount(newCount);
                            }}
                            disabled={
                              participantCount <= (selectedTripType === "private" ? 2 : 1)
                            }
                            className="w-8 h-8 rounded-full border border-gray-300 flex items-center justify-center text-gray-600 hover:bg-gray-100 hover:border-gray-400 disabled:opacity-30 disabled:cursor-not-allowed transition-all"
                          >
                            <Minus size={14} />
                          </button>
                          <span className="font-bold text-gray-900 text-sm w-6 text-center">
                            {participantCount}
                          </span>
                          <button
                            type="button"
                            onClick={() => {
                              const newCount = participantCount + 1;
                              setParticipantCount(newCount);
                            }}
                            disabled={
                              (selectedTripType !== "private" &&
                                participantCount >= (availableDateInfo?.remaining || 99)) ||
                              (selectedTripType === "private" && participantCount >= 15)
                            }
                            className="w-8 h-8 rounded-full border border-gray-900 flex items-center justify-center text-gray-900 hover:bg-gray-900 hover:text-white disabled:opacity-30 disabled:cursor-not-allowed transition-all"
                          >
                            <Plus size={14} />
                          </button>
                        </div>
                      </div>

                      <div className="border-t border-gray-100" />

                      {/* Anak-anak */}
                      <div className="flex items-center justify-between py-1 opacity-40">
                        <div>
                          <div className="font-bold text-gray-900 text-sm">Anak-anak</div>
                          <div className="text-xs text-gray-400 font-medium mt-0.5">
                            {"<"} 2
                          </div>
                        </div>
                        <div className="flex items-center gap-3">
                          <button
                            type="button"
                            disabled
                            // onClick={() => setChildCount((prev) => Math.max(0, prev - 1))}
                            // disabled={childCount <= 0}
                            className="w-8 h-8 rounded-full border border-gray-300 flex items-center justify-center text-gray-600 hover:bg-gray-100 hover:border-gray-400 disabled:opacity-30 disabled:cursor-not-allowed transition-all"
                          >
                            <Minus size={14} />
                          </button>
                          <span className="font-bold text-gray-900 text-sm w-6 text-center">
                            {childCount}
                          </span>
                          <button
                            type="button"
                            disabled
                            // onClick={() => setChildCount((prev) => prev + 1)}
                            className="w-8 h-8 rounded-full border border-gray-300 flex items-center justify-center text-gray-600 hover:bg-gray-100 hover:border-gray-400 transition-all disabled:opacity-30 disabled:cursor-not-allowed"
                          >
                            <Plus size={14} />
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>

                  {/* Konfirmasi Peserta */}
                  <div className="space-y-4">
                    <h3 className="font-bold text-gray-900 text-lg flex items-center gap-2">
                      <User size={18} className="text-primary-600" />
                      Konfirmasi Peserta
                    </h3>
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 items-stretch">
                      {/* PIC Card */}
                      {(() => {
                        const pic = participants[0] || {};
                        const displayName = pic.name || "PIC";
                        const displayPhone = pic.phone || "-";
                        const displayKtp =
                          !pic.noKtp ||
                          pic.noKtp.startsWith("ktp-agent-") ||
                          pic.noKtp.startsWith("EMPTY-")
                            ? "-"
                            : pic.noKtp;

                        return (
                          <div className="p-4 bg-primary-50/50 rounded-2xl border border-primary-100 flex flex-col justify-between space-y-2">
                            <div className="flex items-center justify-between gap-2">
                              <span className="text-sm font-bold text-gray-900 line-clamp-1">
                                1. {displayName}
                              </span>
                              <span className="text-[10px] bg-primary-600 text-white px-2.5 py-0.5 rounded-full font-bold uppercase tracking-wider shrink-0">
                                PIC
                              </span>
                            </div>
                            <div className="text-xs text-gray-500 font-medium">
                              {displayPhone} • {displayKtp}
                            </div>
                          </div>
                        );
                      })()}

                      {/* Dashed Box for Other Participants */}
                      {participantCount > 1 && (
                        <div className="p-4 rounded-2xl border-2 border-dashed border-gray-200 bg-gray-50/50 flex items-center justify-center text-center font-bold text-sm text-gray-600 min-h-[72px]">
                          {participantCount - 1}x Peserta Lainnya
                        </div>
                      )}
                    </div>
                  </div>

                  {/* Pilihan Pembayaran Selection */}
                  {summaryData && (
                    <div className="space-y-4 pt-6 border-t border-gray-100 text-left">
                      <h3 className="font-bold text-gray-900 text-lg flex items-center gap-2">
                        <CreditCard size={18} className="text-primary-600" />
                        Pilihan Pembayaran
                      </h3>

                      <div className="space-y-4">
                        {/* Option 1: Bayar Penuh */}
                        <label
                          className={`block cursor-pointer p-4 rounded-2xl border-2 transition-all ${
                            selectedPaymentScheme === "FULL"
                              ? "border-primary-500 bg-primary-50/20"
                              : "border-gray-100 bg-white hover:border-gray-200"
                          }`}
                        >
                          <div className="flex items-center justify-between">
                            <div className="flex items-center gap-3">
                              <input
                                type="radio"
                                name="paymentScheme"
                                value="FULL"
                                checked={selectedPaymentScheme === "FULL"}
                                onChange={() => setSelectedPaymentScheme("FULL")}
                                className="w-4 h-4 text-primary-600 focus:ring-primary-500 border-gray-300 cursor-pointer"
                              />
                              <div>
                                <p className="font-bold text-gray-900 text-sm">Bayar Penuh (Lunas)</p>
                                <p className="text-[10px] text-gray-500 mt-0.5">Selesaikan seluruh tagihan sekarang</p>
                              </div>
                            </div>
                            <p className="font-bold text-gray-900 text-sm">{formatRupiah(summaryData.basePublicPrice ?? summaryData.final_amount ?? summaryData.totalAmount)}</p>
                          </div>
                        </label>

                        {/* Option 2: Bayar Bertahap */}
                        <div
                          className={`p-4 rounded-2xl border-2 transition-all ${
                            selectedPaymentScheme === "DP"
                              ? "border-primary-500 bg-primary-50/20"
                              : !summaryData?.dpEligible
                                ? "border-gray-100 bg-gray-50/50 opacity-50 cursor-not-allowed"
                                : "border-gray-100 bg-white hover:border-gray-200"
                          }`}
                        >
                          <label
                            className={`flex items-center gap-3 ${!summaryData?.dpEligible ? "cursor-not-allowed" : "cursor-pointer"}`}
                          >
                            <input
                              type="radio"
                              name="paymentScheme"
                              value="DP"
                              checked={selectedPaymentScheme === "DP"}
                              onChange={() => {
                                if (summaryData?.dpEligible) setSelectedPaymentScheme("DP");
                              }}
                              disabled={!summaryData?.dpEligible}
                              className={`w-4 h-4 text-primary-600 focus:ring-primary-500 border-gray-300 ${!summaryData?.dpEligible ? "cursor-not-allowed" : "cursor-pointer"}`}
                            />
                            <div>
                              <p className="font-bold text-gray-900 text-sm">Bayar Bertahap (Cicilan)</p>
                            </div>
                          </label>

                          {selectedPaymentScheme === "DP" && summaryData?.dpEligible && (
                            <div className="mt-4 pl-7 space-y-4">
                              <div>
                                <p className="text-xs font-bold text-gray-700">Tentukan Nominal DP</p>
                                <div className="flex items-center border border-gray-200 rounded-xl overflow-hidden mt-1.5 focus-within:border-primary-500 transition-colors">
                                  <span className="px-3 py-2 text-xs font-bold text-gray-500 bg-gray-50 border-r border-gray-200">
                                    Rp
                                  </span>
                                  <input
                                    type="text"
                                    value={customDpInput ? Number(customDpInput).toLocaleString("id-ID") : ""}
                                    onChange={(e) => {
                                      const rawValue = e.target.value.replace(/\D/g, "");
                                      setCustomDpInput(rawValue);
                                    }}
                                    className="flex-1 px-3 py-2 text-xs text-primary-600 font-extrabold outline-none bg-white"
                                    placeholder="Masukkan nominal DP"
                                  />
                                </div>

                                {/* Validasi Input DP */}
                                {selectedTrip?.dpMinimumAmount &&
                                  Number(customDpInput) <
                                    Number(selectedTrip.dpMinimumAmount) * participantCount && (
                                    <p className="text-xs font-bold text-red-500">
                                      Minimum DP adalah{" "}
                                      {formatRupiah(Number(selectedTrip.dpMinimumAmount) * participantCount)}
                                    </p>
                                  )}

                                {Number(customDpInput) >= (summaryData.basePublicPrice ?? summaryData.final_amount ?? summaryData.totalAmount) && (
                                  <p className="text-xs font-bold text-red-500 block mt-1">
                                    DP harus kurang dari total harga booking ({formatRupiah(summaryData.basePublicPrice ?? summaryData.final_amount ?? summaryData.totalAmount)})
                                  </p>
                                )}

                                {/* Info Sisa Pembayaran */}
                                {Number(customDpInput) < (summaryData.basePublicPrice ?? summaryData.final_amount ?? summaryData.totalAmount) && (
                                  <div className="border-t border-dashed border-gray-200 pt-4 mt-2">
                                    <p className="text-xs font-bold text-gray-700 mb-2">Jadwal Sisa Pembayaran:</p>
                                    <div className="flex items-center justify-between text-xs sm:text-sm text-gray-600">
                                      <span className="flex items-center gap-1.5 font-medium">
                                        <span className="size-1.5 rounded-full bg-primary-500" />
                                        Tahap 2{" "}
                                        <span className="text-[10px] text-gray-400">
                                          (H-{selectedTrip?.dpRepaymentDaysBefore ?? 14} Keberangkatan)
                                        </span>
                                      </span>
                                      <span className="font-bold text-gray-900">
                                        {formatRupiah(summaryData.remainingAmount)}
                                      </span>
                                    </div>
                                  </div>
                                )}
                              </div>
                            </div>
                          )}
                        </div>

                        {/* Warning Box for Disabled DP */}
                        {!summaryData?.dpEligible && selectedTrip?.dpEnabled === true && (
                          <div className="p-4 bg-red-50 border border-red-100 rounded-xl">
                            <div className="flex gap-3 text-red-700">
                              <Info className="w-5 h-5 shrink-0" />
                              <div>
                                <p className="text-sm font-bold">Pilihan Cicilan Dikunci</p>
                                <p className="text-sm mt-1 text-red-600">
                                  Pembayaran DP hanya tersedia hingga H-{(selectedTrip?.dpRepaymentDaysBefore ?? 7) + 1} sebelum
                                  keberangkatan. Mulai H-{selectedTrip?.dpRepaymentDaysBefore ?? 7}, pembayaran wajib dilakukan
                                  secara penuh (lunas).
                                </p>
                              </div>
                            </div>
                          </div>
                        )}
                      </div>
                    </div>
                  )}

                  {/* Metode Pembayaran Selection */}
                  <div className="space-y-4 pt-6 border-t border-gray-100">
                    <h3 className="font-bold text-gray-900 text-lg flex items-center gap-2">
                      <CreditCard size={18} className="text-primary-600" />
                      Metode Pembayaran
                      {!selectedPaymentMethod && (
                        <span className="text-[10px] bg-red-50 text-red-500 px-2 py-0.5 rounded-full uppercase tracking-tighter">
                          Wajib Dipilih
                        </span>
                      )}
                    </h3>
                    <button
                      type="button"
                      disabled={isSubmitting}
                      onClick={() => !isSubmitting && setIsPaymentModalOpen(true)}
                      className={`w-full p-5 rounded-2xl border-2 transition-all flex items-center justify-between group ${
                        selectedPaymentMethod
                          ? "border-primary-500 bg-primary-50/50 shadow-md shadow-primary-100/50"
                          : "border-dashed border-gray-200 bg-gray-50 hover:border-primary-400 hover:bg-primary-50"
                      } ${isSubmitting ? "opacity-75 cursor-not-allowed" : ""}`}
                    >
                      <div className="flex items-center gap-4">
                        <div
                          className={`w-14 h-14 rounded-xl flex items-center justify-center transition-all ${
                            selectedPaymentMethod
                              ? "bg-white shadow-sm"
                              : "bg-white text-gray-400 group-hover:text-primary-500 shadow-sm"
                          }`}
                        >
                          {selectedPaymentMethod?.image ? (
                            <img src={selectedPaymentMethod.image} alt="" className="w-10 h-10 object-contain" />
                          ) : (
                            <CreditCard size={28} />
                          )}
                        </div>
                        <div className="text-left">
                          <p
                            className={`text-sm font-bold ${
                              selectedPaymentMethod ? "text-gray-900" : "text-gray-500 group-hover:text-primary-600"
                            }`}
                          >
                            {selectedPaymentMethod?.name || "Pilih Metode Pembayaran"}
                          </p>
                          <p className="text-xs text-gray-400 mt-0.5">
                            {selectedPaymentMethod?.name
                              ? "Metode pembayaran terpilih"
                              : "Klik untuk memilih jenis bank atau e-wallet"}
                          </p>
                        </div>
                      </div>
                      <div
                        className={`w-10 h-10 rounded-full flex items-center justify-center transition-colors ${
                          selectedPaymentMethod
                            ? "bg-primary-100 text-primary-600"
                            : "bg-gray-100 text-gray-400 group-hover:bg-primary-100 group-hover:text-primary-600"
                        }`}
                      >
                        <ChevronRight size={20} />
                      </div>
                    </button>
                  </div>

                  <div className="pt-6 border-t border-gray-100">
                    <SummaryPrices isStep4 />
                  </div>
                </div>
              </div>
        )}

        {/* ════════════════════ Fixed Floating Bottom Bar (All Steps) ════════════════════ */}
        {currentStep < 5 && (
          <div className="fixed bottom-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-md border-t border-gray-200/90 shadow-[0_-10px_30px_rgba(0,0,0,0.08)] py-3 px-4 sm:px-6 transition-all duration-300">
            <div className="max-w-7xl mx-auto flex items-center justify-between gap-4">
              {/* Left Side: Back Button & Trip Preview */}
              <div className="flex items-center gap-3 sm:gap-4 min-w-0">
                <button
                  type="button"
                  disabled={isSubmitting}
                  onClick={goBack}
                  className={`inline-flex items-center gap-2 px-4 sm:px-5 py-2.5 text-sm font-bold border border-gray-200 rounded-xl text-gray-600 hover:bg-gray-50 transition-all active:scale-95 bg-white shrink-0 ${
                    isSubmitting ? "opacity-50 cursor-not-allowed" : ""
                  }`}
                >
                  <ArrowLeft size={16} />
                  <span>Kembali</span>
                </button>

                {selectedTrip ? (
                  <div className="hidden sm:flex items-center gap-3 border-l border-gray-200 pl-4 min-w-0">
                    <div className="w-9 h-9 rounded-lg bg-primary-50 flex items-center justify-center text-primary-500 overflow-hidden shrink-0">
                      {selectedTrip.image || selectedTrip.images?.[0]?.images?.[0] ? (
                        <img
                          src={selectedTrip.image || selectedTrip.images?.[0]?.images?.[0]}
                          alt=""
                          className="w-full h-full object-cover"
                        />
                      ) : (
                        <MapPin size={16} />
                      )}
                    </div>
                    <div className="text-left min-w-0">
                      <p className="text-[10px] text-gray-400 font-bold uppercase tracking-wider">
                        {selectedTripType === "private" ? "Private Trip" : "Open Trip"} • {participantCount} pax {date ? `• ${dayjs(date).format("DD MMM YYYY")}` : ""}
                      </p>
                      <h4 className="text-xs font-extrabold text-gray-800 line-clamp-1">
                        {selectedTrip.cardTitle || selectedTrip.title}
                      </h4>
                    </div>
                  </div>
                ) : (
                  <div className="hidden sm:block border-l border-gray-100 pl-4 text-left">
                    <p className="text-xs font-semibold text-gray-400">Pilih salah satu trip untuk melanjutkan</p>
                  </div>
                )}
              </div>

              {/* Right Side: Total Price & Next / Action Button */}
              <div className="flex items-center gap-3 sm:gap-5 shrink-0">
                {/* Total Tagihan (Hanya untuk Step 2, 3, 4) */}
                {currentStep > 1 && (
                  <div className="text-right flex flex-col justify-center border-l border-gray-200 pl-3 sm:pl-4">
                    <span className="text-[10px] text-gray-400 font-bold uppercase tracking-wider block">
                      {selectedPaymentScheme === "DP" && summaryData?.dpAmount
                        ? "Total DP"
                        : "Total Tagihan"}
                    </span>
                    {isLoadingSummary ? (
                      <div className="h-5 w-20 sm:w-24 bg-gray-200 animate-pulse rounded mt-0.5" />
                    ) : summaryData ? (
                      <span className="text-base sm:text-lg font-black text-primary-600 tracking-tight leading-none">
                        {formatRupiah(
                          selectedPaymentScheme === "DP" && summaryData?.dpAmount
                            ? summaryData.dpAmount
                            : (summaryData.basePublicPrice ?? summaryData.final_amount ?? summaryData.totalAmount ?? 0)
                        )}
                      </span>
                    ) : (
                      <span className="text-xs font-bold text-gray-400">-</span>
                    )}
                  </div>
                )}

                <button
                  type="button"
                  disabled={
                    (currentStep === 1 && (!selectedTrip || isSubmitting)) ||
                    (currentStep === 2 && (!date || participantCount < 1 || !canBookingByStatus)) ||
                    (currentStep === 4 &&
                      (!selectedPaymentMethod ||
                        (selectedPaymentScheme === "DP" &&
                          (!customDpInput ||
                            Number(customDpInput) < Number(selectedTrip?.dpMinimumAmount) * participantCount ||
                            Number(customDpInput) >= (summaryData?.basePublicPrice ?? summaryData?.final_amount ?? summaryData?.totalAmount ?? totalPrice))))) ||
                    isLoadingSummary ||
                    isSubmitting
                  }
                  onClick={goNext}
                  className="px-6 sm:px-8 py-2.5 sm:py-3 text-sm font-bold text-white rounded-xl transition-all shadow-md active:scale-95 flex items-center justify-center gap-2 bg-primary-600 hover:bg-primary-700 shadow-primary-200 disabled:bg-gray-200 disabled:text-gray-400 disabled:shadow-none disabled:cursor-not-allowed"
                >
                  {isLoadingSummary || isSubmitting ? (
                    <span className="flex items-center gap-2">
                      <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin"></div>
                      {isSubmitting ? "Memproses..." : "Processing..."}
                    </span>
                  ) : currentStep === 4 ? (
                    "Bayar Sekarang"
                  ) : currentStep === 3 ? (
                    "Lanjut ke Pembayaran"
                  ) : (
                    <>
                      <span>Lanjutkan</span>
                      <ChevronRight size={16} />
                    </>
                  )}
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {isPaymentModalOpen && (
        <PaymentMethodModal
          onClose={() => setIsPaymentModalOpen(false)}
          onSelectPayment={(method) => setSelectedPaymentMethod(method)}
          totalPrice={summaryData?.final_amount ?? summaryData?.totalAmount ?? totalPrice}
        />
      )}

      {isSlotSoldOutModalOpen && (
        <SlotSoldOutModal
          onResetDateAndTrip={handleResetDateAndTrip}
        />
      )}
    </>
  );
}
