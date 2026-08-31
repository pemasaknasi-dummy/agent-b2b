import { useParams, useNavigate } from "react-router";
import { ArrowLeft, CalendarIcon } from "lucide-react";
import Button from "../../components/ui/button/Button";
import { usePromoById } from "../../services/promos/use-promo-detail";
import dayjs from "dayjs";
import { useState, useRef, useEffect } from "react";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useDeletePromoById } from "../../services/promos/use-promo-delete";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import toast from "react-hot-toast";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";

import { PromoUsagePerTrip } from "./type";
import { DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";
import { format } from "date-fns";

// Helper Component for DatePicker
const DatePicker = ({ date, onSelect }: { date?: Date, onSelect: (date?: Date) => void }) => {
    const [open, setOpen] = useState(false);
    const ref = useRef<HTMLDivElement>(null);
  
    // Close calendar when clicking outside
    useEffect(() => {
      const handleClickOutside = (event: MouseEvent) => {
        if (ref.current && !ref.current.contains(event.target as Node)) {
          setOpen(false);
        }
      };
      document.addEventListener("mousedown", handleClickOutside);
      return () => document.removeEventListener("mousedown", handleClickOutside);
    }, []);
  
    return (
      <div className="flex flex-col gap-1 w-full relative" ref={ref}>
        <div 
            className="flex items-center gap-2 w-full bg-white border border-gray-300 rounded-md px-3 py-2 cursor-pointer hover:border-blue-500 transition-colors"
            onClick={() => setOpen(!open)}
        >
            <CalendarIcon className="w-4 h-4 text-gray-500" />
            <span className={`text-sm ${date ? 'text-gray-900' : 'text-gray-400'}`}>
                {date ? format(date, "dd/MM/yyyy") : "Pilih Tanggal"}
            </span>
        </div>
  
        {open && (
          <div className="absolute z-10 mt-1 bg-white shadow-xl rounded-lg p-2 border border-gray-100">
            <DayPicker
              mode="single"
              selected={date}
              onSelect={(d) => {
                  onSelect(d);
                  setOpen(false);
              }}
              captionLayout="dropdown"
            />
          </div>
        )}
      </div>
    );
  };

export default function DetailPromo() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();

  const [activeTab, setActiveTab] = useState("Monitoring");
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState(false);
  const [isDeleting, setIsDeleting] = useState(false);
  // Default to today or empty? Let's default to today as per common dashboard behavior
  const [selectedDate, setSelectedDate] = useState<string>(dayjs().format("YYYY-MM-DD"));

  const { data: promo, isLoading } = usePromoById(Number(id), { date: selectedDate });
  const { mutate: deletePromoById } = useDeletePromoById();

  const canEdit = permissions?.includes("promo.update");
  const canDelete = permissions?.includes("promo.delete");

  if (isLoading) {
    return <div className="p-8">Loading...</div>;
  }

  if (!promo) {
    return <div className="p-8">Promo not found</div>;
  }

  const handleDelete = () => {
    if (!id) return;
    setIsDeleting(true);
    deletePromoById(Number(id), {
      onSuccess: () => {
        setIsDeleting(false);
        setIsOpenDeleteModal(false);
        navigate("/promo");
      },
      onError: () => {
        setIsDeleting(false);
      },
    });
  };

  const handlePausePromo = async () => {
    try {
        const newStatus = promo.statusPublish === "published" ? "draft" : "published";
        const url = `${API_URL}/promos/${id}`;
        const res = await fetch(url, {
            method: "PUT",
            headers: {
                "Content-Type": "application/json",
                Authorization: `Bearer ${getSession()}`,
            },
            body: JSON.stringify({
                statusPublish: newStatus
            })
        });

        if (res.ok) {
            toast.success(`Promo ${newStatus === 'published' ? 'diaktifkan' : 'dijeda'}`);
            window.location.reload(); 
        } else {
            toast.error("Gagal mengubah status promo");
        }
    } catch (error) {
        console.error("Error pausing promo", error);
        toast.error("Terjadi kesalahan");
    }
  };

  return (
    <div className="p-6 space-y-6 bg-gray-50 min-h-screen">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-4">
          <button 
            onClick={() => navigate("/promo")}
            className="p-2 hover:bg-gray-200 rounded-full transition-colors"
          >
            <ArrowLeft className="w-6 h-6" />
          </button>
        </div>
        <div className="flex gap-3">
          {canEdit && (
            <Button
              variant="outline-blue"
              className="bg-white"
              onClick={handlePausePromo}
            >
              {promo.statusPublish === "published" ? "Pause Promo" : "Aktifkan Promo"}
            </Button>
          )}
          {canDelete && (
            <Button 
                variant="outline" 
                className="text-red-500 border-red-500 hover:bg-red-50"
                onClick={() => setIsOpenDeleteModal(true)}
            >
              Hapus Promo
            </Button>
          )}
        </div>
      </div>

      <div className="space-y-6">
          {/* Promo Name Card */}
          <div className="bg-white p-6 rounded-xl border border-gray-100 shadow-sm">
             <p className="text-sm text-gray-500 mb-1">Promo Code</p>
             <h2 className="text-xl font-bold text-gray-900">{promo.name}</h2>
          </div>

          {/* Date Picker Card */}
          <div className="bg-white p-6 rounded-xl border border-gray-100 shadow-sm relative">
             <p className="text-sm text-gray-900 font-medium mb-2">Tanggal Trip <span className="text-red-500">*</span></p>
             <DatePicker 
                date={selectedDate ? new Date(selectedDate) : undefined}
                onSelect={(date) => setSelectedDate(date ? dayjs(date).format("YYYY-MM-DD") : "")}
             />
          </div>

          {/* Usage per Destination */}
          <div className="bg-white rounded-xl border border-gray-100 shadow-sm overflow-hidden">
            <div className="p-4 border-b border-gray-100">
              <h3 className="font-semibold text-gray-900">
                 Destinasi yang menggunakan promo ini pada {selectedDate ? dayjs(selectedDate).format('DD MMMM YYYY') : '-'}
              </h3>
            </div>
            <div className="divide-y divide-gray-100">
              {promo.usagePerTrip?.map((usage) => (
                <UsageDetailItem key={usage.tripId} usage={usage} />
              ))}
              
              {(!promo.usagePerTrip || promo.usagePerTrip.length === 0) && (
                <div className="p-8 text-center text-gray-500">
                    Belum ada data penggunaan untuk tanggal ini
                </div>
              )}
            </div>
          </div>
      </div>

      <DeleteModal
        isOpen={isOpenDeleteModal}
        handleCloseModal={() => setIsOpenDeleteModal(false)}
        handleSubmitDelete={handleDelete}
        isDeleting={isDeleting}
      />
    </div>
  );
}

function UsageDetailItem({ usage }: { usage: PromoUsagePerTrip }) {
  const [isExpanded, setIsExpanded] = useState(false); // Default open as per design usually
  
  const tripQuota = usage.quotaMaximum ?? 0;
  const percentage = tripQuota ? Math.min((usage.bookingCount / tripQuota) * 100, 100) : 0;

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', minimumFractionDigits: 0 }).format(val);
  }

  return (
    <div className="flex flex-col border-b border-gray-100 last:border-0">
        {/* Header Row */}
        <div 
            className="p-4 flex items-center justify-between hover:bg-gray-50 transition-colors cursor-pointer"
            onClick={() => setIsExpanded(!isExpanded)}
        >
            <div className="flex-1 min-w-0 flex items-center gap-2">
                <div className={`transform transition-transform ${isExpanded ? 'rotate-180' : ''}`}>
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <path d="M6 9L12 15L18 9" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                    </svg>
                </div>
                <p className="text-base font-medium text-gray-900 truncate">
                    {usage.tripTitle}
                </p>
            </div>
        
            <div className="flex items-center gap-4 w-1/3 justify-end">
                <span className="text-xs text-gray-500 whitespace-nowrap">
                   {usage.bookingCount} / {tripQuota || "∞"} digunakan
                </span>
                <div className="w-24 bg-gray-200 rounded-full h-2">
                    <div 
                        className="bg-blue-600 h-2 rounded-full" 
                        style={{ width: `${percentage}%` }}
                    ></div>
                </div>
            </div>
        </div>

        {/* Expanded Content: Breakdown */}
        {isExpanded && (
            <div className="bg-gray-50 px-8 py-6 border-t border-gray-100">
                 <div className="grid grid-cols-4 gap-8">
                     <div>
                        <p className="text-xs text-gray-500 mb-1">Android</p>
                        <p className="text-lg font-medium text-gray-900">{usage.androidCount || 0}</p>
                     </div>
                     <div>
                        <p className="text-xs text-gray-500 mb-1">iOS</p>
                        <p className="text-lg font-medium text-gray-900">{usage.iosCount || 0}</p>
                     </div>
                 </div>
            </div>
        )}
    </div>
  );
}
