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
  Tag,
  ChevronDown,
  Receipt,
  Printer,
  Pencil,
} from "lucide-react";

import { Modal } from "../../components/ui/modal";
import { Dialog, Transition } from "@headlessui/react";
import { InvoiceHistoryModal } from "./components/InvoiceHistoryModal";

import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";
import toast from "react-hot-toast";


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
                className={`border rounded-2xl overflow-hidden transition-all duration-200 ${isMethodQrisDisabled ? "opacity-50" : isExpanded ? "border-primary-500 ring-4 ring-primary-50" : "border-gray-100"}`}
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
                          className={`p-3 rounded-xl border-2 transition-all text-left flex items-center gap-2 ${selectedSub?.sub.id === sub.id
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
      return { label: "Sebagian (DP)", bg: "bg-primary-100", text: "text-primary-700" };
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
              border-top: 3px solid #25A6DD;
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
  const [isInvoiceHistoryModalOpen, setIsInvoiceHistoryModalOpen] = useState(false);

  const [openPaymentIds, setOpenPaymentIds] = useState<Record<string | number, boolean>>({});
  const togglePaymentAccordion = (id: string | number) => {
    setOpenPaymentIds((prev) => ({ ...prev, [id]: !prev[id] }));
  };

  const allInvoices = useMemo(() => {
    const payloadPayments = (data?.payload as any)?.payments;
    const payments = payloadPayments || data?.payment?.details || [];
    if (!Array.isArray(payments)) return [];

    const invoices = payments
      .flatMap((p: any) => p.paymentInvoices || [])
      .sort((a: any, b: any) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

    if (invoices.length > 0) return invoices;

    return payments
      .filter((p: any) => p.orderId)
      .map((p: any) => ({
        id: p.id,
        invoiceNumber: p.orderId,
        createdAt: p.createdAt,
      }))
      .sort((a: any, b: any) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());
  }, [data]);

  const handleOpenInvoice = (invNumber?: string) => {
    if (!id) return;
    if (invNumber) {
      window.open(`/booking/${id}/invoice?inv=${invNumber}`, "_blank");
      return;
    }

    if (allInvoices.length <= 1) {
      const url = `/booking/${id}/invoice${allInvoices.length === 1 ? `?inv=${allInvoices[0].invoiceNumber}` : ""}`;
      window.open(url, "_blank");
    } else {
      setIsInvoiceHistoryModalOpen(true);
    }
  };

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
  const [editMode, setEditMode] = useState<"all" | "single">("all");
  const [selectedEditIndex, setSelectedEditIndex] = useState<number>(0);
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
          map[key] = { name, quantity: qty };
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
        <div className="h-10 w-10 animate-spin rounded-full border-4 border-gray-300 border-t-primary-500" />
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
  const activeTier = payload?.selectedTier || payload?.tier;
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
    if (newParticipantsCount <= 0) {
      toast.error("Jumlah pax tambahan minimal 1");
      return;
    }

    if (!selectedPaymentMethod) {
      toast.error("Pilih metode pembayaran terlebih dahulu");
      return;
    }

    const paymentWindow = openPaymentWindowWithLoading("Menyiapkan Pembayaran Peserta");
    setIsSubmitting(true);
    try {
      const additionalPayload = selectedAdditionals
        .filter((a) => a.qty > 0)
        .map((a) => ({ additionalId: a.additionalId, quantity: a.qty }));

      const json = await addParticipants(data.id, [], selectedPaymentMethod, additionalPayload, newParticipantsCount);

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

  const checkParticipantIncomplete = (p: any) => {
    const isPlaceholderName = !p.name || p.name.includes("(Tambahan Agent)") || /^Peserta \d+/i.test(p.name.trim());
    const isMissingPhone = !p.phone || p.phone.trim() === "";
    const isMissingEmail = !p.email || p.email.trim() === "";
    const isMissingKtp = !p.noKtp || p.noKtp.trim() === "" || p.noKtp.startsWith("ktp-agent-") || p.noKtp.startsWith("EMPTY-");
    const isMissingGender = !p.gender;
    const isMissingDob = !p.dateOfBirth;

    const isIncomplete = isPlaceholderName || isMissingPhone || isMissingEmail || isMissingKtp || isMissingGender || isMissingDob;
    return {
      isIncomplete,
      isPlaceholderName,
      isMissingPhone,
      isMissingEmail,
      isMissingKtp,
      isMissingGender,
      isMissingDob,
    };
  };

  const handleOpenGlobalEditModal = () => {
    const editableParticipants = participants.filter((p: any) => {
      const pStatus = p.paymentStatus?.toUpperCase() || (data.status?.toUpperCase() === "PAID" ? "PAID" : "PENDING");
      return !["EXPIRED", "FAILED"].includes(pStatus);
    });

    const initialFormData = editableParticipants.map((p: any) => ({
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
    setEditErrors(editableParticipants.map(() => ({})));
    setEditMode("all");
    setSelectedEditIndex(0);
    setIsEditModalOpen(true);
  };

  const handleOpenSingleEditModal = (targetIndex: number) => {
    const editableParticipants = participants.filter((p: any) => {
      const pStatus = p.paymentStatus?.toUpperCase() || (data.status?.toUpperCase() === "PAID" ? "PAID" : "PENDING");
      return !["EXPIRED", "FAILED"].includes(pStatus);
    });

    const initialFormData = editableParticipants.map((p: any) => ({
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
    setEditErrors(editableParticipants.map(() => ({})));
    setEditMode("single");
    setSelectedEditIndex(Math.min(targetIndex, Math.max(0, editableParticipants.length - 1)));
    setIsEditModalOpen(true);
  };

  const handleEditParticipantSubmit = async () => {
    if (editMode === "single") {
      const p = editParticipants[selectedEditIndex];
      if (!p) return;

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

      const newErrors = [...editErrors];
      newErrors[selectedEditIndex] = errors;
      setEditErrors(newErrors);

      if (Object.keys(errors).length > 0) {
        toast.error("Mohon periksa kembali data peserta");
        return;
      }

      setIsEditing(true);
      try {
        const payloadParticipants = [
          {
            participantId: p.id,
            name: p.name.trim(),
            phone: p.phone.trim(),
            email: p.email.trim() || undefined,
            noKtp: p.noKtp.trim() || undefined,
            gender: p.gender || undefined,
            dateOfBirth: p.dateOfBirth || undefined,
            meetingPointId: p.meetingPointId,
            oldNoKtp: p.original?.noKtp,
            oldName: p.original?.name,
            oldEmail: p.original?.email,
          },
        ];

        await updateParticipants(data.id, payloadParticipants);

        toast.success(`Berhasil mengupdate data peserta #${selectedEditIndex + 1}`);
        setIsEditModalOpen(false);
        fetchBookingData();
      } catch (err: any) {
        toast.error(err.message || "Gagal mengupdate data peserta");
      } finally {
        setIsEditing(false);
      }
    } else {
      // Global Edit Mode (editing ALL participants at once)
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

      const firstErrorIndex = newErrors.findIndex((errors) => Object.keys(errors).length > 0);
      if (firstErrorIndex !== -1) {
        setSelectedEditIndex(firstErrorIndex);
        toast.error(`Mohon periksa kembali data peserta #${firstErrorIndex + 1}`);
        return;
      }

      setIsEditing(true);
      try {
        const payloadParticipants = editParticipants.map((p) => ({
          participantId: p.id,
          name: p.name.trim(),
          phone: p.phone.trim(),
          email: p.email.trim() || undefined,
          noKtp: p.noKtp.trim() || undefined,
          gender: p.gender || undefined,
          dateOfBirth: p.dateOfBirth || undefined,
          meetingPointId: p.meetingPointId,
          oldNoKtp: p.original?.noKtp,
          oldName: p.original?.name,
          oldEmail: p.original?.email,
        }));

        await updateParticipants(data.id, payloadParticipants);

        toast.success("Berhasil mengupdate seluruh data peserta");
        setIsEditModalOpen(false);
        fetchBookingData();
      } catch (err: any) {
        toast.error(err.message || "Gagal mengupdate data peserta");
      } finally {
        setIsEditing(false);
      }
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
              <span className="inline-flex items-center px-2 py-0.5 rounded text-[10px] font-bold bg-primary-100 text-primary-800 uppercase shadow-sm">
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
        <div className="ml-auto flex items-center gap-3">
          {/* <button
            type="button"
            onClick={() => handleOpenInvoice()}
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-white border border-gray-200 text-xs font-bold text-gray-700 hover:bg-gray-50 hover:text-primary-600 shadow-sm transition-all active:scale-95 cursor-pointer"
          >
            <Printer size={15} className="text-primary-600" />
            <span>Cetak Invoice</span>
          </button> */}
          {(() => {
            const pendingPayment = payload?.payments?.find(
              (p: any) => p.status.toUpperCase() === "PENDING" && p.xenditInvoiceUrl
            ) || (data.status === "pending" ? payload?.payments?.find((p: any) => p.status.toUpperCase() === "PENDING") : null);

            if (!pendingPayment) return null;
            const timerStart = pendingPayment.createdAt || data.createdAt;
            return <CountdownTimer createdAt={timerStart} />;
          })()}
        </div>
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


          {/* ── Informasi Trip ── */}
          <div className="bg-white rounded-xl border border-gray-200 p-6">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-base font-bold text-gray-900">Informasi Trip</h3>
              {isFirstPaymentPaid && !hasBlockingPendingPayment && data.tripDate?.status?.toLowerCase() === "pending" && (
                <button
                  disabled={remainingSlots <= 0}
                  onClick={() => setIsAddParticipantModalOpen(true)}
                  className={`px-4 py-2 rounded-lg text-sm font-bold transition-all ${remainingSlots <= 0
                    ? "bg-gray-100 text-gray-400 cursor-not-allowed"
                    : "bg-primary-600 text-white hover:bg-primary-700 active:scale-95"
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
              <div className="flex items-center gap-2.5 text-sm sm:col-span-2">
                <Flag className="text-gray-400 shrink-0" size={16} />
                <span className="text-gray-500 font-medium">Tipe Trip:</span>
                {data.tripDate?.isGuarantee || payload?.tripType === "private" ? (
                  <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-purple-100 text-purple-800">
                    Private Trip
                  </span>
                ) : (
                  <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-primary-100 text-primary-800">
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
                  <Clock size={12} className="text-primary-600" />
                  Log Perubahan
                </button>
              </div>
              {(() => {
                const isShow =
                  data.tripDate?.status?.toLowerCase() === "pending" || data.tripDate?.status?.toLowerCase() === "full";
                if (!isShow) return null;

                const editableParticipants = participants.filter((p: any) => {
                  const pStatus = p.paymentStatus?.toUpperCase() || (data.status?.toUpperCase() === "PAID" ? "PAID" : "PENDING");
                  return !["EXPIRED", "FAILED"].includes(pStatus);
                });
                if (editableParticipants.length > 0) {
                  return (
                    <button
                      type="button"
                      onClick={handleOpenGlobalEditModal}
                      className="px-4 py-2 rounded-xl text-sm font-bold bg-primary-600 text-white hover:bg-primary-700 transition-all active:scale-95 flex items-center gap-1.5 shadow-sm shadow-primary-100 cursor-pointer"
                    >
                      Edit Data Peserta
                    </button>
                  );
                }
                return null;
              })()}
            </div>

            {/* Incomplete Data Top Warning Banner */}
            {(() => {
              const incompleteCount = participants.filter((p: any) => {
                const pStatus = p.paymentStatus?.toUpperCase() || (data.status?.toUpperCase() === "PAID" ? "PAID" : "PENDING");
                if (["EXPIRED", "FAILED"].includes(pStatus)) return false;
                return checkParticipantIncomplete(p).isIncomplete;
              }).length;

              if (incompleteCount === 0) return null;

              return (
                <div className="mb-4 p-3.5 bg-amber-50 border border-amber-200/80 rounded-xl flex items-center justify-between gap-3 text-xs text-amber-900 shadow-sm animate-in fade-in duration-200">
                  <div className="flex items-center gap-2.5">
                    <AlertTriangle size={18} className="text-amber-600 shrink-0" />
                    <div>
                      <p className="font-bold text-amber-900">Perhatian: {incompleteCount} Peserta Belum Lengkap</p>
                      <p className="text-amber-700 text-[11px] mt-0.5">Mohon lengkapi biodata peserta sebelum tanggal keberangkatan.</p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={handleOpenGlobalEditModal}
                    className="px-3.5 py-1.5 bg-amber-600 hover:bg-amber-700 text-white rounded-xl font-bold transition-all text-xs shrink-0 shadow-sm shadow-amber-200 active:scale-95 cursor-pointer"
                  >
                    Lengkapi Data Peserta
                  </button>
                </div>
              );
            })()}

            {participants.length === 0 ? (
              <p className="text-sm text-gray-400 italic">Tidak ada data peserta</p>
            ) : (
              <div className="grid grid-cols-1 gap-4">
                {participants.map((p: any, idx: number) => {
                  const pStatus = p.paymentStatus?.toUpperCase() || (data.status?.toUpperCase() === "PAID" ? "PAID" : "PENDING");
                  const isPaid = ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(pStatus);
                  const isExpired = ["EXPIRED", "FAILED"].includes(pStatus);
                  const isPending = pStatus === "PENDING";
                  const incompleteInfo = checkParticipantIncomplete(p);
                  const isIncomplete = incompleteInfo.isIncomplete && !isExpired;

                  return (
                    <div
                      key={idx}
                      className={`rounded-xl p-5 shadow-sm transition-all border ${
                        isExpired
                          ? "bg-gray-50 border-gray-200 opacity-60 grayscale-[0.5]"
                          : isIncomplete
                            ? "bg-amber-50/20 border-amber-200 border-l-4 border-l-amber-500 shadow-amber-100/40"
                            : "bg-gray-50 border-gray-200 hover:border-gray-300"
                      }`}
                    >
                      <div className="flex items-center justify-between mb-4 pb-3 border-b border-gray-200">
                        <div className="flex items-center gap-3">
                          <div className="flex h-10 w-10 items-center justify-center rounded-full bg-primary-100 text-primary-600 font-bold shrink-0">
                            {idx + 1}
                          </div>
                          <div>
                            <h4 className="flex flex-wrap items-center gap-2 text-base font-bold text-gray-900">
                              {p.name || "-"}
                              {(p.isPic || p.label === "pic" || p.label?.startsWith("pic")) && (
                                <span className="text-[10px] bg-primary-100 text-primary-700 px-2 py-0.5 rounded-full font-semibold uppercase tracking-wide">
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
                              <span>{p.gender ? (p.gender === "Male" ? "Laki-Laki" : "Perempuan") : <span className="text-amber-600 font-medium italic">Belum diisi</span>}</span>
                            </div>
                          </div>
                        </div>

                        {/* Status Badge */}
                        <div className="flex flex-col items-end gap-1.5">
                          <div className="flex items-center gap-1.5 flex-wrap justify-end">
                            {isIncomplete && (
                              <span className="inline-flex items-center gap-1 text-[10px] px-2 py-1 rounded-lg font-bold bg-amber-100 text-amber-800 border border-amber-300 shadow-xs">
                                <AlertTriangle size={11} className="text-amber-600 shrink-0" />
                                Data Belum Lengkap
                              </span>
                            )}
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
                          </div>
                        </div>
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-y-3 gap-x-6">
                        <div className="flex items-start gap-2.5">
                          <Cake className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">Tanggal Lahir</p>
                            <p className="text-sm font-medium text-gray-800">
                              {p.dateOfBirth ? dayjs(p.dateOfBirth).format("DD MMM YYYY") : <span className="text-amber-600 font-normal italic text-xs">Belum diisi</span>}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-start gap-2.5">
                          <Phone className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">No. Telepon</p>
                            <p className="text-sm font-medium text-gray-800">
                              {p.phone ? p.phone : <span className="text-amber-600 font-normal italic text-xs">Belum diisi</span>}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-start gap-2.5">
                          <Mail className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">Email</p>
                            <p className="text-sm font-medium text-gray-800 break-all">
                              {p.email ? p.email : <span className="text-amber-600 font-normal italic text-xs">Belum diisi</span>}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-start gap-2.5">
                          <CreditCard className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">No. Identitas (KTP)</p>
                            <p className="text-sm font-medium text-gray-800">
                              {!p.noKtp || p.noKtp.startsWith("ktp-agent-") || p.noKtp.startsWith("EMPTY-")
                                ? <span className="text-amber-600 font-normal italic text-xs">Belum diisi</span>
                                : p.noKtp}
                            </p>
                          </div>
                        </div>

                        <div className="flex items-start gap-2.5">
                          <MapPin className="text-gray-400 mt-0.5 shrink-0" size={16} />
                          <div>
                            <p className="text-xs text-gray-500 mb-0.5">Meeting Point</p>
                            <p className="text-sm font-medium text-gray-800">
                              {p.meetingPoints ? `${p.meetingPoints.time} — ${p.meetingPoints.location}` : <span className="text-amber-600 font-normal italic text-xs">Belum diisi</span>}
                            </p>
                          </div>
                        </div>
                      </div>

                      {!isExpired && (
                        <div className={`mt-4 pt-3 border-t flex items-center justify-between gap-2 text-xs ${
                          isIncomplete ? "border-amber-200/80" : "border-gray-200/80"
                        }`}>
                          {isIncomplete ? (
                            <span className="flex items-center gap-1.5 font-medium text-amber-800 text-[11px] sm:text-xs">
                              <AlertTriangle size={13} className="text-amber-600 shrink-0" />
                              Biodata peserta belum lengkap.
                            </span>
                          ) : (
                            <span className="text-gray-400 text-[11px] hidden sm:inline">Biodata peserta sudah terisi</span>
                          )}
                          <button
                            type="button"
                            onClick={() => handleOpenSingleEditModal(idx)}
                            className={`inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-bold transition-all shadow-xs cursor-pointer active:scale-95 ${
                              isIncomplete
                                ? "bg-amber-600 hover:bg-amber-700 text-white shadow-amber-200 ml-auto"
                                : "bg-white border border-gray-200 text-gray-700 hover:bg-gray-100 hover:text-primary-600 ml-auto"
                            }`}
                          >
                            <Pencil size={12} className={isIncomplete ? "text-white" : "text-primary-600"} />
                            {isIncomplete ? "Lengkapi Data" : "Ubah Data"}
                          </button>
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            )}

            {/* ── Layanan Tambahan (Additionals) ── */}
            {paidAdditionalOrders.length > 0 && (
              <div className="mt-6 pt-6 border-t border-gray-100 animate-in fade-in slide-in-from-bottom-3 duration-300">
                <h4 className="flex items-center gap-2 text-sm font-bold text-gray-900 mb-4">
                  <Package size={16} className="text-primary-600" />
                  Additionals
                </h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4">
                  {paidAdditionalOrders.map((item: any, idx: number) => {
                    const label = item.name || item.label || `Additional #${item.additionalId}`;
                    const qty = item.quantity ?? item.qty ?? 0;
                    return (
                      <div
                        key={idx}
                        className="flex items-center justify-between p-3.5 bg-gray-50 border border-gray-200 rounded-xl hover:border-primary-200 hover:bg-primary-50/10 transition-all duration-200"
                      >
                        <span className="text-xs font-semibold text-gray-700">{label}</span>
                        <span className="text-xs font-bold bg-primary-50 text-primary-700 px-2.5 py-1 rounded-lg">{qty}</span>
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
                  <div className="bg-primary-600 text-white rounded-full w-5 h-5 flex items-center justify-center">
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
                        className={`flex items-center justify-between gap-4 rounded-xl px-4 py-3.5 border transition-all duration-150 ${quantity > 0
                          ? "border-primary-300 bg-primary-50/30 shadow-sm"
                          : "border-gray-100 bg-gray-50/50 hover:border-gray-200"
                          }`}
                      >
                        <div className="flex items-center gap-3 min-w-0">
                          <div className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 transition-colors ${quantity > 0 ? "bg-primary-600" : "bg-gray-100"}`}>
                            <Package className={`w-5 h-5 ${quantity > 0 ? "text-white" : "text-gray-400"}`} />
                          </div>
                          <div className="flex-1 min-w-0 text-left">
                            <p className="text-sm font-semibold text-gray-800 truncate">
                              {item.name}
                            </p>
                            <p className="text-xs font-bold text-primary-600 mt-0.5">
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
                            className={`w-4 text-center text-sm font-bold tabular-nums ${quantity > 0 ? "text-primary-700" : "text-gray-400"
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
                  <div className="mt-4 p-4 bg-primary-50 rounded-xl flex flex-col sm:flex-row justify-between sm:items-center gap-4 border border-primary-100">
                    <div>
                      <p className="text-xs text-primary-500 font-bold mb-1">
                        Total Layanan Tambahan
                      </p>
                      <p className="text-lg sm:text-xl font-black text-gray-900">
                        {formatRupiah(additionalTotalPrice)}
                      </p>
                    </div>
                    <button
                      onClick={() => setIsOrderAdditionalModalOpen(true)}
                      className="bg-primary-600 hover:bg-primary-700 text-white font-bold py-2.5 px-6 rounded-xl transition-all flex items-center justify-center gap-2 text-sm cursor-pointer border-0 w-full sm:w-auto shadow-md shadow-primary-100 active:scale-95"
                    >
                      Pilih Pembayaran <ChevronRight className="w-4 h-4" />
                    </button>
                  </div>
                )}
              </div>
            )}


          </div>
        </div>

        {/* Right Column: Detail Pembayaran / Payment Details */}
        <div className="lg:col-span-5 space-y-6 sticky top-24 self-start">
          <div className="bg-white rounded-xl shadow-sm border border-gray-200">
            <div className="p-5 border-b border-gray-100 flex justify-between items-center flex-wrap gap-2">
              <h2 className="text-lg font-bold text-gray-900">Detail Pembayaran</h2>
              <div className="flex items-center gap-3">
                <button
                  type="button"
                  onClick={() => handleOpenInvoice()}
                  className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-bold border border-gray-200 text-gray-700 hover:bg-gray-50 hover:text-primary-600 transition-all shadow-sm bg-white cursor-pointer"
                  title="Cetak Invoice Booking"
                >
                  <Printer size={14} className="text-primary-600" />
                  <span>Cetak Invoice</span>
                </button>
                <div className="flex items-center gap-1 text-xs text-gray-500 font-medium">
                  <Receipt className="w-4 h-4 text-gray-400" />
                  <span>Rincian Pembayaran</span>
                </div>
              </div>
            </div>

            <div className="p-5 flex flex-col gap-5">
              {/* Grand Total Summary Card */}
              {(() => {
                const payments = payload?.payments || [];
                const paidPayments = payments.filter(
                  (p: any) => p.status === "PAID" || p.status === "paid" || p.status === "SETTLED"
                );
                const paidPaymentsCount = paidPayments.length;
                const totalPaid = paidPayments.reduce((acc: number, p: any) => acc + (Number(p.amount) || 0), 0);
                const remainingBalance = Math.max(0, totalPrice - totalPaid);

                return (
                  <>
                    <div className="bg-primary-600 rounded-xl p-5 text-white shadow-md relative overflow-hidden">
                      <div className="absolute top-0 right-0 -mt-4 -mr-4 w-24 h-24 bg-white opacity-10 rounded-full" />

                      <p className="text-xs text-primary-100 font-medium uppercase tracking-wider mb-1">
                        Grand Total (Trip + Additional)
                      </p>
                      <h3 className="text-2xl font-bold mb-4 border-b border-primary-500/50 pb-3">
                        {formatRupiah(totalPrice)}
                      </h3>

                      <div className="flex justify-between items-end gap-2">
                        <div>
                          <p className="text-xs text-primary-200 mb-0.5">
                            Total Terbayar ({paidPaymentsCount} Transaksi)
                          </p>
                          <p className="text-sm font-semibold">{formatRupiah(totalPaid)}</p>
                        </div>
                        {remainingBalance > 0 && (
                          <div className="bg-yellow-400 text-yellow-900 px-3 py-2 rounded-lg text-right shadow-sm">
                            <p className="text-[10px] font-bold uppercase mb-0.5">Sisa Pelunasan</p>
                            <p className="text-base font-bold">{formatRupiah(remainingBalance)}</p>
                          </div>
                        )}
                      </div>
                    </div>

                    {/* Tiering active notice if tier exists */}
                    {activeTier && (
                      <div className="bg-indigo-50 border border-indigo-100 rounded-lg p-3 flex gap-3 items-start">
                        <Tag className="w-4 h-4 text-indigo-500 shrink-0 mt-0.5" />
                        <div>
                          <p className="text-sm font-bold text-indigo-900">Harga Tiering Aktif!</p>
                          <p className="text-xs text-indigo-700 mt-0.5">
                            Total mencapai {participantCount} pax. Harga dasar: <strong>{formatRupiah(pricePerPax)}/pax</strong>.
                          </p>
                        </div>
                      </div>
                    )}

                    {/* Billing History */}
                    <div>
                      <h3 className="text-sm font-bold text-gray-700 mb-3 flex items-center gap-2">
                        <Clock className="w-4 h-4 text-gray-400" /> Riwayat Tagihan
                      </h3>

                      <div className="flex flex-col gap-2.5">
                        {payments.length > 0 ? (
                          (() => {
                            // Calculate initial pax count for DP Awal label freeze
                            let totalAddedPax = 0;
                            payments.forEach((p: any) => {
                              if (p.orderId?.startsWith("TB-ADD-")) {
                                const items = p.items || p.rawResponse?.items || [];
                                const addTripItem = items.find((i: any) => i.name && i.name.includes("Penambahan peserta"));
                                if (addTripItem) {
                                  const match = addTripItem.name.match(/\(\+(\d+)\s*pax\)/i);
                                  if (match && match[1]) {
                                    totalAddedPax += parseInt(match[1], 10);
                                  }
                                }
                              }
                            });
                            const initialPaxCount = Math.max(1, (participantCount || 1) - totalAddedPax);

                            // DP paid status check
                            const initialDpPmt = payments.find((p: any) => p.orderId?.endsWith("-DP") || (!p.orderId?.startsWith("TB-ADD-") && !p.orderId?.endsWith("-FINAL")));
                            const isDpPaid = data?.paymentScheme === "DP"
                              ? (Boolean(data?.dpPaid) || ["PAID", "paid", "SETTLED", "SUCCESS", "COMPLETED"].includes(initialDpPmt?.status))
                              : true;

                            // Initial additionals list (from persistent initial_additional_order)
                            const initialAdditionals = (() => {
                              const list = payload?.initial_additional_order || (data as any)?.additional_order || (data as any)?.additionalOrder || payload?.additional_order || [];
                              return Array.isArray(list) ? list.filter((a: any) => Number(a.quantity || a.qty || 0) > 0) : [];
                            })();

                            return payments.map((pmt: any, pIdx: number) => {
                              const isPaid = pmt.status === "PAID" || pmt.status === "paid" || pmt.status === "SETTLED";
                              const pmtStatus = pmt.status?.toUpperCase() || "UNPAID";
                              const isExpired = pmtStatus === "EXPIRED" || pmtStatus === "FAILED";
                              const isAddition = pmt.orderId?.startsWith("TB-ADD-");
                              const isAdditionalOrder = pmt.orderId?.startsWith("TB-ADDL-");

                              let label = "Pembayaran Awal";
                              if (isAdditionalOrder) {
                                label = "Pembayaran Layanan Tambahan";
                              } else if (isAddition) {
                                label = `Penambahan Peserta #${pIdx}`;
                              } else if (pmt.orderId?.endsWith("-DP")) {
                                label = `DP Awal (${initialPaxCount} Pax)`;
                              } else if (pmt.orderId?.endsWith("-FINAL")) {
                                label = "Tagihan Pelunasan";
                              } else if (data?.paymentScheme === "DP") {
                                label = pIdx === 0 ? `DP Awal (${initialPaxCount} Pax)` : "Tagihan Pelunasan";
                              } else {
                                label = "Pembayaran Penuh (Lunas)";
                              }

                              const isPelunasanCard = pmt.orderId?.endsWith("-FINAL") || label === "Tagihan Pelunasan";
                              const isUnpaidPelunasan = isPelunasanCard && !isPaid;

                              const isAccordionOpen = openPaymentIds[pmt.id || pIdx] ?? (!isPaid);

                              const dpDeadlineDate = payload?.dpDeadline ?? (data.tripDate?.date
                                ? dayjs(data.tripDate.date).subtract(data.trip?.dpRepaymentDaysBefore ?? 14, "day").format("YYYY-MM-DD")
                                : null);

                              const isPastDue = dpDeadlineDate
                                ? dayjs().isAfter(dayjs(dpDeadlineDate).endOf("day"))
                                : false;

                              const itemsList = pmt.items || pmt.rawResponse?.items || [];
                              const pmtInvoiceUrl = pmt.xenditInvoiceUrl || pmt.invoiceUrl || pmt.rawResponse?.invoiceUrl || pmt.rawResponse?.invoice_url;
                              const hasActiveInvoice = Boolean(pmtInvoiceUrl) && pmtStatus === "PENDING";

                              return (
                                <div
                                  key={pmt.id || pIdx}
                                  className={`rounded-lg overflow-hidden transition-all ${isUnpaidPelunasan
                                    ? "border-2 border-yellow-300 shadow-sm"
                                    : isPaid
                                      ? "border border-gray-200"
                                      : "border border-indigo-200"
                                    }`}
                                >
                                  <button
                                    type="button"
                                    onClick={() => togglePaymentAccordion(pmt.id || pIdx)}
                                    className={`w-full p-3 flex items-center justify-between text-left transition-colors ${isUnpaidPelunasan
                                      ? "bg-yellow-50/60 hover:bg-yellow-100/50"
                                      : "bg-white hover:bg-gray-50"
                                      }`}
                                  >
                                    <div>
                                      <div className="flex items-center gap-2 mb-0.5">
                                        <span className={`font-bold text-sm ${isUnpaidPelunasan ? "text-yellow-900" : "text-gray-800"}`}>
                                          {label}
                                        </span>
                                        <span
                                          className={`text-[9px] px-1.5 py-0.5 rounded font-bold uppercase ${isPaid
                                            ? "bg-green-100 text-green-700 border border-green-200"
                                            : isExpired
                                              ? "bg-red-100 text-red-600 border border-red-200"
                                              : "bg-yellow-100 text-yellow-800 border border-yellow-200"
                                            }`}
                                        >
                                          {isPaid ? "PAID" : pmtStatus}
                                        </span>
                                        {hasActiveInvoice && pmt.createdAt && (
                                          <span className="text-xs">
                                            <CountdownTimerInline createdAt={pmt.createdAt} />
                                          </span>
                                        )}
                                      </div>
                                      <div className={`text-xs ${isUnpaidPelunasan ? "text-yellow-700 font-bold" : "text-gray-500"}`}>
                                        {formatRupiah(pmt.amount)} &bull;{" "}
                                        {isPelunasanCard
                                          ? `Jatuh Tempo: ${dpDeadlineDate ? dayjs(dpDeadlineDate).format("DD MMM YYYY") : dayjs(pmt.createdAt).format("DD MMM YYYY")
                                          }`
                                          : dayjs(pmt.createdAt).format("DD MMM YYYY, HH:mm")}
                                      </div>
                                    </div>
                                    <ChevronDown
                                      className={`w-4 h-4 transition-transform duration-200 ${isUnpaidPelunasan ? "text-yellow-600" : "text-gray-400"
                                        } ${isAccordionOpen ? "rotate-180" : "rotate-0"}`}
                                    />
                                  </button>

                                  {isAccordionOpen && (
                                    <div className="bg-white px-3 py-3 border-t border-gray-100 text-xs">
                                      <div className="space-y-1.5 text-gray-500">
                                        <div className="flex justify-between">
                                          <span>Order ID</span>
                                          <span className="font-mono text-gray-800">{pmt.orderId}</span>
                                        </div>
                                        <div className="flex justify-between">
                                          <span>Metode Pembayaran</span>
                                          <span className="font-medium text-gray-800">
                                            {pmt.method && !["pending", "pending_selection", "unselected"].includes(pmt.method.toLowerCase())
                                              ? (PAYMENT_METHOD_LABELS[pmt.method.toLowerCase()] ?? PAYMENT_METHOD_LABELS[pmt.method] ?? pmt.method)
                                              : "Belum Dipilih"}
                                          </span>
                                        </div>

                                        {itemsList.length > 0 && (
                                          <div className="mt-2 pt-2 border-t border-gray-100 space-y-1">
                                            {itemsList.map((item: any, iIdx: number) => {
                                              let displayPrice = Number(item.price || 0);
                                              const qty = Number(item.quantity || 1);
                                              const itemNameLower = String(item.name || "").toLowerCase();
                                              const isTripItem = !itemNameLower.includes("unique") &&
                                                !itemNameLower.includes("down payment") &&
                                                !itemNameLower.includes("pelunasan") &&
                                                !itemNameLower.includes("biaya layanan");

                                              if (isGuarantee && displayPrice > 0 && isTripItem && pmt.amount > 0 && (displayPrice * qty) > pmt.amount) {
                                                displayPrice = Math.round(displayPrice * (1 - 0.10));
                                              }

                                              return (
                                                <div key={iIdx} className="flex justify-between text-[11px]">
                                                  <span className="text-gray-500">
                                                    {item.name} {qty > 1 ? `x${qty}` : ""}
                                                  </span>
                                                  <span className="font-medium text-gray-700">{formatRupiah(displayPrice)}</span>
                                                </div>
                                              );
                                            })}
                                          </div>
                                        )}

                                        {/* Initial additionals on pelunasan card */}
                                        {isPelunasanCard && initialAdditionals.length > 0 && (
                                          <div className="mt-2 pt-2 border-t border-dashed border-gray-200 space-y-1">
                                            <div className="text-[10px] font-semibold text-indigo-700 mb-1">Layanan Tambahan:</div>
                                            {initialAdditionals.map((add: any, aIdx: number) => {
                                              const addQty = Number(add.quantity || add.qty || 1);
                                              const addPrice = Number(add.price || 0);
                                              return (
                                                <div key={aIdx} className="flex justify-between text-[11px]">
                                                  <span className="text-gray-500">
                                                    {add.name || add.label} {addQty > 1 ? `x${addQty}` : ""}
                                                  </span>
                                                  <span className="font-medium text-gray-700">{formatRupiah(addPrice * addQty)}</span>
                                                </div>
                                              );
                                            })}
                                          </div>
                                        )}

                                        <div className="flex justify-between font-bold text-gray-900 pt-2 border-t border-gray-100 text-xs items-center">
                                          <span>Total Tagihan</span>
                                          <div className="flex items-center gap-2">
                                            <span className="text-primary-600 font-extrabold">{formatRupiah(pmt.amount)}</span>
                                            <button
                                              type="button"
                                              onClick={() => {
                                                const targetInv = pmt.paymentInvoices?.[pmt.paymentInvoices.length - 1]?.invoiceNumber || pmt.paymentInvoices?.[0]?.invoiceNumber || pmt.orderId;
                                                handleOpenInvoice(targetInv);
                                              }}
                                              className="p-1 rounded text-gray-400 hover:text-primary-600 hover:bg-primary-50 transition-colors cursor-pointer"
                                              title="Cetak Invoice Tagihan Ini"
                                            >
                                              <Printer size={14} />
                                            </button>
                                          </div>
                                        </div>

                                        {/* Payment action for non-pelunasan cards */}
                                        {!isPelunasanCard && !isPaid && hasActiveInvoice && pmtInvoiceUrl && (
                                          <div className="mt-3 pt-3 border-t border-primary-200/80 flex items-center justify-between bg-primary-50/50 p-2.5 rounded-xl">
                                            <div className="text-[11px] text-primary-900 font-medium">
                                              Invoice siap dibayar.
                                            </div>
                                            <a
                                              href={pmtInvoiceUrl}
                                              target="_blank"
                                              rel="noopener noreferrer"
                                              className="px-3.5 py-1.5 bg-green-600 hover:bg-green-700 text-white rounded-lg font-bold text-xs transition-colors flex items-center gap-1.5 shadow-sm"
                                            >
                                              <ExternalLink size={13} /> Bayar Sekarang
                                            </a>
                                          </div>
                                        )}

                                        {isPelunasanCard && !isPaid && (
                                          <div className="mt-3 pt-3 border-t border-yellow-200/80 flex flex-col sm:flex-row gap-2 items-center justify-between bg-yellow-50/50 p-2.5 rounded-xl">
                                            <div className="text-[11px] text-yellow-900 font-medium">
                                              {!isDpPaid
                                                ? "Bayar tagihan DP terlebih dahulu untuk membuka pembayaran pelunasan."
                                                : isPastDue
                                                  ? "Batas waktu pelunasan telah terlewati."
                                                  : hasActiveInvoice
                                                    ? "Invoice pelunasan siap dibayar."
                                                    : isExpired
                                                      ? "Invoice sebelumnya kadaluwarsa. Silakan buat invoice baru."
                                                      : "Metode pembayaran belum dipilih."}
                                            </div>
                                            {!isPastDue && isDpPaid && (
                                              <div className="flex items-center gap-2 w-full sm:w-auto shrink-0 justify-end">
                                                {hasActiveInvoice && pmtInvoiceUrl ? (
                                                  <a
                                                    href={pmtInvoiceUrl}
                                                    target="_blank"
                                                    rel="noopener noreferrer"
                                                    className="px-3.5 py-1.5 bg-green-600 hover:bg-green-700 text-white rounded-lg font-bold text-xs transition-colors flex items-center gap-1.5 shadow-sm"
                                                  >
                                                    <ExternalLink size={13} /> Bayar Sekarang
                                                  </a>
                                                ) : (
                                                  <button
                                                    type="button"
                                                    disabled={isGeneratingRepayment}
                                                    onClick={() => {
                                                      setRepaymentPaymentObj(pmt);
                                                      setIsPaymentMethodModalOpen(true);
                                                    }}
                                                    className="px-3.5 py-1.5 bg-primary-600 hover:bg-primary-700 text-white rounded-lg font-bold text-xs transition-colors flex items-center gap-1.5 shadow-sm disabled:opacity-50"
                                                  >
                                                    <CreditCard size={13} /> Pilih Metode Pembayaran
                                                  </button>
                                                )}
                                              </div>
                                            )}
                                          </div>
                                        )}
                                      </div>
                                    </div>
                                  )}
                                </div>
                              );
                            });
                          })()
                        ) : (
                          <div className="p-4 bg-gray-50 rounded-lg text-center text-xs text-gray-500">
                            Belum ada riwayat tagihan
                          </div>
                        )}
                      </div>
                    </div>
                  </>
                );
              })()}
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
                      <div className="flex items-center justify-between p-4 bg-primary-50 rounded-2xl border border-primary-100">
                        <span className="text-sm font-bold text-primary-900">Jumlah Peserta Tambahan</span>
                        <div className="flex items-center gap-3">
                          <button
                            disabled={newParticipantsCount <= 1}
                            onClick={() => updateNewParticipantCount(Math.max(1, newParticipantsCount - 1))}
                            className="w-10 h-10 rounded-xl border border-primary-200 bg-white flex items-center justify-center text-primary-600 hover:bg-primary-50 transition-colors disabled:cursor-not-allowed disabled:bg-gray-100/50 disabled:opacity-50"
                          >
                            -
                          </button>
                          <span className="text-lg font-bold text-primary-900 w-6 text-center">
                            {newParticipantsCount}
                          </span>
                          <button
                            disabled={remainingSlots === newParticipantsCount}
                            onClick={() =>
                              updateNewParticipantCount(Math.min(remainingSlots, newParticipantsCount + 1))
                            }
                            className="w-10 h-10 rounded-xl border border-primary-200 bg-white flex items-center justify-center text-primary-600 hover:bg-primary-50 transition-colors disabled:cursor-not-allowed disabled:bg-gray-100/50 disabled:opacity-50"
                          >
                            +
                          </button>
                        </div>
                      </div>

                      <div className="p-4 rounded-2xl bg-amber-50 border border-amber-200/80 flex items-start gap-3 text-amber-900">
                        <AlertTriangle className="w-5 h-5 text-amber-600 shrink-0 mt-0.5" />
                        <div className="text-xs space-y-1">
                          <p className="font-bold text-amber-900">Informasi Pengisian Biodata Peserta</p>
                          <p className="text-amber-800/90 leading-relaxed">
                            Anda cukup menentukan jumlah pax tambahan untuk melakukan pembayaran. Biodata lengkap peserta dapat disusulkan kapan saja sebelum keberangkatan melalui tombol <span className="font-semibold text-amber-950">"Edit Data Peserta"</span> pada detail booking ini.
                          </p>
                        </div>
                      </div>

                      {/* Payment Method Selection */}
                      <div className="mt-8 space-y-4">
                        <div className="flex items-center gap-2 border-b border-gray-100 pb-2">
                          <CreditCard size={18} className="text-primary-600" />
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
                                  className={`cursor-pointer w-full flex items-center justify-between p-3.5 rounded-2xl border transition-all text-left bg-transparent ${(options && isSelected) || (!options && selectedPaymentMethod === method.id)
                                    ? "border-primary-500 bg-primary-50/20 shadow-sm"
                                    : "border-gray-100 bg-white hover:border-primary-200"
                                    } ${isSubmitting || addSummaryLoading ? "opacity-50 cursor-not-allowed" : ""}`}
                                >
                                  <div className="flex items-center gap-3">
                                    {method.image ? (
                                      <img src={method.image} alt={method.name} className="w-10 h-10 object-contain" />
                                    ) : (
                                      <div
                                        className={`p-2 rounded-xl ${(options && isSelected) || (!options && selectedPaymentMethod === method.id)
                                          ? "bg-primary-600 text-white"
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
                                      className={`w-5 h-5 text-gray-400 transition-transform ${isSelected ? "rotate-90" : ""
                                        }`}
                                    />
                                  ) : (
                                    selectedPaymentMethod === method.id && (
                                      <div className="w-5 h-5 bg-primary-600 rounded-full flex items-center justify-center shrink-0">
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
                                        className={`cursor-pointer relative flex flex-col items-center gap-2 p-3 rounded-xl border transition-all bg-white ${selectedPaymentMethod === option.id
                                          ? "border-primary-500 bg-white shadow-sm scale-[1.02]"
                                          : "border-transparent bg-white hover:border-primary-200"
                                          } ${isSubmitting || addSummaryLoading ? "opacity-50 cursor-not-allowed" : ""}`}
                                      >
                                        <img src={option.image} alt={option.name} className="h-6 object-contain" />
                                        <span className="text-[10px] font-bold text-gray-700">{option.name}</span>
                                        {selectedPaymentMethod === option.id && (
                                          <div className="absolute top-1.5 right-1.5">
                                            <div className="w-4 h-4 bg-primary-600 rounded-full flex items-center justify-center">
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
                          <CreditCard size={18} className="text-primary-600" />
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
                            <span className="text-xl text-primary-600">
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
                            className="flex-[2] px-4 py-3.5 rounded-2xl bg-primary-600 text-white text-sm font-bold hover:bg-primary-700 shadow-lg shadow-primary-200 transition-all active:scale-95 disabled:bg-gray-200 disabled:shadow-none flex items-center justify-center gap-2"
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
                <Dialog.Panel className="w-full max-w-2xl transform rounded-3xl bg-white p-8 text-left align-middle shadow-2xl transition-all">
                  <div className="flex justify-between items-center mb-4">
                    <div>
                      <Dialog.Title as="h3" className="text-xl font-bold text-gray-900">
                        {editMode === "single"
                          ? `Edit Data Peserta #${selectedEditIndex + 1}`
                          : "Edit Data Semua Peserta"}
                      </Dialog.Title>
                      <p className="text-xs text-gray-500 mt-0.5">
                        {editMode === "single"
                          ? `Perbarui biodata untuk peserta #${selectedEditIndex + 1}`
                          : "Perbarui biodata seluruh peserta booking ini"}
                      </p>
                    </div>
                    <button
                      onClick={() => setIsEditModalOpen(false)}
                      className="p-2 hover:bg-gray-100 rounded-full transition-colors text-gray-400 cursor-pointer"
                    >
                      <X size={20} />
                    </button>
                  </div>

                  {/* Navigation Tabs for Global Mode */}
                  {editMode === "all" && editParticipants.length > 1 && (
                    <div className="flex items-center gap-2 overflow-x-auto pb-3 mb-5 border-b border-gray-100 custom-scrollbar">
                      {editParticipants.map((item, idx) => {
                        const itemIncomplete = checkParticipantIncomplete(item.original).isIncomplete;
                        const isSelected = selectedEditIndex === idx;
                        const hasError = editErrors[idx] && Object.keys(editErrors[idx]).length > 0;
                        return (
                          <button
                            key={idx}
                            type="button"
                            onClick={() => setSelectedEditIndex(idx)}
                            className={`px-3.5 py-2 rounded-xl text-xs font-bold whitespace-nowrap flex items-center gap-1.5 transition-all cursor-pointer ${
                              isSelected
                                ? "bg-primary-600 text-white shadow-sm shadow-primary-200"
                                : hasError
                                ? "bg-red-50 text-red-700 border border-red-200"
                                : "bg-gray-100 text-gray-600 hover:bg-gray-200"
                            }`}
                          >
                            <span>Peserta #{idx + 1}</span>
                            {itemIncomplete && (
                              <span className={`w-2 h-2 rounded-full ${isSelected ? "bg-amber-300" : "bg-amber-500 animate-pulse"}`} />
                            )}
                          </button>
                        );
                      })}
                    </div>
                  )}

                  <div className="space-y-6 max-h-[60vh] overflow-y-auto pr-2 custom-scrollbar">
                    {editParticipants.length === 0 || !editParticipants[selectedEditIndex] ? (
                      <p className="text-center text-sm text-gray-500 py-4">Tidak ada data peserta yang bisa diedit.</p>
                    ) : (() => {
                      const idx = selectedEditIndex;
                      const form = editParticipants[idx];
                      const errors = editErrors[idx] || {};
                      const pStatus = form.original?.paymentStatus?.toUpperCase() || "PENDING";
                      const isPaid = ["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(pStatus);

                      return (
                        <div className="p-6 rounded-2xl border border-gray-100 bg-gray-50/50 space-y-4">
                          <h4 className="text-sm font-bold text-gray-800 border-b border-gray-200/60 pb-2 flex items-center justify-between">
                            <span>
                              Peserta #{idx + 1}: {form.name || `Peserta ${idx + 1}`}
                            </span>
                            <span className={`text-[10px] px-2 py-0.5 rounded-full font-bold uppercase ${
                              isPaid ? "bg-green-100 text-green-700" : "bg-yellow-100 text-yellow-700"
                            }`}>
                              {isPaid ? "Terbayar" : "Pending"}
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
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${errors.name
                                  ? "border-red-500 focus:ring-red-50"
                                  : "border-gray-200 focus:border-primary-500 focus:ring-primary-50"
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
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${errors.noKtp
                                  ? "border-red-500 focus:ring-red-50"
                                  : "border-gray-200 focus:border-primary-500 focus:ring-primary-50"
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
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${errors.email
                                  ? "border-red-500 focus:ring-red-50"
                                  : "border-gray-200 focus:border-primary-500 focus:ring-primary-50"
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
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${errors.phone
                                  ? "border-red-500 focus:ring-red-50"
                                  : "border-gray-200 focus:border-primary-500 focus:ring-primary-50"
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
                                className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm bg-white ${errors.gender
                                  ? "border-red-500 focus:ring-red-50"
                                  : "border-gray-200 focus:border-primary-500 focus:ring-primary-50"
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
                                    className={`w-full px-4 py-3 rounded-xl border focus:ring-4 transition-all outline-none text-sm flex items-center justify-between bg-white ${errors.dateOfBirth
                                      ? "border-red-500 focus:ring-red-50"
                                      : "border-gray-200 focus:border-primary-500 focus:ring-primary-50"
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
                                className="w-full px-4 py-3 rounded-xl border border-gray-200 focus:border-primary-500 focus:ring-4 focus:ring-primary-50 transition-all outline-none text-sm bg-white"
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
                    })()}

                    <div className="flex gap-3 pt-6 mt-6 border-t border-gray-100">
                      <button
                        type="button"
                        disabled={isEditing}
                        className="flex-1 px-6 py-3.5 rounded-2xl border border-gray-200 text-gray-600 font-bold hover:bg-gray-50 transition-all disabled:opacity-50 text-sm cursor-pointer"
                        onClick={() => setIsEditModalOpen(false)}
                      >
                        Batal
                      </button>
                      <button
                        type="button"
                        disabled={isEditing}
                        className="flex-[2] px-6 py-3.5 rounded-2xl bg-primary-600 text-white font-bold hover:bg-primary-700 shadow-lg shadow-primary-200 transition-all active:scale-95 disabled:bg-gray-200 disabled:shadow-none flex items-center justify-center gap-2 text-sm cursor-pointer"
                        onClick={handleEditParticipantSubmit}
                      >
                        {isEditing ? (
                          <>
                            <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                            Menyimpan...
                          </>
                        ) : editMode === "single" ? (
                          `Simpan Peserta #${selectedEditIndex + 1}`
                        ) : (
                          "Simpan Semua Perubahan"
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
                      <Clock className="text-primary-600" size={20} />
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
                            const strVal = String(mpId).trim();
                            if (!strVal || strVal === "-") return "-";
                            if (isNaN(Number(strVal))) return strVal;

                            const allDmps = (tripData?.destinations || []).flatMap((d: any) => d.destinationMeetingPoints || []);
                            const mp = allDmps.find(
                              (item: any) =>
                                String(item.id) === strVal ||
                                String(item.destinationMeetingPointId) === strVal ||
                                String(item.meetingPointId) === strVal ||
                                String(item.meetingPoint?.id) === strVal
                            );
                            if (mp) {
                              const loc = mp.meetingPoint?.location || mp.location || "";
                              const time = mp.time ? ` (${mp.time})` : "";
                              if (loc) return `${loc}${time}`;
                            }
                            return strVal;
                          };

                          const isExpired = ["EXPIRED", "FAILED"].includes(log.paymentStatus?.toUpperCase());

                          if (!isAdd) {
                            const hasValidChanges = Object.entries(log.changes || {}).some(([field, diff]: any) => {
                              if (field === "noKtp") {
                                const isOldDummy = !diff?.old || diff.old === "-" || String(diff.old).startsWith("ktp-agent-") || String(diff.old).startsWith("EMPTY-");
                                const isNewDummy = !diff?.new || diff.new === "-" || String(diff.new).startsWith("ktp-agent-") || String(diff.new).startsWith("EMPTY-");
                                if (isOldDummy && isNewDummy) return false;
                              }
                              return true;
                            });
                            if (!hasValidChanges) return null;
                          }

                          return (
                            <div key={log.id} className="relative pl-6">
                              {/* Timeline icon */}
                              <div
                                className={`absolute -left-[11px] top-1 w-5 h-5 rounded-full flex items-center justify-center border-2 border-white text-white ${isExpired ? "bg-gray-300" : isAdd ? "bg-green-500" : "bg-primary-500"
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
                                      className={`text-[9px] font-extrabold px-1.5 py-0.5 rounded uppercase tracking-wide ${["PAID", "SETTLED", "SUCCESS", "COMPLETED"].includes(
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
                                  className={`mt-2 rounded-xl p-3.5 border text-xs ${isExpired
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
                                            isExpired ? "text-gray-400 line-through" : "text-primary-900 font-semibold"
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
                                            isExpired ? "text-gray-400 line-through" : "text-primary-900 font-semibold"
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

                                          if (field === "noKtp") {
                                            const isOldDummy = !oldValue || oldValue === "-" || String(oldValue).startsWith("ktp-agent-") || String(oldValue).startsWith("EMPTY-");
                                            const isNewDummy = !newValue || newValue === "-" || String(newValue).startsWith("ktp-agent-") || String(newValue).startsWith("EMPTY-");
                                            if (isOldDummy && isNewDummy) return null;
                                          }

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

      {isInvoiceHistoryModalOpen && (
        <InvoiceHistoryModal
          setIsInvoiceHistoryModalOpen={setIsInvoiceHistoryModalOpen}
          allInvoices={allInvoices}
          id={id || ""}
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

  const selectedItems = additionalQuantities.filter((q) => q.quantity > 0);
  const QRIS_MAX_AMOUNT = 10_000_000;
  const isQrisDisabled = additionalTotalPrice >= QRIS_MAX_AMOUNT;

  return (
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-[9999] p-4">
      <div className="bg-white rounded-3xl shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-hidden flex flex-col animate-in fade-in zoom-in duration-200">
        {/* Header */}
        <div className="px-6 py-5 border-b border-gray-100 flex items-center justify-between bg-primary-50/50">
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
              <span className="text-primary-600">{formatRupiah(additionalTotalPrice)}</span>
            </div>
          </div>

          {/* Payment Methods */}
          <div>
            <h3 className="font-bold text-gray-800 text-sm flex items-center gap-2 mb-3">
              <CreditCard className="w-4 h-4 text-primary-500" /> Pilih Metode Pembayaran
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
                        : `cursor-pointer ${(hasSub && isExpanded) || (!hasSub && selectedPayment === method.id)
                          ? "border-primary-500 ring-2 ring-primary-50"
                          : "border-gray-200 hover:border-primary-200"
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
                          <div className="w-5 h-5 bg-primary-500 rounded-full flex items-center justify-center shrink-0">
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
                            className={`relative flex flex-col items-center gap-1.5 p-3 rounded-xl border transition-all bg-white cursor-pointer ${selectedPayment === option.id
                              ? "border-primary-500 shadow-sm"
                              : "border-transparent hover:border-gray-200"
                              }`}
                          >
                            <img src={option.image} alt={option.name} className="w-8 h-8 object-contain" />
                            <span className="text-[10px] font-bold text-gray-600 uppercase tracking-wider">
                              {option.name}
                            </span>
                            {selectedPayment === option.id && (
                              <div className="absolute top-1.5 right-1.5">
                                <div className="w-4 h-4 bg-primary-500 rounded-full flex items-center justify-center">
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
            <p className="text-lg font-black text-primary-600">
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
              className="px-6 py-2.5 bg-primary-600 text-white font-bold rounded-xl hover:bg-primary-700 disabled:opacity-50 disabled:cursor-not-allowed transition-all text-sm cursor-pointer border-0 shadow-md shadow-primary-100 flex items-center gap-1.5 active:scale-95"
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
