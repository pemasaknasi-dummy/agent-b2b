import { Fragment, useCallback, useEffect, useMemo, useState } from "react";
import { Link, useParams } from "react-router";
import { BookingAgentSubmission } from "./type-submission";

import dayjs from "dayjs";
import {
  fetchAgentBookingDetail,
  fetchTripData,
  fetchParticipantLogs,
  createRepaymentInvoice,
  fetchAddParticipantsSummary,
  addParticipants,
  updateParticipants,
  orderAdditional,
} from "../../services/bookings/booking-detail-api";
import {
  Calendar,
  MapPin,
  Users,
  Clock,
  XCircle,
  ArrowLeft,
  ExternalLink,
  X,
  User,
  Phone,
  Mail,
  CreditCard,
  Cake,
  Package,
  Plus,
  Minus,
  Flag,
  Check,
  Building2,
  Wallet,
  Smartphone,
  ChevronRight,
  Hourglass,
  AlertTriangle,
  Loader2,
} from "lucide-react";

import { Modal } from "../../components/ui/modal";
import { Dialog, Transition } from "@headlessui/react";
import toast from "react-hot-toast";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";


interface SubOption {
  id: string;
  name: string;
  image: string;
}

interface PaymentMethod {
  id: string;
  label: string;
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
      color: "blue",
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
      blue: "bg-blue-50 text-blue-600",
      purple: "bg-purple-50 text-purple-600",
      emerald: "bg-emerald-50 text-emerald-600",
      amber: "bg-amber-50 text-amber-600",
    };
    return colors[color] || colors.blue;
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
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-[9999] p-4">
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
                className={`border rounded-2xl overflow-hidden transition-all duration-200 ${isMethodQrisDisabled ? "opacity-50" : isExpanded ? "border-blue-500 ring-4 ring-blue-50" : "border-gray-100"}`}
              >
                <button
                  type="button"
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
                          type="button"
                          key={sub.id}
                          onClick={() => setSelectedSub({ methodId: method.id, sub })}
                          className={`p-3 rounded-xl border-2 transition-all text-left flex items-center gap-2 ${
                            selectedSub?.sub.id === sub.id
                              ? "border-blue-500 bg-white shadow-md shadow-blue-100"
                              : "border-transparent bg-white hover:border-gray-200"
                          }`}
                        >
                          <img src={sub.image} alt="" className="w-8 h-8 object-contain" />
                          <span className="text-xs font-bold text-gray-800">{sub.name}</span>
                          {selectedSub?.sub.id === sub.id && <Check size={14} className="ml-auto text-blue-600" />}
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
            type="button"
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

// ─── Counter Component ──────────────────────────────────────────────────────
function Counter({
  value,
  onChange,
  min = 0,
  size = "sm",
  variant = "default",
  disabledIncrement,
  disabledDecrement,
}: {
  value: number;
  onChange: (v: number) => void;
  min?: number;
  size?: "sm" | "lg";
  variant?: "default" | "split";
  disabledIncrement?: boolean;
  disabledDecrement?: boolean;
}) {
  const isLg = size === "lg";
  const isSplit = variant === "split";

  if (isSplit) {
    return (
      <div className="flex items-center gap-3">
        <button
          type="button"
          disabled={disabledDecrement}
          onClick={() => onChange(Math.max(min, value - 1))}
          className={`disabled:cursor-not-allowed disabled:text-gray-200 disabled:bg-gray-100 ${isLg ? "w-12 h-12 rounded-xl" : "w-8 h-8 rounded-lg"} flex items-center justify-center border border-gray-200 text-gray-500 hover:bg-gray-50 transition-colors bg-white`}
        >
          <Minus size={isLg ? 18 : 14} />
        </button>
        <div className={`${isLg ? "w-8 text-xl" : "w-4 text-sm"} text-center font-semibold text-gray-800`}>{value}</div>
        <button
          type="button"
          disabled={disabledIncrement}
          onClick={() => onChange(value + 1)}
          className={`disabled:cursor-not-allowed disabled:text-gray-200 disabled:bg-gray-100 ${isLg ? "w-12 h-12 rounded-xl" : "w-8 h-8 rounded-lg"} flex items-center justify-center border border-gray-200 text-gray-500 hover:bg-gray-50 transition-colors bg-white`}
        >
          <Plus size={isLg ? 18 : 14} />
        </button>
      </div>
    );
  }

  return (
    <div
      className={`flex items-center border border-gray-200 rounded-lg overflow-hidden bg-white shadow-sm ${isLg ? "h-12" : "h-9"}`}
    >
      <button
        type="button"
        disabled={disabledDecrement}
        onClick={() => onChange(Math.max(min, value - 1))}
        className="px-3 hover:bg-gray-50 text-gray-500 disabled:text-gray-200 disabled:bg-gray-50 transition-colors"
      >
        <Minus size={isLg ? 16 : 14} />
      </button>
      <div
        className={`flex-1 min-w-[40px] text-center font-bold text-gray-800 border-x border-gray-100 ${isLg ? "text-lg" : "text-sm"}`}
      >
        {value}
      </div>
      <button
        type="button"
        disabled={disabledIncrement}
        onClick={() => onChange(value + 1)}
        className="px-3 hover:bg-gray-50 text-gray-500 disabled:text-gray-200 disabled:bg-gray-50 transition-colors"
      >
        <Plus size={isLg ? 16 : 14} />
      </button>
    </div>
  );
}

function getStatusBadge(status: string) {
  switch (status) {
    case "paid":
      return { label: "Paid", bg: "bg-green-100", text: "text-green-700" };
    case "partial":
      return { label: "Sebagian (DP)", bg: "bg-blue-100", text: "text-blue-700" };
    case "expired":
      return { label: "Expired", bg: "bg-gray-100", text: "text-gray-500" };
    default:
      return { label: "Pending", bg: "bg-orange-100", text: "text-orange-700" };
  }
}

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
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-blue-100 text-blue-800">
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

const EXPIRATION_MINUTES = import.meta.env.DEV ? 3 : 45;

const CountdownTimer = ({ createdAt }: { createdAt: string }) => {
  const [timeLeft, setTimeLeft] = useState("");

  useEffect(() => {
    const updateTimer = () => {
      const now = dayjs();
      const start = dayjs(createdAt);
      const end = start.add(EXPIRATION_MINUTES, "minute");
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

  if (timeLeft === "EXPIRED") return <span className="text-red-500">WAKTU PEMBAYARAN HABIS</span>;
  return (
    <div className="flex flex-col items-center p-3 bg-orange-50 border border-orange-100 rounded-lg">
      <span className="text-[10px] text-orange-400 uppercase font-bold tracking-widest mb-1">
        Batas Waktu Pembayaran
      </span>
      <span className="text-2xl font-mono font-bold text-orange-600">{timeLeft}</span>
    </div>
  );
};

const CountdownTimerInline = ({ createdAt }: { createdAt: string }) => {
  const [timeLeft, setTimeLeft] = useState("");

  useEffect(() => {
    const updateTimer = () => {
      const now = dayjs();
      const start = dayjs(createdAt);
      const end = start.add(EXPIRATION_MINUTES, "minute");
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

  if (timeLeft === "EXPIRED") return <span className="text-red-500 font-bold text-sm">WAKTU PEMBAYARAN HABIS</span>;
  return <span className="font-mono font-bold text-orange-600">({timeLeft})</span>;
};

function formatRupiah(n: number | undefined | null) {
  if (!n && n !== 0) return "-";
  return `Rp ${n.toLocaleString("id-ID")}`;
}

const PAYMENT_METHOD_LABELS: Record<string, string> = {
  bank_transfer: "Bank Transfer",
  after_trip: "After Trip",
  cash: "Cash",
  other: "Lainnya",
  xendit_invoice: "Xendit Invoice",
  bca: "Virtual Account - BCA",
  mandiri: "Virtual Account - Mandiri",
  bni: "Virtual Account - BNI",
  bri: "Virtual Account - BRI",
  bjb: "Virtual Account - BJB",
  sahabat_sampoerna: "Virtual Account - Sahabat Sampoerna",
  permata: "Virtual Account - Permata",
  cimb: "Virtual Account - CIMB Niaga",
  ovo: "E-Wallet - OVO",
  astrapay: "E-Wallet - AstraPay",
  astraPay: "E-Wallet - AstraPay",
  akulaku: "Paylater - Akulaku",
  qris: "QRIS",
};

// ── Order Additional: Normalize available additionals from trip data ──
const normalizeAdditionals = (trip: any) => {
  const tripAdditionals = trip?.additionals || [];
  if (tripAdditionals.length === 0) return [];
  const destination = trip?.destinations?.[0];
  if (!destination) return [];

  const infoMap = new Map<number, { name: string; unit: string }>(
    destination?.additionals?.map((a: any) => [
      a?.id,
      { name: a?.name, unit: a?.unit },
    ])
  );
  const priceMap = new Map<
    number,
    { basePrice: number; price: number; promoPrice: number | null }
  >(
    destination?.additional_prices?.map((p: any) => [
      p?.additionalId,
      {
        basePrice: p?.basePrice,
        price: p?.price,
        promoPrice: p?.promoPrice,
      },
    ])
  );

  return tripAdditionals
    .filter((item: any) => !item.isRequired)
    .map((item: any) => {
      const info = infoMap.get(item?.additionalId);
      const prices = priceMap.get(item?.additionalId);
      return {
        additionalId: item?.additionalId,
        name: info?.name || item?.additional?.name || "Unknown",
        unit: info?.unit || item?.additional?.unit || "-",
        basePrice: prices?.basePrice ?? 0,
        price: prices?.price ?? item?.price ?? 0,
        promoPrice: prices?.promoPrice ?? null,
        isRequired: item?.isRequired ?? false,
      };
    });
};

// ─── Component ───────────────────────────────────────────────────────────────

const openPaymentWindowWithLoading = (title: string = "Menyiapkan Pembayaran") => {
  const paymentWindow = window.open("", "_blank");
  if (paymentWindow) {
    paymentWindow.document.write(`
      <!DOCTYPE html>
      <html>
        <head>
          <title>${title}...</title>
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
              width: 40px;
              height: 40px;
              border: 3px solid #e2e8f0;
              border-top: 3px solid #2563eb;
              border-radius: 50%;
              animation: spin 1s linear infinite;
              margin: 0 auto 16px;
            }
            @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
          </style>
        </head>
        <body>
          <div class="card">
            <div class="spinner"></div>
            <h3 style="margin: 0 0 8px; font-size: 18px; font-weight: 700; color: #0f172a;">${title}</h3>
            <p style="margin: 0; font-size: 14px; color: #64748b;">Mohon tunggu, Anda akan otomatis diarahkan ke halaman pembayaran Xendit...</p>
          </div>
        </body>
      </html>
    `);
  }
  return paymentWindow;
};

export default function DetailBooking() {
  const { id } = useParams<{ id: string }>();
  const [data, setData] = useState<BookingAgentSubmission | null>(null);
  const [tripData, setTripData] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [isPaymentProofModalOpen, setIsPaymentProofModalOpen] = useState(false);
  const [isAddParticipantModalOpen, setIsAddParticipantModalOpen] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);
   const [isPaymentMethodModalOpen, setIsPaymentMethodModalOpen] = useState(false);
  const [repaymentPaymentObj, setRepaymentPaymentObj] = useState<any | null>(null);
  const [isGeneratingRepayment, setIsGeneratingRepayment] = useState(false);

  const handleConfirmRepaymentPayment = async (selectedMethod: PaymentMethod) => {
    if (!repaymentPaymentObj || !data?.id) return;
    const paymentWindow = openPaymentWindowWithLoading("Menyiapkan Pembayaran Pelunasan");
    setIsGeneratingRepayment(true);
    try {
      const json = await createRepaymentInvoice(data.id, selectedMethod.id);

      if (json.invoiceUrl) {
        await fetchBookingData(false);
        if (paymentWindow) {
          paymentWindow.location.href = json.invoiceUrl;
        } else {
          window.open(json.invoiceUrl, "_blank");
        }
      } else {
        if (paymentWindow) paymentWindow.close();
        toast.error("Invoice URL tidak ditemukan");
      }
    } catch (err: any) {
      if (paymentWindow) paymentWindow.close();
      toast.error(err.message || "Gagal memproses pembayaran pelunasan");
    } finally {
      setIsGeneratingRepayment(false);
      setIsPaymentMethodModalOpen(false);
      setRepaymentPaymentObj(null);
    }
  };

  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [editParticipants, setEditParticipants] = useState<any[]>([]);
  const [editErrors, setEditErrors] = useState<any[]>([]);
  const [isEditing, setIsEditing] = useState(false);

  const [newParticipantsCount, setNewParticipantsCount] = useState(1);
  const [newParticipants, setNewParticipants] = useState<any[]>([
    { name: "", email: "", noKtp: "", phone: "", gender: "", dateOfBirth: "", meetingPointId: "" },
  ]);
  const [participantErrors, setParticipantErrors] = useState<any[]>([]);
  const [selectedAdditionals, setSelectedAdditionals] = useState<any[]>([]);
  const [selectedPaymentMethod, setSelectedPaymentMethod] = useState<string>("");
  const [expandedCategory, setExpandedCategory] = useState<string | null>(null);

  const paymentMethods = [
    {
      id: "va",
      name: "Virtual Account",
      icon: Building2,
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
      options: [
        { id: "OVO", name: "OVO", image: "/images/payment-method/ovo.png" },
        { id: "ASTRAPAY", name: "AstraPay", image: "/images/payment-method/astra-pay.png" },
      ],
    },
    {
      id: "paylater",
      name: "Paylater",
      icon: Hourglass,
      options: [{ id: "AKULAKU", name: "Akulaku", image: "/images/payment-method/akulaku.png" }],
    },
    {
      id: "QRIS",
      name: "QRIS",
      image: "/images/payment-method/qris.png",
      icon: Smartphone,
    },
  ];

  const [addSummaryData, setAddSummaryData] = useState<any>(null);
  const [addSummaryLoading, setAddSummaryLoading] = useState(false);
  const [auditLogs, setAuditLogs] = useState<any[]>([]);
  const [isLogModalOpen, setIsLogModalOpen] = useState(false);

  // ── Order Additional States ──
  const [isOrderAdditionalModalOpen, setIsOrderAdditionalModalOpen] = useState(false);
  const [additionalQuantities, setAdditionalQuantities] = useState<any[]>([]);
  const [isOrderingAdditional, setIsOrderingAdditional] = useState(false);

  const fetchAuditLogs = useCallback(async () => {
    if (!id) return;
    try {
      const json = await fetchParticipantLogs(id);
      setAuditLogs(json.items || []);
    } catch (err) {
      console.error("Gagal mengambil log audit:", err);
    }
  }, [id]);

  const fetchBookingData = useCallback(
    async (showSpinner = false) => {
      if (!id) return;
      if (showSpinner) {
        setLoading(true);
      }
      try {
        const json = await fetchAgentBookingDetail(id);
        setData(json);
        if (json.tripId) {
          try {
            const tripJson = await fetchTripData(json.tripId);
            setTripData(tripJson);
          } catch (e) {
            console.error(e);
          }
        }
        fetchAuditLogs();
      } catch (err: any) {
        setError(err.message);
      } finally {
        if (showSpinner) {
          setLoading(false);
        }
      }
    },
    [id, fetchAuditLogs],
  );

  useEffect(() => {
    fetchBookingData(true);
  }, [fetchBookingData]);

  useEffect(() => {
    const handleFocusOrPageshow = () => {
      fetchBookingData(false);
    };

    window.addEventListener("focus", handleFocusOrPageshow);
    window.addEventListener("pageshow", handleFocusOrPageshow);

    return () => {
      window.removeEventListener("focus", handleFocusOrPageshow);
      window.removeEventListener("pageshow", handleFocusOrPageshow);
    };
  }, [fetchBookingData]);

  useEffect(() => {
    if (tripData?.additionals) {
      const initialAdditionals = tripData.additionals
        .filter((ad: any) => ad.isRequired)
        .map((ad: any) => ({
          additionalId: ad.additionalId,
          label: ad.additional?.name || "-",
          price: ad.price || ad.additional?.price || 0,
          qty: newParticipantsCount,
          isRequired: true,
        }));
      setSelectedAdditionals(initialAdditionals);
    }
  }, [tripData, isAddParticipantModalOpen]);

  useEffect(() => {
    setSelectedAdditionals((prev) =>
      prev.map((item) => ({
        ...item,
        qty: item.isRequired ? newParticipantsCount : Math.min(item.qty, newParticipantsCount),
      })),
    );
  }, [newParticipantsCount]);

  // ── Fetch add-participant price summary from backend ──
  // Uses the latest agent commission percentage (not the one from the original booking)
  const fetchAddParticipantSummary = useCallback(async () => {
    if (!data?.id || !isAddParticipantModalOpen || newParticipantsCount <= 0) return;
    setAddSummaryLoading(true);
    try {
      const additionalPayload = selectedAdditionals
        .filter((a) => a.qty > 0)
        .map((a) => ({ additionalId: a.additionalId, quantity: a.qty }));

      const json = await fetchAddParticipantsSummary(data.id, newParticipantsCount, additionalPayload);
      setAddSummaryData(json);
    } catch (err) {
      console.error("Failed to fetch add-participant summary:", err);
      setAddSummaryData(null);
    } finally {
      setAddSummaryLoading(false);
    }
  }, [data?.id, isAddParticipantModalOpen, newParticipantsCount, selectedAdditionals]);

  // Debounced fetch for summary
  useEffect(() => {
    if (!isAddParticipantModalOpen) {
      setAddSummaryData(null);
      return;
    }
    const timer = setTimeout(() => {
      fetchAddParticipantSummary();
    }, 400);
    return () => clearTimeout(timer);
  }, [fetchAddParticipantSummary, isAddParticipantModalOpen]);

  // ── Order Additional: Normalize available additionals from trip data ──
  const availableAdditionals = useMemo(
    () => normalizeAdditionals(data?.trip),
    [data?.trip]
  );

  // Initialize additional quantities when availableAdditionals change
  useEffect(() => {
    if (!availableAdditionals?.length) return;
    setAdditionalQuantities(
      availableAdditionals.map((item: any) => ({
        ...item,
        additionalId: item.additionalId,
        quantity: 0,
      }))
    );
  }, [availableAdditionals]);

  const additionalTotalPrice = useMemo(() => {
    return additionalQuantities.reduce(
      (sum, item) => sum + (item.promoPrice ?? item.price) * item.quantity,
      0
    );
  }, [additionalQuantities]);

  // Detect pending additional payment (TB-ADDL- prefix)
  const pendingAdditionalPayment = useMemo(() => {
    const payments = (data?.payload as any)?.payments;
    return payments?.find(
      (p: any) => p.status?.toUpperCase() === "PENDING" && p.orderId?.startsWith("TB-ADDL-")
    ) || null;
  }, [data?.payload]);

  // Check if the agent can order additional services
  const hasPaidPayment = useMemo(() => {
    const payments = (data?.payload as any)?.payments;
    return payments?.some((p: any) =>
      ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(p.status?.toUpperCase())
    );
  }, [data?.payload]);

  const paidAdditionalOrders = useMemo(() => {
    if (!data) return [];
    const payload = data.payload as any;

    const rawList = (data as any)?.additionalOrder || (data as any)?.additional_order || payload?.additional_order || [];
    if (Array.isArray(rawList) && rawList.length > 0) {
      const map: Record<string, { name: string; quantity: number }> = {};
      rawList.forEach((ao: any) => {
        const tripAdd = data.trip?.additionals?.find((ta: any) => Number(ta.additionalId) === Number(ao.additionalId));
        const name = (ao.name || ao.label || tripAdd?.additional?.name || (ao.additionalId ? `Additional #${ao.additionalId}` : null) || "").trim();
        const qty = Number(ao.quantity ?? ao.qty ?? 0);

        if (name && qty > 0) {
          const key = name.toLowerCase();
          if (map[key]) {
            map[key].quantity += qty;
          } else {
            map[key] = { name, quantity: qty };
          }
        }
      });

      const parsedList = Object.values(map);
      if (parsedList.length > 0) return parsedList;
    }

    // Fallback scan payments if additional_order array is empty
    const map: Record<string, { name: string; quantity: number }> = {};
    const tripTitleLower = (data.trip?.title || "").trim().toLowerCase();
    const payments = payload?.payments || [];

    if (Array.isArray(payments)) {
      payments.forEach((pmt: any) => {
        const isPaid = ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(pmt.status?.toUpperCase());
        if (!isPaid) return;

        const items = pmt.items || pmt.rawResponse?.items || [];
        if (Array.isArray(items)) {
          items.forEach((item: any) => {
            const itemName = (item.name || "").trim();
            const itemNameLower = itemName.toLowerCase();

            if (!itemName) return;
            if (itemNameLower === tripTitleLower) return;
            if (itemNameLower.includes("down payment") || itemNameLower.includes("pelunasan")) return;
            if (itemNameLower.startsWith("penambahan peserta")) return;
            if (itemNameLower === "unique number" || itemNameLower.includes("unique")) return;
            if (itemNameLower.includes("layanan transaksi") || item.id === "admin-fee-dp") return;

            const suffixMatch = itemName.match(/\s*\(\+(\d+)\)\s*$/);
            let baseName = itemName.replace(/\s*\(\+\d+\)\s*$/, "").replace(/\s*\(Tambahan\)\s*$/i, "").trim();
            const actualQty = suffixMatch ? Number(suffixMatch[1]) : Number(item.quantity ?? 1);

            if (baseName && actualQty > 0) {
              const key = baseName.toLowerCase();
              map[key] = { name: baseName, quantity: (map[key]?.quantity || 0) + actualQty };
            }
          });
        }
      });
    }

    return Object.values(map).filter((item) => item.quantity > 0);
  }, [data]);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="h-10 w-10 animate-spin rounded-full border-4 border-gray-300 border-t-blue-500" />
      </div>
    );
  }

  if (error || !data) {
    return (
      <div className="flex flex-col items-center justify-center h-64 gap-2">
        <XCircle className="text-red-400" size={40} />
        <p className="text-gray-500">{error || "Data tidak ditemukan"}</p>
      </div>
    );
  }

  const statusBadge = getStatusBadge(data.status);
  const payload = data.payload as any;
  const participants = payload?.participants ?? [];
  const pricePerPax = Number(payload?.pricePerPax) ?? 0;
  const agentCommission = data?.agent?.commissionPercentage ?? data?.agent?.commisionPercentage ?? 0;
  const latestPricePerPax = Math.round(
    Number(data?.trip?.price ?? tripData?.price ?? payload?.pricePerPax ?? 0) *
      (1 - Number(agentCommission || 0) / 100),
  );
  const totalPrice = payload?.totalPrice ?? 0;
  const participantCount = payload?.slots ?? participants.length;
  const tripTitle = data.trip?.title ?? "-";
  const tripDays = data.trip?.days;
  const tripDate = data.tripDate?.date;
  const tripDestination = (data as any)?.trip?.destinations?.[0]?.title ?? (data as any)?.trip?.location ?? "";
  const bookingCode = `BK-${String(data.id).padStart(8, "0")}`;

  const availableDateInfo = tripData?.availableDates?.find((d: any) => d.id === data.tripDateId);
  const isGuarantee = data.tripDate?.isGuarantee || payload?.tripType === "private";
  const quota = isGuarantee ? 15 : (data.tripDate?.quota ?? availableDateInfo?.quota ?? 0);
  const bookedSlots = isGuarantee
    ? (payload?.slots ?? data.slots ?? 0)
    : (data.tripDate?.booked ??
      availableDateInfo?.bookings
        ?.filter((b: any) => b.payment?.status === "PAID" || b.status?.name === "PAID")
        .reduce((sum: number, b: any) => sum + b.slots, 0) ??
      0);
  const remainingSlots = quota - bookedSlots;

  const isFirstPaymentPaid =
    payload?.payments && payload.payments.length > 0
      ? ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(payload.payments[0].status?.toUpperCase())
      : data.status === "paid";

  const dpPaymentObj = payload?.payments?.find((p: any) => p.orderId?.endsWith("-DP"));
  const isDpPaidObj = dpPaymentObj
    ? ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(dpPaymentObj.status?.toUpperCase())
    : true;

  const hasBlockingPendingPayment = payload?.payments?.some((p: any) => {
    const isPending = p.status?.toUpperCase() === "PENDING";
    const isFinalPayment = p.orderId?.endsWith("-FINAL");
    if (isPending) {
      if (isFinalPayment && isDpPaidObj) {
        return false;
      }
      return true;
    }
    return false;
  });

  const hasPendingPayment = payload?.payments?.some((p: any) => p.status?.toUpperCase() === "PENDING");
  const maxQuantity = participantCount || 1;

  const handleIncreaseAdditional = (id: number, maxAllowed: number = maxQuantity) => {
    setAdditionalQuantities((prev) =>
      prev.map((item) =>
        item.additionalId === id && item.quantity < maxAllowed
          ? { ...item, quantity: item.quantity + 1 }
          : item
      )
    );
  };

  const handleDecreaseAdditional = (id: number) => {
    setAdditionalQuantities((prev) =>
      prev.map((item) =>
        item.additionalId === id && item.quantity > 0
          ? { ...item, quantity: item.quantity - 1 }
          : item
      )
    );
  };

  const hasSelectedAdditionalItems = additionalQuantities.some((q) => q.quantity > 0);

  const canOrderAdditional = hasPaidPayment &&
    data?.tripDate?.status?.toLowerCase() === "pending" &&
    !pendingAdditionalPayment &&
    availableAdditionals.length > 0;

  // Handle ordering additional services
  const handleOrderAdditionalSubmit = async (selectedPayment: string) => {
    if (!hasSelectedAdditionalItems) {
      toast.error("Pilih minimal 1 layanan tambahan");
      return;
    }
    if (!selectedPayment) {
      toast.error("Silakan pilih metode pembayaran");
      return;
    }

    const paymentWindow = openPaymentWindowWithLoading("Menyiapkan Layanan Tambahan");
    setIsOrderingAdditional(true);
    try {
      const additionalOrderPayload = additionalQuantities
        .filter((item) => item.quantity > 0)
        .map((item) => ({
          additionalId: item.additionalId,
          quantity: item.quantity,
        }));

      const json = await orderAdditional(data.id, selectedPayment, additionalOrderPayload);

      if (json.invoiceUrl) {
        if (paymentWindow) {
          paymentWindow.location.href = json.invoiceUrl;
        } else {
          window.open(json.invoiceUrl, "_blank");
        }
        toast.success("Invoice berhasil dibuat! Silakan selesaikan pembayaran.");
      } else {
        if (paymentWindow) paymentWindow.close();
        toast.error("Gagal memproses pesanan layanan tambahan");
      }

      setIsOrderAdditionalModalOpen(false);
      // Reset quantities
      setAdditionalQuantities((prev) => prev.map((item) => ({ ...item, quantity: 0 })));
      fetchBookingData();
    } catch (err: any) {
      if (paymentWindow) paymentWindow.close();
      console.error("Order additional error:", err);
      toast.error(err.message || "Gagal memproses pesanan layanan tambahan");
    } finally {
      setIsOrderingAdditional(false);
    }
  };

  const handleAddParticipantSubmit = async () => {
    // Validation
    const newErrors: any[] = newParticipants.map((p) => {
      const errors: any = {};
      if (!p.name.trim()) errors.name = "Nama wajib diisi";

      const phoneTrim = p.phone.trim();
      if (phoneTrim) {
        if (phoneTrim.startsWith("0")) {
          if (!phoneTrim.startsWith("08")) {
            errors.phone = "No HP lokal harus diawali 08";
          } else if (phoneTrim.length < 9 || phoneTrim.length > 13) {
            errors.phone = "No HP lokal harus antara 9-13 digit";
          }
        } else {
          const digitsOnly = phoneTrim.replace(/\+/g, "");
          if (!/^\+?[0-9]+$/.test(phoneTrim)) {
            errors.phone = "No HP hanya boleh berisi angka dan diawali '+'";
          } else if (digitsOnly.length < 9 || digitsOnly.length > 15) {
            errors.phone = "No HP internasional/kode negara harus antara 9-15 digit";
          }
        }
      }

      // Email optional, validate format only if filled
      if (p.email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(p.email.trim())) {
        errors.email = "Format email tidak valid";
      }

      // noKtp optional, validate length only if filled
      if (p.noKtp.trim() && p.noKtp.length !== 16) {
        errors.noKtp = "No KTP harus 16 digit";
      }

      return errors;
    });

    setParticipantErrors(newErrors);

    const hasErrors = newErrors.some((err) => Object.keys(err).length > 0);
    if (hasErrors) {
      toast.error("Mohon periksa kembali data peserta");
      return;
    }

    if (!selectedPaymentMethod) {
      toast.error("Pilih metode pembayaran terlebih dahulu");
      return;
    }

    const paymentWindow = openPaymentWindowWithLoading("Menyiapkan Pembayaran Peserta");
    setIsSubmitting(true);
    try {
      const participantPayload = newParticipants.map((p) => ({
        ...p,
        noKtp: p.noKtp.trim() || `ktp-agent-${Date.now()}-${Math.floor(Math.random() * 1000)}`,
        email: p.email.trim() || undefined,
        gender: p.gender || undefined,
        dateOfBirth: p.dateOfBirth || undefined,
      }));
      const additionalPayload = selectedAdditionals
        .filter((a) => a.qty > 0)
        .map((a) => ({ additionalId: a.additionalId, quantity: a.qty }));

      const json = await addParticipants(data.id, participantPayload, selectedPaymentMethod, additionalPayload);

      toast.success("Berhasil menambahkan peserta");
      setIsAddParticipantModalOpen(false);

      // Redirect to invoice if exists
      if (json.invoiceUrl) {
        if (paymentWindow) {
          paymentWindow.location.href = json.invoiceUrl;
        } else {
          window.open(json.invoiceUrl, "_blank");
        }
      } else {
        if (paymentWindow) paymentWindow.close();
        fetchBookingData();
      }
    } catch (err: any) {
      if (paymentWindow) paymentWindow.close();
      toast.error(err.message);
    } finally {
      setIsSubmitting(false);
    }
  };

  const updateNewParticipantCount = (count: number) => {
    setNewParticipantsCount(count);
    setNewParticipants((prev) => {
      const next = [...prev];
      if (count > next.length) {
        for (let i = next.length; i < count; i++) {
          next.push({ name: "", email: "", noKtp: "", phone: "", gender: "", dateOfBirth: "", meetingPointId: "" });
        }
      } else {
        return next.slice(0, count);
      }
      return next;
    });
  };

  const handleOpenEditModal = () => {
    const paidParticipants = participants.filter((p: any) => {
      const pStatus = p.paymentStatus?.toUpperCase() || data.status?.toUpperCase() || "PENDING";
      return ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(pStatus);
    });

    const initialFormData = paidParticipants.map((p: any) => ({
      id: p.id || 0,
      name: p.name || "",
      phone: p.phone || "",
      email: p.email || "",
      noKtp: p.noKtp && !p.noKtp.startsWith("ktp-agent-") && !p.noKtp.startsWith("EMPTY-") ? p.noKtp : "",
      gender: p.gender || "",
      dateOfBirth: p.dateOfBirth ? dayjs(p.dateOfBirth).format("YYYY-MM-DD") : "",
      meetingPointId: p.meetingPoint ? String(p.meetingPoint) : "",
      original: p,
    }));

    setEditParticipants(initialFormData);
    setEditErrors(paidParticipants.map(() => ({})));
    setIsEditModalOpen(true);
  };

  const handleEditParticipantSubmit = async () => {
    const newErrors = editParticipants.map((p) => {
      const errors: any = {};
      if (!p.name.trim()) {
        errors.name = "Nama wajib diisi";
      }

      const isPic = p.original?.isPic || p.original?.label === "pic" || p.original?.label?.startsWith("pic");
      const phoneTrim = p.phone.trim();
      if (isPic && !phoneTrim) {
        errors.phone = "Nomor HP wajib diisi";
      } else if (phoneTrim) {
        if (phoneTrim.startsWith("0")) {
          if (!phoneTrim.startsWith("08")) {
            errors.phone = "No HP lokal harus diawali 08";
          } else if (phoneTrim.length < 9 || phoneTrim.length > 13) {
            errors.phone = "No HP lokal harus antara 9-13 digit";
          }
        } else {
          const digitsOnly = phoneTrim.replace(/\+/g, "");
          if (!/^\+?[0-9]+$/.test(phoneTrim)) {
            errors.phone = "No HP hanya boleh berisi angka dan diawali '+'";
          } else if (digitsOnly.length < 9 || digitsOnly.length > 15) {
            errors.phone = "No HP internasional/kode negara harus antara 9-15 digit";
          }
        }
      }

      if (p.email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(p.email.trim())) {
        errors.email = "Format email tidak valid";
      }

      if (p.noKtp.trim() && p.noKtp.length !== 16) {
        errors.noKtp = "No KTP harus 16 digit";
      }

      return errors;
    });

    setEditErrors(newErrors);

    const hasErrors = newErrors.some((errors) => Object.keys(errors).length > 0);
    if (hasErrors) {
      toast.error("Mohon periksa kembali data peserta");
      return;
    }

    setIsEditing(true);
    try {
      const payloadParticipants = editParticipants.map((p) => ({
        participantId: p.id,
        name: p.name,
        phone: p.phone,
        email: p.email.trim() || undefined,
        noKtp: p.noKtp.trim() || undefined,
        gender: p.gender || undefined,
        dateOfBirth: p.dateOfBirth || undefined,
        meetingPointId: p.meetingPointId,
        oldNoKtp: p.original.noKtp,
        oldName: p.original.name,
        oldEmail: p.original.email,
      }));

      await updateParticipants(data.id, payloadParticipants);

      toast.success("Berhasil mengupdate data peserta");
      setIsEditModalOpen(false);
      fetchBookingData();
    } catch (err: any) {
      toast.error(err.message || "Gagal mengupdate data peserta");
    } finally {
      setIsEditing(false);
    }
  };

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-0">
      {/* ── Header ── */}
      <div className="flex items-start gap-3 mb-8">
        <Link to="/booking" className="mt-1 p-1 text-gray-400 hover:text-gray-600 transition-colors">
          <ArrowLeft size={20} />
        </Link>
        <div>
          <div className="flex items-center gap-3">
            <h1 className="text-xl font-bold text-gray-900">{bookingCode}</h1>
            {data.tripDate?.isGuarantee || payload?.tripType === "private" ? (
              <span className="inline-flex items-center px-2 py-0.5 rounded text-[10px] font-bold bg-purple-100 text-purple-800 uppercase shadow-sm">
                Private Trip
              </span>
            ) : (
              <span className="inline-flex items-center px-2 py-0.5 rounded text-[10px] font-bold bg-blue-100 text-blue-800 uppercase shadow-sm">
                Open Trip
              </span>
            )}
            {payload?.payments && payload.payments.length > 0 ? (
              <div className="flex items-center gap-1.5">
                {payload.payments.map((p: any, idx: number) => {
                  let colorClass = "bg-gray-400";
                  const s = p.status.toUpperCase();
                  if (["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(s)) colorClass = "bg-green-500";
                  else if (["PENDING"].includes(s)) colorClass = "bg-yellow-500";
                  else if (["EXPIRED", "FAILED"].includes(s)) colorClass = "bg-red-500";

                  return (
                    <div key={idx} className={`w-2.5 h-2.5 rounded-full ${colorClass} shadow-sm`} title={p.status} />
                  );
                })}
              </div>
            ) : (
              <span
                className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold ${statusBadge.bg} ${statusBadge.text}`}
              >
                {statusBadge.label}
              </span>
            )}
          </div>
          <p className="text-sm text-gray-500 mt-0.5">Dibuat: {dayjs(data.createdAt).format("DD/M/YYYY, HH:mm:ss")}</p>
        </div>
        {(() => {
          const pendingPayment = payload?.payments?.find(
            (p: any) => p.status.toUpperCase() === "PENDING" && p.xenditInvoiceUrl
          ) || (data.status === "pending" ? payload?.payments?.find((p: any) => p.status.toUpperCase() === "PENDING") : null);

          if (!pendingPayment) return null;
          const timerStart = pendingPayment.createdAt || data.createdAt;
          return (
            <div className="ml-auto">
              <CountdownTimer createdAt={timerStart} />
            </div>
          );
        })()}
      </div>

      {data.dpForfeited && (
        <div className="bg-red-50 border border-red-100 rounded-2xl p-6 flex items-start gap-4 shadow-sm mb-6">
          <div className="p-3 bg-red-600 rounded-full text-white shrink-0">
            <AlertTriangle size={24} />
          </div>
          <div className="space-y-1.5 text-left">
            <h4 className="text-red-950 font-bold text-base">Booking Gugur (Batas Pelunasan Terlewati)</h4>
            <p className="text-red-800 text-sm leading-relaxed">
              Booking ini telah dibatalkan karena tidak menyelesaikan pelunasan pembayaran hingga batas waktu jatuh tempo (H-{data.trip?.dpRepaymentDaysBefore ?? 7} keberangkatan). 
              Sesuai kebijakan, <strong>Down Payment (DP) yang telah dibayar dinyatakan hangus</strong> dan peserta booking ini telah <strong>dikeluarkan dari kuota (slots) keberangkatan</strong>.
            </p>
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
        {/* Left Column: Booking Info & Participants */}
        <div className="lg:col-span-7 space-y-6">
          {data.status === "pending" && payload.invoice_url && (
            <div className="bg-blue-50 border border-blue-100 rounded-xl p-6 flex flex-col sm:flex-row items-center justify-between gap-4 shadow-sm">
              <div className="flex items-center gap-4 text-center sm:text-left">
                <div className="p-3 bg-blue-600 rounded-full text-white">
                  <CreditCard size={24} />
                </div>
                <div>
                  <h4 className="text-blue-900 font-bold">Menunggu Pembayaran</h4>
                  <p className="text-blue-700 text-sm">Segera selesaikan pembayaran sebelum waktu habis.</p>
                </div>
              </div>
              <a
                href={payload.invoice_url}
                target="_blank"
                rel="noopener noreferrer"
                className="w-full sm:w-auto px-6 py-3 bg-blue-600 text-white font-bold rounded-xl hover:bg-blue-700 transition-all text-center shadow-md shadow-blue-200 active:scale-95"
              >
                Bayar Sekarang
              </a>
            </div>
          )}

          {/* ── Informasi Trip ── */}
          <div className="bg-white rounded-xl border border-gray-200 p-6">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-base font-bold text-gray-900">Informasi Trip</h3>
              {isFirstPaymentPaid && !hasBlockingPendingPayment && data.tripDate?.status?.toLowerCase() === "pending" && (
                <button
                  disabled={remainingSlots <= 0}
                  onClick={() => setIsAddParticipantModalOpen(true)}
                  className={`px-4 py-2 rounded-lg text-sm font-bold transition-all ${
                    remainingSlots <= 0
                      ? "bg-gray-100 text-gray-400 cursor-not-allowed"
                      : "bg-blue-600 text-white hover:bg-blue-700 active:scale-95"
                  }`}
                >
                  {remainingSlots <= 0 ? "Slots Penuh" : "Tambah Peserta"}
                </button>
              )}
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="flex items-center gap-2.5 text-sm">
                <MapPin className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-800">
                  {tripTitle}
                  {tripDestination ? ` — ${tripDestination}` : ""}
                </span>
              </div>
              <div className="flex items-center gap-2.5 text-sm">
                <Clock className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-800">{tripDays ? `${tripDays}D${tripDays - 1}N` : "-"}</span>
              </div>
              <div className="flex items-center gap-2.5 text-sm">
                <Calendar className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-800">{tripDate ? dayjs(tripDate).format("DD MMM YYYY") : "-"}</span>
              </div>
              <div className="flex items-center gap-2.5 text-sm">
                <Users className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-800">{participantCount} peserta</span>
              </div>
              <div className="flex items-center gap-2.5 text-sm">
                <Users className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-800">
                  Kuota Terisi:{" "}
                  {isGuarantee
                    ? `${data.tripDate?.booked ?? 0}/15`
                    : `${data.tripDate?.booked ?? 0}/${data.tripDate?.quota ?? 0}`}
                </span>
              </div>
              <div className="flex items-center gap-2.5 text-sm sm:col-span-2">
                <Flag className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-500 font-medium">Tipe Trip:</span>
                {data.tripDate?.isGuarantee || payload?.tripType === "private" ? (
                  <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-purple-100 text-purple-800">
                    Private Trip
                  </span>
                ) : (
                  <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-blue-100 text-blue-800">
                    Open Trip
                  </span>
                )}
              </div>
              <div className="flex items-center gap-2.5 text-sm sm:col-span-2">
                <Flag className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-500 font-medium">Status Trip:</span>
                {getTripStatusBadge(data.tripDate?.status)}
              </div>
            </div>
          </div>

          {/* ── Data Partisipan ── */}
          <div className="bg-white rounded-xl border border-gray-200 p-6">
            <div className="flex items-center justify-between mb-4 gap-4 flex-wrap">
              <div className="flex items-center gap-3">
                <h3 className="text-base font-bold text-gray-900">Data Partisipan</h3>
                <button
                  type="button"
                  onClick={() => setIsLogModalOpen(true)}
                  className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold border border-gray-200 text-gray-600 hover:bg-gray-50 hover:text-gray-900 transition-all active:scale-95 shadow-sm bg-white cursor-pointer"
                >
                  <Clock size={12} className="text-blue-600" />
                  Log Perubahan
                </button>
              </div>
              {(() => {
                const isShow =
                  data.tripDate?.status?.toLowerCase() === "pending" || data.tripDate?.status?.toLowerCase() === "full";
                if (!isShow) return null;

                const paidParticipants = participants.filter((p: any) => {
                  const pStatus = p.paymentStatus?.toUpperCase() || data.status?.toUpperCase() || "PENDING";
                  return ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(pStatus);
                });
                if (paidParticipants.length > 0) {
                  return (
                    <button
                      type="button"
                      onClick={handleOpenEditModal}
                      className="px-4 py-2 rounded-xl text-sm font-bold bg-blue-600 text-white hover:bg-blue-700 transition-all active:scale-95 flex items-center gap-1.5 shadow-sm shadow-blue-100"
                    >
                      Edit Data Peserta
                    </button>
                  );
                }
                return null;
              })()}
            </div>
            {participants.length === 0 ? (
              <p className="text-sm text-gray-400 italic">Tidak ada data peserta</p>
            ) : (
              <div className="grid grid-cols-1 gap-4">
                {participants.map((p: any, idx: number) => {
                  const pStatus = p.paymentStatus?.toUpperCase() || data.status?.toUpperCase() || "PENDING";
                  const isPaid = ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(pStatus);
                  const isExpired = ["EXPIRED", "FAILED"].includes(pStatus);
                  const isPending = pStatus === "PENDING";

                  return (
                    <div
                      key={idx}
                      className={`bg-gray-50 border border-gray-200 rounded-xl p-5 shadow-sm transition-all ${
                        isExpired ? "opacity-60 grayscale-[0.5]" : ""
                      }`}
                    >
                      <div className="flex items-center justify-between mb-4 pb-3 border-b border-gray-200">
                        <div className="flex items-center gap-3">
                          <div className="flex h-10 w-10 items-center justify-center rounded-full bg-blue-100 text-blue-600 font-bold shrink-0">
                            {idx + 1}
                          </div>
                          <div>
                            <h4 className="flex flex-wrap items-center gap-2 text-base font-bold text-gray-900">
                              {p.name || "-"}
                              {(p.isPic || p.label === "pic" || p.label?.startsWith("pic")) && (
                                <span className="text-[10px] bg-blue-100 text-blue-700 px-2 py-0.5 rounded-full font-semibold uppercase tracking-wide">
                                  PIC
                                </span>
                              )}
                              {!(p.isPic || p.label === "pic" || p.label?.startsWith("pic")) && (
                                <span className="text-[10px] bg-gray-100 text-gray-700 px-2 py-0.5 rounded-full font-semibold uppercase tracking-wide">
                                  Peserta
                                </span>
                              )}
                            </h4>
                            <div className="flex items-center gap-1.5 mt-0.5 text-xs text-gray-500">
                              <User size={14} className="text-gray-400" />
                              <span>{p.gender ? (p.gender === "Male" ? "Laki-Laki" : "Perempuan") : "-"}</span>
                            </div>
                          </div>
                        </div>

                        {/* Status Badge */}
                        <div className="flex flex-col items-end gap-2">
                          <span
                            className={`text-[10px] px-2 py-1 rounded-lg font-bold uppercase tracking-wider ${
                              isPaid
                                ? "bg-green-100 text-green-700"
                                : isExpired
                                  ? "bg-red-100 text-red-700"
                                  : "bg-yellow-100 text-yellow-700"
                            }`}
                          >
                            {isPaid ? "Terbayar" : isExpired ? "Tidak Terbayar" : "Pending"}
                          </span>
                          {/* Per-participant edit removed in favor of bulk edit */}
                        </div>
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-y-3 gap-x-6">
                        <div className="flex items-start gap-2.5">
                          <Cake className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">Tanggal Lahir</p>
                            <p className="text-sm font-medium text-gray-800">
                              {p.dateOfBirth ? dayjs(p.dateOfBirth).format("DD MMM YYYY") : "-"}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-start gap-2.5">
                          <Phone className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">No. Telepon</p>
                            <p className="text-sm font-medium text-gray-800">{p.phone || "-"}</p>
                          </div>
                        </div>
                        <div className="flex items-start gap-2.5">
                          <Mail className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">Email</p>
                            <p className="text-sm font-medium text-gray-800 break-all">{p.email || "-"}</p>
                          </div>
                        </div>
                        <div className="flex items-start gap-2.5">
                          <CreditCard className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">No. Identitas (KTP)</p>
                            <p className="text-sm font-medium text-gray-800">
                              {!p.noKtp || p.noKtp.startsWith("ktp-agent-") || p.noKtp.startsWith("EMPTY-")
                                ? "-"
                                : p.noKtp}
                            </p>
                          </div>
                        </div>

                        <div className="flex items-start gap-2.5">
                          <MapPin className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">Meeting Point</p>
                            <p className="text-sm font-medium text-gray-800">
                              {p.meetingPoints ? `${p.meetingPoints.time} — ${p.meetingPoints.location}` : "-"}
                            </p>
                          </div>
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}

            {/* ── Layanan Tambahan (Additionals) ── */}
            {paidAdditionalOrders.length > 0 && (
              <div className="mt-6 pt-6 border-t border-gray-100 animate-in fade-in slide-in-from-bottom-3 duration-300">
                <h4 className="flex items-center gap-2 text-sm font-bold text-gray-900 mb-4">
                  <Package size={16} className="text-blue-600" />
                  Additionals
                </h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4">
                  {paidAdditionalOrders.map((item: any, idx: number) => {
                    const label = item.name || item.label || `Additional #${item.additionalId}`;
                    const qty = item.quantity ?? item.qty ?? 0;
                    return (
                      <div
                        key={idx}
                        className="flex items-center justify-between p-3.5 bg-gray-50 border border-gray-200 rounded-xl hover:border-blue-200 hover:bg-blue-50/10 transition-all duration-200"
                      >
                        <span className="text-xs font-semibold text-gray-700">{label}</span>
                        <span className="text-xs font-bold bg-blue-50 text-blue-700 px-2.5 py-1 rounded-lg">{qty}</span>
                      </div>
                    );
                  })}
                </div>
              </div>
            )}

            {/* ── Layanan Tambahan: Order Additional Section ── */}
            {canOrderAdditional && (
              <div className="mt-6 pt-6 border-t border-gray-100 animate-in fade-in slide-in-from-bottom-3 duration-300">
                <div className="flex items-center gap-2 mb-4">
                  <div className="bg-blue-600 text-white rounded-full w-5 h-5 flex items-center justify-center">
                    <Plus className="w-3.5 h-3.5" strokeWidth={3} />
                  </div>
                  <h4 className="text-sm font-bold text-gray-900">Layanan Tambahan (Opsional)</h4>
                </div>

                <div className="space-y-2.5">
                  {availableAdditionals.map((item: any) => {
                    const quantity =
                      additionalQuantities.find((q) => q.additionalId === item.additionalId)
                        ?.quantity ?? 0;
                    const isDisabledDecrease = quantity <= 0;
                    const isDisabledIncrease = quantity >= maxQuantity;

                    return (
                      <div
                        key={item.additionalId}
                        className={`flex items-center justify-between gap-4 rounded-xl px-4 py-3.5 border transition-all duration-150 ${
                          quantity > 0
                            ? "border-blue-300 bg-blue-50/30 shadow-sm"
                            : "border-gray-100 bg-gray-50/50 hover:border-gray-200"
                        }`}
                      >
                        <div className="flex items-center gap-3 min-w-0">
                          <div className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 transition-colors ${quantity > 0 ? "bg-blue-600" : "bg-gray-100"}`}>
                            <Package className={`w-5 h-5 ${quantity > 0 ? "text-white" : "text-gray-400"}`} />
                          </div>
                          <div className="flex-1 min-w-0 text-left">
                            <p className="text-sm font-semibold text-gray-800 truncate">
                              {item.name}
                            </p>
                            <p className="text-xs font-bold text-blue-600 mt-0.5">
                              {formatRupiah(item.promoPrice ?? item.price)}
                              <span className="text-gray-400 font-normal">
                                {" "}
                                / {(item.unit || "-").toLowerCase()}
                              </span>
                            </p>
                          </div>
                        </div>

                        <div className="flex items-center gap-3 shrink-0 border border-gray-200 rounded-xl px-2 py-1.5 bg-white">
                          <button
                            type="button"
                            onClick={() => handleDecreaseAdditional(item.additionalId)}
                            disabled={isDisabledDecrease}
                            className={`
                              size-7 rounded-lg flex items-center justify-center
                              transition-all duration-150 active:scale-95
                              ${isDisabledDecrease
                                ? "text-gray-300 cursor-not-allowed"
                                : "text-gray-700 hover:bg-gray-100 cursor-pointer"
                              }
                            `}
                          >
                            <Minus className="size-3.5" strokeWidth={2.5} />
                          </button>

                          <span
                            className={`w-4 text-center text-sm font-bold tabular-nums ${
                              quantity > 0 ? "text-blue-700" : "text-gray-400"
                            }`}
                          >
                            {quantity}
                          </span>

                          <button
                            type="button"
                            onClick={() => handleIncreaseAdditional(item.additionalId)}
                            disabled={isDisabledIncrease}
                            className={`
                              size-7 rounded-lg flex items-center justify-center
                              transition-all duration-150 active:scale-95
                              ${isDisabledIncrease
                                ? "text-gray-300 cursor-not-allowed"
                                : "text-gray-700 hover:bg-gray-100 cursor-pointer"
                              }
                            `}
                          >
                            <Plus className="size-3.5" strokeWidth={2.5} />
                          </button>
                        </div>
                      </div>
                    );
                  })}
                </div>

                {hasSelectedAdditionalItems && (
                  <div className="mt-4 p-4 bg-blue-50 rounded-xl flex flex-col sm:flex-row justify-between sm:items-center gap-4 border border-blue-100">
                    <div>
                      <p className="text-xs text-blue-500 font-bold mb-1">
                        Total Layanan Tambahan
                      </p>
                      <p className="text-lg sm:text-xl font-black text-gray-900">
                        {formatRupiah(additionalTotalPrice)}
                      </p>
                    </div>
                    <button
                      onClick={() => setIsOrderAdditionalModalOpen(true)}
                      className="bg-blue-600 hover:bg-blue-700 text-white font-bold py-2.5 px-6 rounded-xl transition-all flex items-center justify-center gap-2 text-sm cursor-pointer border-0 w-full sm:w-auto shadow-md shadow-blue-100 active:scale-95"
                    >
                      Pilih Pembayaran <ChevronRight className="w-4 h-4" />
                    </button>
                  </div>
                )}
              </div>
            )}

            {/* ── Pending Additional Payment Banner ── */}
            {pendingAdditionalPayment && (
              <div className="mt-4 p-4 bg-amber-50 border border-amber-100 rounded-xl flex flex-col sm:flex-row justify-between sm:items-center gap-3">
                <div>
                  <p className="text-xs font-bold text-amber-800">Menunggu Pembayaran Layanan Tambahan</p>
                  <p className="text-[10px] text-amber-600 mt-0.5">Selesaikan pembayaran untuk layanan tambahan Anda.</p>
                </div>
                <a
                  href={pendingAdditionalPayment.invoiceUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="bg-amber-500 hover:bg-amber-600 text-white font-bold py-2 px-4 rounded-xl transition-all text-xs cursor-pointer text-center shadow-sm"
                >
                  Bayar Sekarang
                </a>
              </div>
            )}
          </div>
        </div>

        {/* Right Column: Payment Details */}
        <div className="lg:col-span-5 space-y-6">
          {/* ── Detail Pembayaran ── */}
          <div className="bg-white rounded-xl border border-gray-200 p-6">
            <h3 className="text-base font-bold text-gray-900 mb-6 pb-4 border-b border-gray-100">Detail Pembayaran</h3>

            <div className="space-y-8">
              {/* List all payments */}
              {(() => {
                const dpPayment = payload?.payments?.find((p: any) => p.orderId?.endsWith("-DP"));
                const isDpPaid = dpPayment ? (dpPayment.status === "PAID" || dpPayment.status === "paid" || dpPayment.status === "SETTLED") : true;

                return payload?.payments?.map((pmt: any, pIdx: number) => {
                const isAddition = pmt.orderId?.startsWith("TB-ADD-");
                const isAdditionalOrder = pmt.orderId?.startsWith("TB-ADDL-");
                let label = "Pembayaran Awal";
                if (isAdditionalOrder) {
                  label = "Pembayaran Layanan Tambahan";
                } else if (isAddition) {
                  label = `Penambahan Peserta #${pIdx}`;
                } else if (pmt.orderId?.endsWith("-DP")) {
                  label = "Pembayaran DP";
                } else if (pmt.orderId?.endsWith("-FINAL")) {
                  label = "Pelunasan";
                } else if (data?.paymentScheme === "DP") {
                  label = pIdx === 0 ? "Pembayaran DP" : "Pelunasan";
                } else {
                  label = "Pembayaran Penuh (Lunas)";
                }
                const isPaid = pmt.status === "PAID" || pmt.status === "paid" || pmt.status === "SETTLED";
                const pmtStatus = pmt.status?.toUpperCase();
                const isExpired = pmtStatus === "EXPIRED" || pmtStatus === "FAILED";

                return (
                  <div key={pmt.id || pIdx} className="bg-gray-50/50 rounded-2xl p-5 border border-gray-100">
                    <div className="flex items-center justify-between mb-4">
                      <div className="flex items-center gap-2">
                        <div
                          className={`w-2 h-2 rounded-full ${isPaid ? "bg-green-500" : isExpired ? "bg-red-500" : "bg-yellow-500"}`}
                        />
                        <h4 className="text-sm font-bold text-gray-900">{label}</h4>
                      </div>
                      <div className="flex items-center gap-2">
                        {!isPaid && !isExpired && pmt.invoiceUrl && (
                          <CountdownTimerInline createdAt={pmt.createdAt} />
                        )}
                        <span
                          className={`text-[10px] font-bold px-2 py-0.5 rounded-full uppercase tracking-wide ${
                            isPaid
                              ? "bg-green-100 text-green-700"
                              : isExpired
                                ? "bg-red-100 text-red-700"
                                : "bg-yellow-100 text-yellow-700"
                          }`}
                        >
                          {pmt.status}
                        </span>
                      </div>
                    </div>

                    <div className="space-y-2 text-sm text-gray-600">
                      <div className="flex justify-between">
                        <span>Order ID</span>
                        <span className="font-mono text-xs">{pmt.orderId}</span>
                      </div>
                      {(() => {
                        const isPelunasanCard = pmt.orderId?.endsWith("-FINAL") || label === "Pelunasan";
                        const dpDeadlineDate = payload?.dpDeadline ?? (data.tripDate?.date
                          ? dayjs(data.tripDate.date).subtract(data.trip?.dpRepaymentDaysBefore ?? 14, "day").format("YYYY-MM-DD")
                          : null);

                        return (
                          <div className="flex justify-between">
                            <span className={`${isPelunasanCard ? "text-red-500" : "text-black"}`}>{isPelunasanCard ? "Jatuh Tempo" : "Tanggal"}</span>
                            <span className={`${isPelunasanCard ? "text-red-500" : "text-black"}`}>
                              {isPelunasanCard
                                ? (dpDeadlineDate ? dayjs(dpDeadlineDate).format("DD MMM YYYY") : dayjs(pmt.createdAt).format("DD MMM YYYY"))
                                : dayjs(pmt.createdAt).format("DD MMM YYYY, HH:mm")}
                            </span>
                          </div>
                        );
                      })()}
                      <div className="flex justify-between">
                        <span>Metode Pembayaran</span>
                        <span className="font-medium text-gray-800">
                          {pmt.orderId?.endsWith("-FINAL") && (!pmt.invoiceUrl || pmtStatus === "EXPIRED" || pmtStatus === "FAILED")
                            ? "Belum Dipilih"
                            : (pmt.method ? (PAYMENT_METHOD_LABELS[pmt.method] ?? pmt.method) : "Belum Dipilih")}
                        </span>
                      </div>

                      {/* Product Info (Only render on DP / non-Pelunasan payment cards) */}
                      {(() => {
                        const isPelunasanCard = pmt.orderId?.endsWith("-FINAL") || label === "Pelunasan";
                        if (isPelunasanCard) return null;

                        const rawItems = pmt.items || pmt.rawResponse?.items || [];
                        const itemsList = [...rawItems];

                        // Ensure initial additional_order items from booking payload are included for main booking payments
                        const isMainBookingPayment = !pmt.orderId?.startsWith("TB-ADD-") && !pmt.orderId?.startsWith("TB-ADDL-");
                        const initialAdditionalOrders = payload?.additional_order || [];
                        if (isMainBookingPayment && initialAdditionalOrders.length > 0) {
                          initialAdditionalOrders.forEach((ao: any) => {
                            const aoName = (ao.name || "").trim().toLowerCase();
                            const alreadyIncluded = itemsList.some((item: any) => {
                              const itemLower = (item.name || "").trim().toLowerCase();
                              return item.id === `additional-${ao.additionalId}` || (aoName && itemLower.includes(aoName));
                            });

                            if (!alreadyIncluded && ao.name) {
                              itemsList.push({
                                id: `additional-${ao.additionalId || ao.id}`,
                                name: ao.name,
                                price: Number(ao.price || 0),
                                quantity: Number(ao.quantity || 1),
                                isBookingAdditional: true,
                              });
                            }
                          });
                        }

                        if (itemsList.length === 0) return null;

                        return (
                          <div className="mt-3 pt-3 border-t border-gray-100 space-y-1.5">
                            {itemsList.map((item: any, iIdx: number) => {
                              const isUnique = item.id === "unique-number" || item.name?.toLowerCase()?.includes("unique");
                              const isServiceFee = item.id?.startsWith("admin-fee") || item.name?.toLowerCase()?.includes("layanan");

                              const displayQty = (() => {
                                if (isUnique || isServiceFee) return item.quantity ?? 1;

                                const itemNameLower = (item.name || "").toLowerCase();
                                const tripTitleLower = (data.trip?.title || "").toLowerCase();
                                const isTripPackage =
                                  itemNameLower.includes("down payment") ||
                                  itemNameLower.includes("pelunasan") ||
                                  (tripTitleLower && itemNameLower === tripTitleLower);

                                if (isTripPackage) {
                                  return participantCount || item.quantity || 1;
                                }

                                return Number(item.quantity ?? 1);
                              })();

                              return (
                                <div key={iIdx} className="flex justify-between items-start text-[11px]">
                                  <div className="flex items-center gap-1.5 max-w-[70%]">
                                    <span className="text-gray-500">
                                      {item.name} x{displayQty}
                                    </span>
                                  </div>
                                  <span className="font-medium text-gray-700">{formatRupiah(item.price)}</span>
                                </div>
                              );
                            })}
                          </div>
                        );
                      })()}

                      <div className="flex justify-between font-bold text-gray-900 pt-2 border-t border-gray-100">
                        <span>Total Tagihan</span>
                        <span className="text-blue-600">{formatRupiah(pmt.amount)}</span>
                      </div>
                    </div>

                    {!isPaid && pmt.orderId?.endsWith("-FINAL") && (!pmt.invoiceUrl || pmtStatus === "EXPIRED" || pmtStatus === "FAILED") ? (
                      <button
                        type="button"
                        disabled={isGeneratingRepayment || !isDpPaid}
                        onClick={() => {
                          setRepaymentPaymentObj(pmt);
                          setIsPaymentMethodModalOpen(true);
                        }}
                        className="mt-4 w-full flex items-center justify-center gap-2 py-2.5 bg-blue-600 hover:bg-blue-700 text-white text-xs font-bold rounded-xl transition-all shadow-md shadow-blue-100 disabled:opacity-50 disabled:cursor-not-allowed"
                      >
                        <ExternalLink size={14} />
                        {isGeneratingRepayment ? "Memproses..." : "Bayar Pelunasan"}
                      </button>
                    ) : (
                      !isPaid && !isExpired && pmt.invoiceUrl && (
                        (() => {
                          const isFinal = pmt.orderId?.endsWith("-FINAL");
                          const isActionAllowed = !isFinal || isDpPaid;

                          return (
                            <button
                              type="button"
                              disabled={!isActionAllowed}
                              onClick={() => {
                                if (!isActionAllowed || !pmt.invoiceUrl) return;
                                const paymentWindow = openPaymentWindowWithLoading("Mengarahkan ke Xendit");
                                if (paymentWindow) {
                                  paymentWindow.location.href = pmt.invoiceUrl;
                                } else {
                                  window.open(pmt.invoiceUrl, "_blank");
                                }
                              }}
                              className={`mt-4 w-full flex items-center justify-center gap-2 py-2.5 text-white text-xs font-bold rounded-xl transition-all ${
                                isActionAllowed
                                  ? "bg-blue-600 hover:bg-blue-700 shadow-md shadow-blue-100 cursor-pointer"
                                  : "bg-gray-400 cursor-not-allowed opacity-50 pointer-events-none"
                              }`}
                            >
                              <ExternalLink size={14} />
                              Bayar Tagihan Ini
                            </button>
                          );
                        })()
                      )
                    )}

                    {!isPaid && pmt.orderId?.endsWith("-FINAL") && !isDpPaid && (
                      <div className="mt-3 p-3.5 bg-amber-50 rounded-xl border border-amber-100 flex gap-2.5">
                        <AlertTriangle size={16} className="text-amber-500 shrink-0 mt-0.5" />
                        <div className="space-y-0.5">
                          <h5 className="text-xs font-bold text-amber-800">Pembayaran Belum Dibuka</h5>
                          <p className="text-[10px] text-amber-700 leading-normal">
                            Silakan bayar dan selesaikan Tagihan DP terlebih dahulu untuk membuka menu pelunasan ini.
                          </p>
                        </div>
                      </div>
                    )}
                  </div>
                );
              });
            })()}

              {!payload?.payments && (
                <div className="space-y-2.5">
                  <div className="flex justify-between text-sm">
                    <span className="text-gray-600">
                      {tripTitle} x{participantCount}
                    </span>
                    <span className="text-gray-800">{formatRupiah(pricePerPax)}</span>
                  </div>
                  {additionalOrders.map((item: any, idx: number) => {
                    const label = item.name || item.label || `Additional #${item.additionalId}`;
                    const qty = item.quantity ?? item.qty ?? 0;
                    const price = item.promoPrice ?? item.price ?? 0;
                    return (
                      <div key={idx} className="flex justify-between text-sm">
                        <span className="text-gray-600">
                          {label} x{qty}
                        </span>
                        <span className="text-gray-800">{price > 0 ? formatRupiah(price) : "-"}</span>
                      </div>
                    );
                  })}
                </div>
              )}
            </div>

            <div className="border-t border-gray-200 mt-6 pt-6">
              <div className="flex justify-between items-center">
                <div>
                  <span className="block text-xs text-gray-500 uppercase font-bold tracking-widest mb-1">
                    Grand Total Keseluruhan
                  </span>
                  <span className="text-xl font-bold text-blue-600">{formatRupiah(totalPrice)}</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* ── Payment Proof Modal ── */}
      {payload?.paymentProofUrl && (
        <Transition appear show={isPaymentProofModalOpen} as={Fragment}>
          <Dialog as="div" className="relative z-99" onClose={() => setIsPaymentProofModalOpen(false)}>
            <Transition.Child
              as={Fragment}
              enter="ease-out duration-300"
              enterFrom="opacity-0"
              enterTo="opacity-100"
              leave="ease-in duration-200"
              leaveFrom="opacity-100"
              leaveTo="opacity-0"
            >
              <div className="fixed inset-0 bg-black/25" />
            </Transition.Child>

            <div className="fixed inset-0 overflow-y-auto">
              <div className="flex min-h-full items-center justify-center p-4 text-center">
                <Transition.Child
                  as={Fragment}
                  enter="ease-out duration-300"
                  enterFrom="opacity-0 scale-95"
                  enterTo="opacity-100 scale-100"
                  leave="ease-in duration-200"
                  leaveFrom="opacity-100 scale-100"
                  leaveTo="opacity-0 scale-95"
                >
                  <Dialog.Panel className="w-full max-w-md transform overflow-hidden rounded-2xl bg-white p-6 text-left align-middle shadow-xl transition-all">
                    <div className="flex justify-between items-center mb-4">
                      <Dialog.Title as="h3" className="text-lg font-medium leading-6 text-gray-900">
                        Bukti Pembayaran
                      </Dialog.Title>
                      <X onClick={() => setIsPaymentProofModalOpen(false)} className="cursor-pointer text-gray-600" />
                    </div>
                    <div className="mt-2 flex justify-center">
                      <img src={payload.paymentProofUrl} className="max-h-[35rem]" alt="Bukti Transaksi" />
                    </div>
                  </Dialog.Panel>
                </Transition.Child>
              </div>
            </div>
          </Dialog>
        </Transition>
      )}

      {/* ── Add Participant Modal ── */}
      <Transition appear show={isAddParticipantModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-50" onClose={() => !isSubmitting && setIsAddParticipantModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black/50 backdrop-blur-sm" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4 text-center">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="w-full max-w-7xl transform overflow-hidden rounded-3xl bg-white p-8 text-left align-middle shadow-2xl transition-all flex flex-col max-h-[90vh]">
                  <div className="flex justify-between items-center mb-6 shrink-0">
                    <div>
                      <Dialog.Title as="h3" className="text-xl font-bold text-gray-900">
                        Tambah Peserta Baru
                      </Dialog.Title>
                    </div>
                    <button
                      onClick={() => setIsAddParticipantModalOpen(false)}
                      className="p-2 hover:bg-gray-100 rounded-full transition-colors text-gray-400"
                    >
                      <X size={20} />
                    </button>
                  </div>

                  {/* Side-by-side grid layout */}
                  <div className="flex-1 min-h-0 grid grid-cols-1 md:grid-cols-12 gap-8 overflow-hidden">
                    {/* Left Column: Input Forms, Additionals & Payment Methods (Scrollable) */}
                    <div className="md:col-span-6 flex flex-col min-h-0 overflow-y-auto pr-2 custom-scrollbar space-y-6 pb-4">
                      {/* Counter */}
                      <div className="flex items-center justify-between p-4 bg-blue-50 rounded-2xl border border-blue-100">
                        <span className="text-sm font-bold text-blue-900">Jumlah Peserta Tambahan</span>
                        <div className="flex items-center gap-3">
                          <button
                            disabled={newParticipantsCount <= 1}
                            onClick={() => updateNewParticipantCount(Math.max(1, newParticipantsCount - 1))}
                            className="w-10 h-10 rounded-xl border border-blue-200 bg-white flex items-center justify-center text-blue-600 hover:bg-blue-50 transition-colors disabled:cursor-not-allowed disabled:bg-gray-100/50 disabled:opacity-50"
                          >
                            -
                          </button>
                          <span className="text-lg font-bold text-blue-900 w-6 text-center">
                            {newParticipantsCount}
                          </span>
                          <button
                            disabled={remainingSlots === newParticipantsCount}
                            onClick={() =>
                              updateNewParticipantCount(Math.min(remainingSlots, newParticipantsCount + 1))
                            }
                            className="w-10 h-10 rounded-xl border border-blue-200 bg-white flex items-center justify-center text-blue-600 hover:bg-blue-50 transition-colors disabled:cursor-not-allowed disabled:bg-gray-100/50 disabled:opacity-50"
                          >
                            +
                          </button>
                        </div>
                      </div>

                      {newParticipants.map((p, idx) => (
                        <div key={idx} className="p-6 rounded-2xl border border-gray-100 bg-gray-50/50 space-y-4">
                          <h4 className="font-bold text-gray-900">Data Peserta #{idx + 1}</h4>
                          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                            {/* Name */}
                            <div className="space-y-1.5">
                              <label className="text-xs font-bold text-gray-500 ml-1">Nama Lengkap</label>
                              <input
                                type="text"
                                value={p.name}
                                onChange={(e) => {
                                  const next = [...newParticipants];
                                  next[idx].name = e.target.value;
                                  setNewParticipants(next);
                                  if (participantErrors[idx]?.name) {
                                    const errs = [...participantErrors];
                                    errs[idx] = { ...errs[idx], name: undefined };
                                    setParticipantErrors(errs);
                                  }
                                }}
                                placeholder="Sesuai KTP"
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm ${
                                  participantErrors[idx]?.name
                                    ? "border-red-500 focus:ring-red-50"
                                    : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                }`}
                              />
                              {participantErrors[idx]?.name && (
                                <p className="text-[10px] text-red-500 font-bold ml-1">{participantErrors[idx].name}</p>
                              )}
                            </div>
                            {/* Phone */}
                            <div className="space-y-1.5">
                              <label className="text-xs font-bold text-gray-500 ml-1">No. Telepon (WhatsApp)</label>
                              <input
                                type="text"
                                value={p.phone}
                                onChange={(e) => {
                                  const val = e.target.value
                                    .replace(/[^\d+]/g, "")
                                    .replace(/(?!^)\+/g, "")
                                    .slice(0, 16);
                                  const next = [...newParticipants];
                                  next[idx].phone = val;
                                  setNewParticipants(next);
                                  if (participantErrors[idx]?.phone) {
                                    const errs = [...participantErrors];
                                    errs[idx] = { ...errs[idx], phone: undefined };
                                    setParticipantErrors(errs);
                                  }
                                }}
                                placeholder="0812... atau +62812..."
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm ${
                                  participantErrors[idx]?.phone
                                    ? "border-red-500 focus:ring-red-50"
                                    : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                }`}
                              />
                              {participantErrors[idx]?.phone && (
                                <p className="text-[10px] text-red-500 font-bold ml-1">
                                  {participantErrors[idx].phone}
                                </p>
                              )}
                            </div>
                            {/* Email */}
                            <div className="space-y-1.5">
                              <label className="text-xs font-bold text-gray-500 ml-1">Email</label>
                              <input
                                type="email"
                                value={p.email}
                                onChange={(e) => {
                                  const next = [...newParticipants];
                                  next[idx].email = e.target.value;
                                  setNewParticipants(next);
                                  if (participantErrors[idx]?.email) {
                                    const errs = [...participantErrors];
                                    errs[idx] = { ...errs[idx], email: undefined };
                                    setParticipantErrors(errs);
                                  }
                                }}
                                placeholder="email@contoh.com"
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm ${
                                  participantErrors[idx]?.email
                                    ? "border-red-500 focus:ring-red-50"
                                    : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                }`}
                              />
                              {participantErrors[idx]?.email && (
                                <p className="text-[10px] text-red-500 font-bold ml-1">
                                  {participantErrors[idx].email}
                                </p>
                              )}
                            </div>
                            {/* noKtp */}
                            <div className="space-y-1.5">
                              <label className="text-xs font-bold text-gray-500 ml-1">No. KTP</label>
                              <input
                                type="text"
                                maxLength={16}
                                value={p.noKtp}
                                onChange={(e) => {
                                  const val = e.target.value.replace(/\D/g, "");
                                  const next = [...newParticipants];
                                  next[idx].noKtp = val;
                                  setNewParticipants(next);
                                  if (participantErrors[idx]?.noKtp) {
                                    const errs = [...participantErrors];
                                    errs[idx] = { ...errs[idx], noKtp: undefined };
                                    setParticipantErrors(errs);
                                  }
                                }}
                                placeholder="16 digit nomor KTP"
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm ${
                                  participantErrors[idx]?.noKtp
                                    ? "border-red-500 focus:ring-red-50"
                                    : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                }`}
                              />
                              {participantErrors[idx]?.noKtp && (
                                <p className="text-[10px] text-red-500 font-bold ml-1">
                                  {participantErrors[idx].noKtp}
                                </p>
                              )}
                            </div>
                            {/* Gender */}
                            <div className="space-y-1.5">
                              <label className="text-xs font-bold text-gray-500 ml-1">Jenis Kelamin</label>
                              <select
                                value={p.gender}
                                onChange={(e) => {
                                  const next = [...newParticipants];
                                  next[idx].gender = e.target.value;
                                  setNewParticipants(next);
                                  if (participantErrors[idx]?.gender) {
                                    const errs = [...participantErrors];
                                    errs[idx] = { ...errs[idx], gender: undefined };
                                    setParticipantErrors(errs);
                                  }
                                }}
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${
                                  participantErrors[idx]?.gender
                                    ? "border-red-500 focus:ring-red-50"
                                    : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                }`}
                              >
                                <option value="">Pilih Jenis Kelamin</option>
                                <option value="Male">Laki-Laki</option>
                                <option value="Female">Perempuan</option>
                              </select>
                              {participantErrors[idx]?.gender && (
                                <p className="text-[10px] text-red-500 font-bold ml-1">
                                  {participantErrors[idx].gender}
                                </p>
                              )}
                            </div>
                            {/* dateOfBirth */}
                            <div className="space-y-1.5">
                              <label className="text-xs font-bold text-gray-500 ml-1">Tanggal Lahir</label>
                              <Popover>
                                <PopoverTrigger asChild>
                                  <button
                                    type="button"
                                    className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm flex items-center justify-between bg-white ${
                                      participantErrors[idx]?.dateOfBirth
                                        ? "border-red-500 focus:ring-red-50"
                                        : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                    }`}
                                  >
                                    <span className={p.dateOfBirth ? "text-gray-900" : "text-gray-400"}>
                                      {p.dateOfBirth ? dayjs(p.dateOfBirth).format("DD MMMM YYYY") : "Pilih Tanggal"}
                                    </span>
                                    <Calendar size={16} className="text-gray-400" />
                                  </button>
                                </PopoverTrigger>
                                <PopoverContent
                                  className="w-auto p-0 bg-white border border-gray-100 shadow-xl rounded-2xl z-[999]"
                                  align="start"
                                >
                                  <DayPicker
                                    mode="single"
                                    captionLayout="dropdown"
                                    fromYear={1900}
                                    toYear={new Date().getFullYear()}
                                    selected={p.dateOfBirth ? new Date(p.dateOfBirth) : undefined}
                                    onSelect={(date) => {
                                      const next = [...newParticipants];
                                      next[idx].dateOfBirth = date ? dayjs(date).format("YYYY-MM-DD") : "";
                                      setNewParticipants(next);
                                      if (participantErrors[idx]?.dateOfBirth) {
                                        const errs = [...participantErrors];
                                        errs[idx] = { ...errs[idx], dateOfBirth: undefined };
                                        setParticipantErrors(errs);
                                      }
                                    }}
                                  />
                                </PopoverContent>
                              </Popover>
                              {participantErrors[idx]?.dateOfBirth && (
                                <p className="text-[10px] text-red-500 font-bold ml-1">
                                  {participantErrors[idx].dateOfBirth}
                                </p>
                              )}
                            </div>
                            <div className="space-y-1.5 sm:col-span-2">
                              <label className="text-xs font-bold text-gray-500 ml-1">Meeting Point</label>
                              <select
                                value={p.meetingPointId}
                                onChange={(e) => {
                                  const next = [...newParticipants];
                                  next[idx].meetingPointId = e.target.value;
                                  setNewParticipants(next);
                                }}
                                className="w-full px-4 py-3 rounded-xl border border-gray-200 focus:border-blue-500 focus:ring-4 focus:ring-blue-50 transition-all outline-none text-sm bg-white"
                              >
                                <option value="">Pilih Meeting Point</option>
                                {tripData?.destinations?.[0]?.destinationMeetingPoints?.map((mp: any) => (
                                  <option key={mp.id} value={mp.id}>
                                    {mp.time} — {mp.meetingPoint?.location}
                                  </option>
                                ))}
                              </select>
                            </div>
                          </div>
                        </div>
                      ))}

                      {/* Payment Method Selection */}
                      <div className="mt-8 space-y-4">
                        <div className="flex items-center gap-2 border-b border-gray-100 pb-2">
                          <CreditCard size={18} className="text-blue-600" />
                          <h4 className="font-bold text-gray-900 text-sm">Metode Pembayaran</h4>
                        </div>

                        <div className="space-y-3">
                          {paymentMethods.map((method) => {
                            const isSelected = expandedCategory === method.id;
                            const Icon = method.icon;
                            const options = method.banks || method.options;

                            return (
                              <div key={method.id} className="space-y-2">
                                <button
                                  type="button"
                                  disabled={isSubmitting || addSummaryLoading}
                                  onClick={() => {
                                    if (options) {
                                      setExpandedCategory(isSelected ? null : method.id);
                                    } else {
                                      setExpandedCategory(null);
                                      setSelectedPaymentMethod(method.id);
                                    }
                                  }}
                                  className={`cursor-pointer w-full flex items-center justify-between p-3.5 rounded-2xl border transition-all text-left bg-transparent ${
                                    (options && isSelected) || (!options && selectedPaymentMethod === method.id)
                                      ? "border-blue-500 bg-blue-50/20 shadow-sm"
                                      : "border-gray-100 bg-white hover:border-blue-200"
                                  } ${isSubmitting || addSummaryLoading ? "opacity-50 cursor-not-allowed" : ""}`}
                                >
                                  <div className="flex items-center gap-3">
                                    {method.image ? (
                                      <img src={method.image} alt={method.name} className="w-10 h-10 object-contain" />
                                    ) : (
                                      <div
                                        className={`p-2 rounded-xl ${
                                          (options && isSelected) || (!options && selectedPaymentMethod === method.id)
                                            ? "bg-blue-600 text-white"
                                            : "bg-gray-100 text-gray-500"
                                        }`}
                                      >
                                        <Icon className="w-5 h-5" />
                                      </div>
                                    )}
                                    <span className="font-bold text-gray-800 text-sm">{method.name}</span>
                                  </div>
                                  {options ? (
                                    <ChevronRight
                                      className={`w-5 h-5 text-gray-400 transition-transform ${
                                        isSelected ? "rotate-90" : ""
                                      }`}
                                    />
                                  ) : (
                                    selectedPaymentMethod === method.id && (
                                      <div className="w-5 h-5 bg-blue-600 rounded-full flex items-center justify-center shrink-0">
                                        <Check className="w-3.5 h-3.5 text-white" />
                                      </div>
                                    )
                                  )}
                                </button>

                                {options && isSelected && (
                                  <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5 p-3 bg-gray-50 rounded-2xl">
                                    {options.map((option) => (
                                      <button
                                        key={option.id}
                                        type="button"
                                        disabled={isSubmitting || addSummaryLoading}
                                        onClick={() => setSelectedPaymentMethod(option.id)}
                                        className={`cursor-pointer relative flex flex-col items-center gap-2 p-3 rounded-xl border transition-all bg-white ${
                                          selectedPaymentMethod === option.id
                                            ? "border-blue-500 bg-white shadow-sm scale-[1.02]"
                                            : "border-transparent bg-white hover:border-blue-200"
                                        } ${isSubmitting || addSummaryLoading ? "opacity-50 cursor-not-allowed" : ""}`}
                                      >
                                        <img src={option.image} alt={option.name} className="h-6 object-contain" />
                                        <span className="text-[10px] font-bold text-gray-700">{option.name}</span>
                                        {selectedPaymentMethod === option.id && (
                                          <div className="absolute top-1.5 right-1.5">
                                            <div className="w-4 h-4 bg-blue-600 rounded-full flex items-center justify-center">
                                              <Check className="w-2.5 h-2.5 text-white" />
                                            </div>
                                          </div>
                                        )}
                                      </button>
                                    ))}
                                  </div>
                                )}
                              </div>
                            );
                          })}
                        </div>
                      </div>
                    </div>

                    {/* Right Column: Pricing Summary & Actions (Fixed) */}
                    <div className="md:col-span-6 flex flex-col justify-between bg-gray-50 rounded-3xl border border-gray-100 p-6 h-fit space-y-6 shrink-0">
                      <div>
                        <div className="flex items-center gap-2 border-b border-gray-200 pb-3 mb-4">
                          <CreditCard size={18} className="text-blue-600" />
                          <h4 className="font-bold text-gray-900 text-sm">Rincian Harga</h4>
                        </div>

                        <div className="space-y-3">
                          {addSummaryLoading ? (
                            <div className="space-y-2 animate-pulse">
                              <div className="flex justify-between">
                                <div className="h-3.5 bg-gray-200 rounded w-2/3"></div>
                                <div className="h-3.5 bg-gray-200 rounded w-1/4"></div>
                              </div>
                              <div className="flex justify-between">
                                <div className="h-3.5 bg-gray-200 rounded w-1/2"></div>
                                <div className="h-3.5 bg-gray-200 rounded w-1/4"></div>
                              </div>
                            </div>
                          ) : addSummaryData?.item_details ? (
                            <>
                              {addSummaryData.item_details.map((item: any, idx: number) => {
                                const isUnique = item.id === "unique-number";
                                const isMandatory =
                                  !isUnique &&
                                  selectedAdditionals.some((a) => {
                                    const nameLower = item.name.toLowerCase();
                                    const labelLower = a.label.toLowerCase();
                                    return nameLower.includes(labelLower) || labelLower.includes(nameLower);
                                  });
                                return (
                                  <div key={`${item.id}-${idx}`} className="flex justify-between items-center text-sm">
                                    <span
                                      className={`flex items-center gap-1.5 ${isUnique ? "text-orange-600 font-medium italic" : "text-gray-600"}`}
                                    >
                                      <span>{item.name}</span>
                                      {isMandatory && (
                                        <span className="px-1.5 py-0.5 bg-orange-100 text-orange-700 text-[8px] font-bold rounded uppercase tracking-wider shrink-0">
                                          Wajib
                                        </span>
                                      )}
                                    </span>
                                    <span
                                      className={
                                        isUnique ? "text-orange-600 font-medium" : "font-semibold text-gray-800"
                                      }
                                    >
                                      {isUnique ? "+" : ""}
                                      {formatRupiah(item.price * (item.quantity ?? 1))}
                                    </span>
                                  </div>
                                );
                              })}

                              {/* Price info detail */}
                              {addSummaryData.newBasePrice > 0 && (
                                <div className="text-xs text-gray-400 pt-1">
                                  Harga per pax: {formatRupiah(addSummaryData.newBasePrice)} ×{" "}
                                  {addSummaryData.addedSlots} pax
                                </div>
                              )}
                            </>
                          ) : (
                            <>
                              {/* Fallback: local calculation if backend summary is unavailable */}
                              {selectedAdditionals
                                .filter((a: any) => a.qty > 0)
                                .map((item: any, idx: number) => (
                                  <div key={idx} className="flex justify-between items-center text-sm text-gray-600">
                                    <span className="flex items-center gap-1.5">
                                      <span>
                                        {item.label} (x{item.qty})
                                      </span>
                                      {item.isRequired && (
                                        <span className="px-1.5 py-0.5 bg-orange-100 text-orange-700 text-[8px] font-bold rounded uppercase tracking-wider shrink-0">
                                          Wajib
                                        </span>
                                      )}
                                    </span>
                                    <span className="font-semibold text-gray-800">
                                      {formatRupiah(item.price * item.qty)}
                                    </span>
                                  </div>
                                ))}
                            </>
                          )}
                        </div>
                      </div>

                      <div className="border-t border-gray-200 pt-4 space-y-4">
                        <div className="flex justify-between items-center font-bold text-gray-900">
                          <span className="text-sm">Total Pembayaran</span>
                          {addSummaryLoading ? (
                            <div className="h-7 bg-gray-200 rounded w-28 animate-pulse" />
                          ) : (
                            <span className="text-xl text-blue-600">
                              {formatRupiah(
                                addSummaryData?.totalDiffAmount ??
                                  latestPricePerPax * newParticipantsCount +
                                    selectedAdditionals.reduce(
                                      (sum: number, item: any) => sum + item.price * item.qty,
                                      0,
                                    ),
                              )}
                            </span>
                          )}
                        </div>

                        {/* Action Buttons */}
                        <div className="flex gap-3">
                          <button
                            type="button"
                            disabled={isSubmitting}
                            className="flex-1 px-4 py-3.5 rounded-2xl border border-gray-200 text-gray-600 text-sm font-bold hover:bg-gray-100 transition-all disabled:opacity-50"
                            onClick={() => setIsAddParticipantModalOpen(false)}
                          >
                            Batal
                          </button>
                          <button
                            type="button"
                            disabled={isSubmitting || !selectedPaymentMethod || addSummaryLoading}
                            className="flex-[2] px-4 py-3.5 rounded-2xl bg-blue-600 text-white text-sm font-bold hover:bg-blue-700 shadow-lg shadow-blue-200 transition-all active:scale-95 disabled:bg-gray-200 disabled:shadow-none flex items-center justify-center gap-2"
                            onClick={handleAddParticipantSubmit}
                          >
                            {isSubmitting ? (
                              <>
                                <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                                Memproses...
                              </>
                            ) : (
                              "Proses & Bayar"
                            )}
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>

      {/* ── Edit Participant Modal ── */}
      <Transition appear show={isEditModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-50" onClose={() => !isEditing && setIsEditModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black/50 backdrop-blur-sm" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4 text-center">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="w-full max-w-2xl transform overflow-hidden rounded-3xl bg-white p-8 text-left align-middle shadow-2xl transition-all">
                  <div className="flex justify-between items-center mb-6">
                    <div>
                      <Dialog.Title as="h3" className="text-xl font-bold text-gray-900">
                        Edit Data Peserta
                      </Dialog.Title>
                    </div>
                    <button
                      onClick={() => setIsEditModalOpen(false)}
                      className="p-2 hover:bg-gray-100 rounded-full transition-colors text-gray-400"
                    >
                      <X size={20} />
                    </button>
                  </div>

                  <div className="space-y-6 max-h-[65vh] overflow-y-auto pr-2 custom-scrollbar">
                    {editParticipants.length === 0 ? (
                      <p className="text-center text-sm text-gray-500 py-4">Tidak ada data peserta yang bisa diedit.</p>
                    ) : (
                      editParticipants.map((form, idx) => {
                        const errors = editErrors[idx] || {};
                        return (
                          <div key={idx} className="p-6 rounded-2xl border border-gray-100 bg-gray-50/50 space-y-4">
                            <h4 className="text-sm font-bold text-gray-800 border-b border-gray-200/60 pb-2 flex items-center justify-between">
                              <span>
                                Peserta #{idx + 1}: {form.original?.name || `Peserta ${idx + 1}`}
                              </span>
                              <span className="text-[10px] bg-green-100 text-green-700 px-2 py-0.5 rounded-full font-bold uppercase">
                                Paid
                              </span>
                            </h4>
                            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                              <div className="space-y-1.5">
                                <label className="text-xs font-bold text-gray-500 ml-1">Nama Lengkap</label>
                                <input
                                  type="text"
                                  value={form.name}
                                  onChange={(e) => {
                                    const updated = [...editParticipants];
                                    updated[idx].name = e.target.value;
                                    setEditParticipants(updated);
                                    if (errors.name) {
                                      const updatedErrors = [...editErrors];
                                      updatedErrors[idx] = { ...updatedErrors[idx], name: undefined };
                                      setEditErrors(updatedErrors);
                                    }
                                  }}
                                  placeholder="Sesuai KTP"
                                  className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${
                                    errors.name
                                      ? "border-red-500 focus:ring-red-50"
                                      : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                  }`}
                                />
                                {errors.name && (
                                  <p className="text-[10px] text-red-500 font-bold ml-1">{errors.name}</p>
                                )}
                              </div>
                              <div className="space-y-1.5">
                                <label className="text-xs font-bold text-gray-500 ml-1">No. KTP</label>
                                <input
                                  type="text"
                                  maxLength={16}
                                  value={form.noKtp}
                                  onChange={(e) => {
                                    const val = e.target.value.replace(/\D/g, "");
                                    const updated = [...editParticipants];
                                    updated[idx].noKtp = val;
                                    setEditParticipants(updated);
                                    if (errors.noKtp) {
                                      const updatedErrors = [...editErrors];
                                      updatedErrors[idx] = { ...updatedErrors[idx], noKtp: undefined };
                                      setEditErrors(updatedErrors);
                                    }
                                  }}
                                  placeholder="16 digit nomor KTP"
                                  className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${
                                    errors.noKtp
                                      ? "border-red-500 focus:ring-red-50"
                                      : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                  }`}
                                />
                                {errors.noKtp && (
                                  <p className="text-[10px] text-red-500 font-bold ml-1">{errors.noKtp}</p>
                                )}
                              </div>
                              <div className="space-y-1.5">
                                <label className="text-xs font-bold text-gray-500 ml-1">Email</label>
                                <input
                                  type="email"
                                  value={form.email}
                                  onChange={(e) => {
                                    const updated = [...editParticipants];
                                    updated[idx].email = e.target.value;
                                    setEditParticipants(updated);
                                    if (errors.email) {
                                      const updatedErrors = [...editErrors];
                                      updatedErrors[idx] = { ...updatedErrors[idx], email: undefined };
                                      setEditErrors(updatedErrors);
                                    }
                                  }}
                                  placeholder="email@contoh.com"
                                  className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${
                                    errors.email
                                      ? "border-red-500 focus:ring-red-50"
                                      : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                  }`}
                                />
                                {errors.email && (
                                  <p className="text-[10px] text-red-500 font-bold ml-1">{errors.email}</p>
                                )}
                              </div>
                              <div className="space-y-1.5">
                                <label className="text-xs font-bold text-gray-500 ml-1">No. Telepon (WhatsApp)</label>
                                <input
                                  type="text"
                                  value={form.phone}
                                  onChange={(e) => {
                                    const val = e.target.value
                                      .replace(/[^\d+]/g, "")
                                      .replace(/(?!^)\+/g, "")
                                      .slice(0, 16);
                                    const updated = [...editParticipants];
                                    updated[idx].phone = val;
                                    setEditParticipants(updated);
                                    if (errors.phone) {
                                      const updatedErrors = [...editErrors];
                                      updatedErrors[idx] = { ...updatedErrors[idx], phone: undefined };
                                      setEditErrors(updatedErrors);
                                    }
                                  }}
                                  placeholder="0812... atau +62812..."
                                  className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${
                                    errors.phone
                                      ? "border-red-500 focus:ring-red-50"
                                      : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                  }`}
                                />
                                {errors.phone && (
                                  <p className="text-[10px] text-red-500 font-bold ml-1">{errors.phone}</p>
                                )}
                              </div>
                              <div className="space-y-1.5">
                                <label className="text-xs font-bold text-gray-500 ml-1">Jenis Kelamin</label>
                                <select
                                  value={form.gender}
                                  onChange={(e) => {
                                    const updated = [...editParticipants];
                                    updated[idx].gender = e.target.value;
                                    setEditParticipants(updated);
                                    if (errors.gender) {
                                      const updatedErrors = [...editErrors];
                                      updatedErrors[idx] = { ...updatedErrors[idx], gender: undefined };
                                      setEditErrors(updatedErrors);
                                    }
                                  }}
                                  className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${
                                    errors.gender
                                      ? "border-red-500 focus:ring-red-50"
                                      : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                  }`}
                                >
                                  <option value="">Pilih Jenis Kelamin</option>
                                  <option value="Male">Laki-Laki</option>
                                  <option value="Female">Perempuan</option>
                                </select>
                                {errors.gender && (
                                  <p className="text-[10px] text-red-500 font-bold ml-1">{errors.gender}</p>
                                )}
                              </div>
                              <div className="space-y-1.5">
                                <label className="text-xs font-bold text-gray-500 ml-1">Tanggal Lahir</label>
                                <Popover>
                                  <PopoverTrigger asChild>
                                    <button
                                      type="button"
                                      className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm flex items-center justify-between bg-white ${
                                        errors.dateOfBirth
                                          ? "border-red-500 focus:ring-red-50"
                                          : "border-gray-200 focus:border-blue-500 focus:ring-blue-50"
                                      }`}
                                    >
                                      <span className={form.dateOfBirth ? "text-gray-900" : "text-gray-400"}>
                                        {form.dateOfBirth
                                          ? dayjs(form.dateOfBirth).format("DD MMMM YYYY")
                                          : "Pilih Tanggal"}
                                      </span>
                                      <Calendar size={16} className="text-gray-400" />
                                    </button>
                                  </PopoverTrigger>
                                  <PopoverContent
                                    className="w-auto p-0 bg-white border border-gray-100 shadow-xl rounded-2xl z-[999]"
                                    align="start"
                                  >
                                    <DayPicker
                                      mode="single"
                                      captionLayout="dropdown"
                                      fromYear={1900}
                                      toYear={new Date().getFullYear()}
                                      selected={form.dateOfBirth ? new Date(form.dateOfBirth) : undefined}
                                      onSelect={(date) => {
                                        const updated = [...editParticipants];
                                        updated[idx].dateOfBirth = date ? dayjs(date).format("YYYY-MM-DD") : "";
                                        setEditParticipants(updated);
                                        if (errors.dateOfBirth) {
                                          const updatedErrors = [...editErrors];
                                          updatedErrors[idx] = { ...updatedErrors[idx], dateOfBirth: undefined };
                                          setEditErrors(updatedErrors);
                                        }
                                      }}
                                    />
                                  </PopoverContent>
                                </Popover>
                                {errors.dateOfBirth && (
                                  <p className="text-[10px] text-red-500 font-bold ml-1">{errors.dateOfBirth}</p>
                                )}
                              </div>
                              <div className="space-y-1.5 sm:col-span-2">
                                <label className="text-xs font-bold text-gray-500 ml-1">Meeting Point</label>
                                <select
                                  value={form.meetingPointId}
                                  onChange={(e) => {
                                    const updated = [...editParticipants];
                                    updated[idx].meetingPointId = e.target.value;
                                    setEditParticipants(updated);
                                  }}
                                  className="w-full px-4 py-3 rounded-xl border border-gray-200 focus:border-blue-500 focus:ring-4 focus:ring-blue-50 transition-all outline-none text-sm bg-white"
                                >
                                  <option value="">Pilih Meeting Point</option>
                                  {tripData?.destinations?.[0]?.destinationMeetingPoints?.map((mp: any) => (
                                    <option key={mp.id} value={mp.id}>
                                      {mp.time} — {mp.meetingPoint?.location}
                                    </option>
                                  ))}
                                </select>
                              </div>
                            </div>
                          </div>
                        );
                      })
                    )}

                    <div className="flex gap-3 pt-8 mt-8 border-t border-gray-100">
                      <button
                        type="button"
                        disabled={isEditing}
                        className="flex-1 px-6 py-4 rounded-2xl border border-gray-200 text-gray-600 font-bold hover:bg-gray-50 transition-all disabled:opacity-50"
                        onClick={() => setIsEditModalOpen(false)}
                      >
                        Batal
                      </button>
                      <button
                        type="button"
                        disabled={isEditing}
                        className="flex-[2] px-6 py-4 rounded-2xl bg-blue-600 text-white font-bold hover:bg-blue-700 shadow-lg shadow-blue-200 transition-all active:scale-95 disabled:bg-gray-200 disabled:shadow-none flex items-center justify-center gap-2"
                        onClick={handleEditParticipantSubmit}
                      >
                        {isEditing ? (
                          <>
                            <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                            Menyimpan...
                          </>
                        ) : (
                          "Simpan Perubahan"
                        )}
                      </button>
                    </div>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>

      {/* ── Participant Audit Logs Modal ── */}
      <Transition appear show={isLogModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-50" onClose={() => setIsLogModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black/50 backdrop-blur-sm" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4 text-center">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="w-full max-w-2xl transform overflow-hidden rounded-3xl bg-white p-8 text-left align-middle shadow-2xl transition-all">
                  <div className="flex justify-between items-center mb-6 pb-4 border-b border-gray-100">
                    <Dialog.Title as="h3" className="text-lg font-bold text-gray-900 flex items-center gap-2">
                      <Clock className="text-blue-600" size={20} />
                      Log Perubahan Peserta
                    </Dialog.Title>
                    <button
                      onClick={() => setIsLogModalOpen(false)}
                      className="text-gray-400 hover:text-gray-600 transition-colors p-1.5 hover:bg-gray-100 rounded-lg cursor-pointer"
                    >
                      <X size={20} />
                    </button>
                  </div>

                  <div className="max-h-[30rem] overflow-y-auto pr-2">
                    {auditLogs.length === 0 ? (
                      <p className="text-sm text-gray-400 italic text-center py-8">
                        Belum ada riwayat perubahan data peserta
                      </p>
                    ) : (
                      <div className="relative border-l border-gray-200 ml-4 space-y-6">
                        {auditLogs.map((log: any) => {
                          const actorName = log.agentUser?.name || log.internalUser?.name || "System";
                          const platformLabel =
                            log.sourcePlatform === "cms"
                              ? "CMS Admin"
                              : log.sourcePlatform === "agentCms"
                                ? "Agent CMS (Spv/Admin)"
                                : "Agent Portal";
                          const isAdd = log.actionType === "ADD";
                          const participantName = log.participant?.name || "Peserta";

                          const getMeetingPointLabel = (mpId: string | number) => {
                            if (!mpId) return "-";
                            const mp = tripData?.destinations?.[0]?.destinationMeetingPoints?.find(
                              (item: any) => String(item.id) === String(mpId),
                            );
                            if (mp) {
                              return `${mp.time} — ${mp.meetingPoint?.location || mp.location || ""}`;
                            }
                            return `ID: ${mpId}`;
                          };

                          const isExpired = ["EXPIRED", "FAILED"].includes(log.paymentStatus?.toUpperCase());

                          return (
                            <div key={log.id} className="relative pl-6">
                              {/* Timeline icon */}
                              <div
                                className={`absolute -left-[11px] top-1 w-5 h-5 rounded-full flex items-center justify-center border-2 border-white text-white ${
                                  isExpired ? "bg-gray-300" : isAdd ? "bg-green-500" : "bg-blue-500"
                                }`}
                              >
                                {isAdd ? (
                                  <span className="text-[10px] font-bold leading-none">+</span>
                                ) : (
                                  <span className="text-[10px] font-bold leading-none">✎</span>
                                )}
                              </div>

                              <div>
                                <div className="flex flex-wrap items-center gap-2">
                                  <span className="font-bold text-sm text-gray-900">
                                    {isAdd ? "Penambahan Peserta" : "Perubahan Data Peserta"}
                                  </span>
                                  <span className="text-xs text-gray-400">
                                    {dayjs(log.createdAt).format("DD MMM YYYY, HH:mm:ss")}
                                  </span>
                                  {log.paymentStatus && (
                                    <span
                                      className={`text-[9px] font-extrabold px-1.5 py-0.5 rounded uppercase tracking-wide ${
                                        ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(
                                          log.paymentStatus.toUpperCase(),
                                        )
                                          ? "bg-green-100 text-green-700"
                                          : ["EXPIRED", "FAILED"].includes(log.paymentStatus.toUpperCase())
                                            ? "bg-red-100 text-red-700 line-through decoration-red-700/30"
                                            : "bg-yellow-100 text-yellow-700"
                                      }`}
                                    >
                                      {log.paymentStatus}
                                    </span>
                                  )}
                                </div>
                                <div className="text-[10px] text-gray-500 mt-0.5">
                                  oleh <span className="font-semibold text-gray-700">{actorName}</span> ({platformLabel}
                                  )
                                </div>

                                <div
                                  className={`mt-2 rounded-xl p-3.5 border text-xs ${
                                    isExpired
                                      ? "bg-gray-50/50 text-gray-400 border-gray-200/50"
                                      : "bg-gray-50 text-gray-600 border-gray-100"
                                  }`}
                                >
                                  {isAdd ? (
                                    <div>
                                      <p className="font-semibold mb-1.5 text-gray-700">
                                        Menambahkan peserta:{" "}
                                        <span
                                          className={
                                            isExpired ? "text-gray-400 line-through" : "text-blue-900 font-semibold"
                                          }
                                        >
                                          {participantName}
                                        </span>
                                      </p>
                                      <div
                                        className={`grid grid-cols-1 sm:grid-cols-2 gap-x-4 gap-y-1.5 ${isExpired ? "text-gray-400" : "text-gray-600"}`}
                                      >
                                        {log.changes?.phone?.new && (
                                          <div>
                                            <span className="font-medium text-gray-400">No. HP:</span>{" "}
                                            {log.changes.phone.new}
                                          </div>
                                        )}
                                        {log.changes?.email?.new && (
                                          <div>
                                            <span className="font-medium text-gray-400">Email:</span>{" "}
                                            {log.changes.email.new}
                                          </div>
                                        )}
                                        {log.changes?.noKtp?.new &&
                                          !String(log.changes.noKtp.new).startsWith("ktp-agent-") &&
                                          !String(log.changes.noKtp.new).startsWith("EMPTY-") && (
                                            <div>
                                              <span className="font-medium text-gray-400">No. KTP:</span>{" "}
                                              {log.changes.noKtp.new}
                                            </div>
                                          )}
                                        {log.changes?.gender?.new && (
                                          <div>
                                            <span className="font-medium text-gray-400">Jenis Kelamin:</span>{" "}
                                            {log.changes.gender.new === "Male" ? "Laki-laki" : "Perempuan"}
                                          </div>
                                        )}
                                        {log.changes?.dateOfBirth?.new && (
                                          <div>
                                            <span className="font-medium text-gray-400">Tgl Lahir:</span>{" "}
                                            {dayjs(log.changes.dateOfBirth.new).format("DD MMM YYYY")}
                                          </div>
                                        )}
                                        {log.changes?.meetingPointId?.new && (
                                          <div className="sm:col-span-2">
                                            <span className="font-medium text-gray-400">Meeting Point:</span>{" "}
                                            {getMeetingPointLabel(log.changes.meetingPointId.new)}
                                          </div>
                                        )}
                                      </div>
                                    </div>
                                  ) : (
                                    <div>
                                      <p className="font-semibold mb-2 text-gray-700">
                                        Mengubah data peserta:{" "}
                                        <span
                                          className={
                                            isExpired ? "text-gray-400 line-through" : "text-blue-900 font-semibold"
                                          }
                                        >
                                          {participantName}
                                        </span>
                                      </p>
                                      <div className="space-y-1.5">
                                        {Object.entries(log.changes || {}).map(([field, diff]: any) => {
                                          let fieldLabel = field;
                                          let oldValue = diff.old;
                                          let newValue = diff.new;

                                          if (field === "name") fieldLabel = "Nama";
                                          else if (field === "phone") fieldLabel = "No. HP";
                                          else if (field === "email") fieldLabel = "Email";
                                          else if (field === "noKtp") {
                                            fieldLabel = "No. KTP";
                                            if (
                                              oldValue &&
                                              (String(oldValue).startsWith("ktp-agent-") ||
                                                String(oldValue).startsWith("EMPTY-"))
                                            ) {
                                              oldValue = "-";
                                            }
                                            if (
                                              newValue &&
                                              (String(newValue).startsWith("ktp-agent-") ||
                                                String(newValue).startsWith("EMPTY-"))
                                            ) {
                                              newValue = "-";
                                            }
                                          } else if (field === "gender") {
                                            fieldLabel = "Jenis Kelamin";
                                            oldValue = oldValue
                                              ? oldValue === "Male"
                                                ? "Laki-laki"
                                                : "Perempuan"
                                              : "-";
                                            newValue = newValue
                                              ? newValue === "Male"
                                                ? "Laki-laki"
                                                : "Perempuan"
                                              : "-";
                                          } else if (field === "dateOfBirth") {
                                            fieldLabel = "Tanggal Lahir";
                                            oldValue = oldValue ? dayjs(oldValue).format("DD MMM YYYY") : "-";
                                            newValue = newValue ? dayjs(newValue).format("DD MMM YYYY") : "-";
                                          } else if (field === "meetingPointId") {
                                            fieldLabel = "Meeting Point";
                                            oldValue = getMeetingPointLabel(oldValue);
                                            newValue = getMeetingPointLabel(newValue);
                                          }

                                          return (
                                            <div
                                              key={field}
                                              className={`flex flex-wrap items-baseline gap-1 ${isExpired ? "text-gray-400" : "text-gray-600"}`}
                                            >
                                              <span className="font-semibold text-gray-500 w-24 inline-block">
                                                {fieldLabel}:
                                              </span>
                                              <span
                                                className={`line-through px-1 rounded ${isExpired ? "text-red-400/70 bg-red-50/20" : "text-red-500 bg-red-50"}`}
                                              >
                                                {String(oldValue || "-")}
                                              </span>
                                              <span className="text-gray-400 mx-1">→</span>
                                              <span
                                                className={`px-1 rounded font-medium ${isExpired ? "text-green-600/70 bg-green-50/20" : "text-green-700 bg-green-50"}`}
                                              >
                                                {String(newValue || "-")}
                                              </span>
                                            </div>
                                          );
                                        })}
                                      </div>
                                    </div>
                                  )}
                                </div>
                              </div>
                            </div>
                          );
                        })}
                      </div>
                    )}
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>
      {isPaymentMethodModalOpen && (
        <PaymentMethodModal
          onClose={() => {
            setIsPaymentMethodModalOpen(false);
            setRepaymentPaymentObj(null);
          }}
          onSelectPayment={(p) => {
            handleConfirmRepaymentPayment(p);
          }}
          totalPrice={repaymentPaymentObj?.amount || repaymentPaymentObj?.grossAmount || 0}
        />
      )}

      {/* ── Order Additional Modal ── */}
      {isOrderAdditionalModalOpen && (
        <OrderAdditionalModal
          onClose={() => setIsOrderAdditionalModalOpen(false)}
          additionalQuantities={additionalQuantities}
          additionalTotalPrice={additionalTotalPrice}
          isSubmitting={isOrderingAdditional}
          onSubmit={handleOrderAdditionalSubmit}
        />
      )}
    </div>
  );
}

// ─── Order Additional Modal ─────────────────────────────────────────────────
function OrderAdditionalModal({
  onClose,
  additionalQuantities,
  additionalTotalPrice,
  isSubmitting,
  onSubmit,
}: {
  onClose: () => void;
  additionalQuantities: any[];
  additionalTotalPrice: number;
  isSubmitting: boolean;
  onSubmit: (paymentMethod: string) => void;
}) {
  const [selectedPayment, setSelectedPayment] = useState<string | null>(null);
  const [expandedCategory, setExpandedCategory] = useState<string | null>(null);

  const paymentMethods = [
    {
      id: "va",
      name: "Virtual Account",
      icon: Building2,
      color: "blue",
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
      blue: "bg-blue-50 text-blue-600",
      purple: "bg-purple-50 text-purple-600",
      emerald: "bg-emerald-50 text-emerald-600",
      amber: "bg-amber-50 text-amber-600",
    };
    return colors[color] || colors.blue;
  };

  const selectedItems = additionalQuantities.filter((q) => q.quantity > 0);
  const QRIS_MAX_AMOUNT = 10_000_000;
  const isQrisDisabled = additionalTotalPrice >= QRIS_MAX_AMOUNT;

  return (
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-[9999] p-4">
      <div className="bg-white rounded-3xl shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-hidden flex flex-col animate-in fade-in zoom-in duration-200">
        {/* Header */}
        <div className="px-6 py-5 border-b border-gray-100 flex items-center justify-between bg-blue-50/50">
          <div>
            <h2 className="text-xl font-bold text-gray-900">Tambah Layanan</h2>
            <p className="text-sm text-gray-500 mt-0.5">Konfirmasi pesanan & pilih metode pembayaran</p>
          </div>
          <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-full transition-colors text-gray-400">
            <X size={20} />
          </button>
        </div>

        {/* Content */}
        <div className="flex-1 overflow-y-auto p-6 space-y-6">
          {/* Order Summary */}
          <div className="bg-gray-50 border border-gray-100 rounded-2xl p-4 space-y-2">
            <p className="text-[10px] font-bold text-gray-500 uppercase tracking-wider mb-2">
              Ringkasan Pesanan
            </p>
            {selectedItems.map((item) => (
              <div
                key={item.additionalId}
                className="flex justify-between text-sm text-gray-600"
              >
                <span>
                  {item.name} × {item.quantity}
                </span>
                <span className="font-semibold text-gray-800">
                  {formatRupiah((item.promoPrice ?? item.price) * item.quantity)}
                </span>
              </div>
            ))}
            <div className="border-t border-gray-200 pt-2 flex justify-between text-sm font-bold text-gray-900">
              <span>Subtotal</span>
              <span className="text-blue-600">{formatRupiah(additionalTotalPrice)}</span>
            </div>
          </div>

          {/* Payment Methods */}
          <div>
            <h3 className="font-bold text-gray-800 text-sm flex items-center gap-2 mb-3">
              <CreditCard className="w-4 h-4 text-blue-500" /> Pilih Metode Pembayaran
            </h3>
            <div className="space-y-2.5">
              {paymentMethods.map((method) => {
                const isExpanded = expandedCategory === method.id;
                const hasSub = method.banks || method.options;
                const subItems = method.banks || method.options;
                const isMethodQrisDisabled = isQrisDisabled && method.id.toUpperCase() === "QRIS";

                return (
                  <div key={method.id} className="space-y-2">
                    <button
                      type="button"
                      onClick={() => {
                        if (isMethodQrisDisabled) return;
                        if (hasSub) {
                          setExpandedCategory(isExpanded ? null : method.id);
                        } else {
                          setExpandedCategory(null);
                          setSelectedPayment(method.id);
                        }
                      }}
                      disabled={isMethodQrisDisabled}
                      className={`w-full flex items-center justify-between p-3.5 rounded-xl border transition-all text-left bg-white ${isMethodQrisDisabled
                        ? "opacity-50 cursor-not-allowed border-gray-200 bg-gray-50"
                        : `cursor-pointer ${
                          (hasSub && isExpanded) || (!hasSub && selectedPayment === method.id)
                            ? "border-blue-500 ring-2 ring-blue-50"
                            : "border-gray-200 hover:border-blue-200"
                        }`
                      }`}
                    >
                      <div className="flex items-center gap-3">
                        {method.image ? (
                          <img src={method.image} alt="" className={`w-10 h-10 object-contain ${isMethodQrisDisabled ? "grayscale" : ""}`} />
                        ) : (
                          <div className={`p-2 rounded-lg ${getColorClasses(method.color)}`}>
                            <method.icon className="w-5 h-5" />
                          </div>
                        )}
                        <div>
                          <span className={`font-bold text-sm ${isMethodQrisDisabled ? "text-gray-400" : "text-gray-800"}`}>{method.name}</span>
                          {isMethodQrisDisabled ? (
                            <p className="text-[10px] text-red-500 mt-0.5">Tidak tersedia untuk transaksi ≥ Rp10.000.000</p>
                          ) : method.description ? (
                            <p className="text-xs text-gray-400 mt-0.5">{method.description}</p>
                          ) : null}
                        </div>
                      </div>
                      {hasSub && !isMethodQrisDisabled ? (
                        <ChevronRight
                          className={`w-4 h-4 text-gray-400 transition-transform ${isExpanded ? "rotate-90" : ""}`}
                        />
                      ) : (
                        !isMethodQrisDisabled && selectedPayment === method.id && (
                          <div className="w-5 h-5 bg-blue-500 rounded-full flex items-center justify-center shrink-0">
                            <Check className="w-3 h-3 text-white" />
                          </div>
                        )
                      )}
                    </button>

                    {hasSub && isExpanded && subItems && (
                      <div className="grid grid-cols-2 sm:grid-cols-3 gap-2 p-3 bg-gray-50 rounded-xl">
                        {subItems.map((option) => (
                          <button
                            key={option.id}
                            type="button"
                            onClick={() => setSelectedPayment(option.id)}
                            className={`relative flex flex-col items-center gap-1.5 p-3 rounded-xl border transition-all bg-white cursor-pointer ${
                              selectedPayment === option.id
                                ? "border-blue-500 shadow-sm"
                                : "border-transparent hover:border-gray-200"
                            }`}
                          >
                            <img src={option.image} alt={option.name} className="w-8 h-8 object-contain" />
                            <span className="text-[10px] font-bold text-gray-600 uppercase tracking-wider">
                              {option.name}
                            </span>
                            {selectedPayment === option.id && (
                              <div className="absolute top-1.5 right-1.5">
                                <div className="w-4 h-4 bg-blue-500 rounded-full flex items-center justify-center">
                                  <Check className="w-2.5 h-2.5 text-white" />
                                </div>
                              </div>
                            )}
                          </button>
                        ))}
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        </div>

        {/* Footer */}
        <div className="p-6 border-t border-gray-100 bg-gray-50 flex items-center justify-between gap-4 shrink-0">
          <div className="text-left">
            <p className="text-[10px] text-gray-400 uppercase font-bold tracking-wider">
              Total Pembayaran
            </p>
            <p className="text-lg font-black text-blue-600">
              {formatRupiah(additionalTotalPrice)}
            </p>
          </div>

          <div className="flex gap-3">
            <button
              type="button"
              onClick={onClose}
              className="px-5 py-2.5 font-bold text-gray-600 rounded-xl hover:bg-gray-200 transition-colors text-sm border-0 bg-transparent cursor-pointer"
            >
              Batal
            </button>
            <button
              type="button"
              onClick={() => selectedPayment && onSubmit(selectedPayment)}
              disabled={isSubmitting || !selectedPayment}
              className="px-6 py-2.5 bg-blue-600 text-white font-bold rounded-xl hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed transition-all text-sm cursor-pointer border-0 shadow-md shadow-blue-100 flex items-center gap-1.5 active:scale-95"
            >
              {isSubmitting ? (
                <>
                  <Loader2 className="animate-spin w-4 h-4" />
                  Memproses...
                </>
              ) : (
                <>
                  Bayar Sekarang
                  <ChevronRight className="w-4 h-4" />
                </>
              )}
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
