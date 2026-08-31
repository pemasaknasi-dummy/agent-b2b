import React from "react";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import { useAuth } from "../../context/AuthContext";
import { useAgentById } from "../../services/agent/use-agent-profile";
import {
  Building2,
  User,
  Crown,
  Mail,
  Phone,
  MapPin,
  Percent,
  Calendar,
  MessageCircle,
  HelpCircle,
  ShieldCheck,
} from "lucide-react";

export default function AgentProfile() {
  const { user } = useAuth();
  const agentId = user?.agent?.id;

  const { data: agentData, isLoading } = useAgentById(agentId);

  // Fallback to auth context agent info if backend query hasn't loaded or agent is from context
  const agent = agentData || user?.agent;

  const formatDate = (dateStr?: string | null) => {
    if (!dateStr) return "-";
    try {
      const d = new Date(dateStr);
      if (isNaN(d.getTime())) return dateStr;
      return d.toLocaleDateString("id-ID", {
        day: "numeric",
        month: "long",
        year: "numeric",
      });
    } catch {
      return dateStr;
    }
  };

  const commissionRate =
    agent?.commissionPercentage ?? agent?.commisionPercentage ?? 0;

  const waNumber = "6281252855032";
  const waMessage = encodeURIComponent(
    "Halo Partnership Agent, saya ingin mengubah data profil agent saya."
  );
  const waLink = `https://wa.me/${waNumber}?text=${waMessage}`;

  return (
    <>
      <PageMeta
        title="Profil Agent - Travel Buddies"
        description="Detail informasi profil agent Travel Buddies"
      />
      <PageBreadcrumb pageTitle="Profil Agent" />

      <div className="mt-6 space-y-6 w-full">
        {/* Profile Banner Card */}
        <div className="bg-gradient-to-r from-primary-600 via-primary-700 to-indigo-800 rounded-2xl p-6 sm:p-8 text-white shadow-md relative overflow-hidden">
          <div className="absolute -right-8 -bottom-8 opacity-10">
            <Building2 className="w-56 h-56 text-white" />
          </div>
          <div className="relative z-10 flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
            <div className="space-y-1.5">
              <div className="flex items-center gap-2">
                <span className="inline-flex items-center gap-1 px-3 py-1 rounded-full text-xs font-semibold bg-white/20 text-white backdrop-blur-md">
                  <ShieldCheck className="w-3.5 h-3.5" /> Agent Resmi
                </span>
              </div>
              <h1 className="text-2xl sm:text-3xl font-extrabold tracking-tight">
                {agent?.name || "Nama Agent"}
              </h1>
              <p className="text-primary-100 text-sm flex items-center gap-2">
                <Mail className="w-4 h-4 opacity-80" /> {agent?.email || "-"}
              </p>
            </div>

            <div className="flex items-center gap-4 bg-white/10 backdrop-blur-md border border-white/20 rounded-2xl px-6 py-3.5 self-stretch md:self-auto justify-between md:justify-end">
              <div>
                <span className="text-xs text-primary-100 uppercase tracking-wider font-medium block">
                  Rate Komisi Agent
                </span>
                <span className="text-2xl font-black text-white">
                  {commissionRate}%
                </span>
              </div>
              <div className="w-10 h-10 rounded-xl bg-white/20 flex items-center justify-center">
                <Percent className="w-5 h-5 text-white" />
              </div>
            </div>
          </div>
        </div>

        {/* Read-Only Form Section */}
        <div className="bg-white rounded-2xl border border-gray-200 shadow-sm p-6 sm:p-8">
          <div className="border-b border-gray-100 pb-4 mb-6 flex items-center justify-between">
            <div>
              <h2 className="text-base font-bold text-gray-900">
                Informasi Detail Agent
              </h2>
              <p className="text-xs text-gray-500 mt-0.5">
                Seluruh data bersifat read-only. Silakan hubungi Partnership Agent jika terdapat perubahan data.
              </p>
            </div>
            <span className="text-xs font-semibold px-3 py-1 bg-gray-100 text-gray-600 rounded-full">
              Read-Only
            </span>
          </div>

          {isLoading ? (
            <div className="py-12 flex justify-center items-center">
              <div className="h-8 w-8 animate-spin rounded-full border-4 border-gray-300 border-t-primary-600"></div>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
              {/* Nama Agent */}
              <div className="lg:col-span-2">
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <Building2 className="w-3.5 h-3.5 text-primary-600" />
                  Nama Agent
                </label>
                <input
                  type="text"
                  readOnly
                  disabled
                  value={agent?.name || "-"}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Rate Komisi Agent */}
              <div>
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <Percent className="w-3.5 h-3.5 text-primary-600" />
                  Informasi Rate Agent
                </label>
                <input
                  type="text"
                  readOnly
                  disabled
                  value={`${commissionRate}%`}
                  className="w-full px-4 py-2.5 bg-primary-50/70 border border-primary-100 rounded-xl text-primary-900 font-bold text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Nama PIC */}
              <div>
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <User className="w-3.5 h-3.5 text-primary-600" />
                  Nama PIC
                </label>
                <input
                  type="text"
                  readOnly
                  disabled
                  value={(agent as any)?.picName || "-"}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Nama Pemilik */}
              <div>
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <Crown className="w-3.5 h-3.5 text-primary-600" />
                  Nama Pemilik
                </label>
                <input
                  type="text"
                  readOnly
                  disabled
                  value={(agent as any)?.ownerName || "-"}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Email Agent */}
              <div>
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <Mail className="w-3.5 h-3.5 text-primary-600" />
                  Email Agent
                </label>
                <input
                  type="email"
                  readOnly
                  disabled
                  value={agent?.email || "-"}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Nomor Handphone Agent */}
              <div>
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <Phone className="w-3.5 h-3.5 text-primary-600" />
                  Nomor Handphone Agent
                </label>
                <input
                  type="text"
                  readOnly
                  disabled
                  value={(agent as any)?.picPhone || "-"}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Tanggal Bergabung */}
              <div className="lg:col-span-2">
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <Calendar className="w-3.5 h-3.5 text-primary-600" />
                  Tanggal Bergabung
                </label>
                <input
                  type="text"
                  readOnly
                  disabled
                  value={formatDate((agent as any)?.createdAt)}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80"
                />
              </div>

              {/* Alamat Agent */}
              <div className="md:col-span-2 lg:col-span-3">
                <label className="block text-xs font-semibold text-gray-600 uppercase tracking-wider mb-2 flex items-center gap-1.5">
                  <MapPin className="w-3.5 h-3.5 text-primary-600" />
                  Alamat Agent
                </label>
                <textarea
                  readOnly
                  disabled
                  rows={2}
                  value={(agent as any)?.address || "-"}
                  className="w-full px-4 py-2.5 bg-gray-50 border border-gray-200 rounded-xl text-gray-800 font-medium text-sm focus:outline-none cursor-not-allowed select-all read-only:bg-gray-200/50 read-only:opacity-80 resize-none"
                />
              </div>
            </div>
          )}
        </div>

        {/* Contact Partnership Banner */}
        <div className="bg-emerald-50 border border-emerald-200 rounded-2xl p-6 sm:p-7 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-5 shadow-sm">
          <div className="flex items-start gap-4">
            <div className="p-3 bg-emerald-500/10 text-emerald-600 rounded-xl shrink-0 mt-0.5">
              <HelpCircle className="w-6 h-6" />
            </div>
            <div>
              <h3 className="text-base font-bold text-gray-900">
                Hubungi Partnership Agent
              </h3>
              <p className="text-sm text-gray-600 mt-1 leading-relaxed">
                Apabila Anda perlu memperbarui atau mengubah informasi data agen, silakan hubungi tim Partnership Agent kami melalui WhatsApp.
              </p>
            </div>
          </div>
          <a
            href={waLink}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center justify-center gap-2.5 px-6 py-3 bg-emerald-600 hover:bg-emerald-700 text-white font-semibold text-sm rounded-xl transition-all duration-200 shadow-md hover:shadow-lg shrink-0 w-full sm:w-auto"
          >
            <MessageCircle className="w-5 h-5 fill-white text-emerald-600" />
            Hubungi Partnership Agent
          </a>
        </div>
      </div>
    </>
  );
}
