import { User, Phone, MapPin, Users, Calendar, FileText, Mail, Activity, CalendarPlus, IdCard, Clock9 } from "lucide-react";
import { useParams } from "react-router";
import dayjs from "dayjs";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageTitle from "../../components/common/PageTitle";
import { usePerdinById } from "../../services/perdin/use-perdin-detail";

export default function DetailPerdin() {
  const { id } = useParams();
  const { data: perdinData, isLoading } = usePerdinById(Number(id));

  // @ts-ignore
  const StatCard = ({ icon: Icon, label, value, bgColor, textColor }) => (
    <div className={`${bgColor} rounded-xl p-6 shadow-sm border border-gray-200/50`}>
      <div className="flex items-center justify-between mb-3">
        <div className={`p-2 bg-white/90 rounded-lg`}>
          <Icon className={`w-5 h-5 ${textColor}`} />
        </div>
        <Activity className={`w-4 h-4 ${textColor} opacity-40`} />
      </div>
      <p className="text-sm font-medium text-gray-600 mb-1">{label}</p>
      <p className={`text-2xl font-bold ${textColor}`}>{value}</p>
    </div>
  );

  // @ts-ignore
  const DetailRow = ({ icon: Icon, label, value }) => (
    <div className="flex items-start gap-4 p-4 hover:bg-gray-50 rounded-lg transition-colors">
      <div className="p-2 bg-gray-100 rounded-lg mt-1">
        <Icon className="w-5 h-5 text-gray-600" />
      </div>
      <div className="flex-1 min-w-0">
        <p className="text-sm font-medium text-gray-500 mb-0.5">{label}</p>
        <p className="text-base font-semibold text-gray-900 break-words">{value}</p>
      </div>
    </div>
  );

  return (
    <>
      <PageBreadcrumb pageTitle="Detail Leads Private" showTitle={false} />
      <section className="bg-gray-50 p-6">
        <PageTitle hasBack pageTitle="Detail Leads Private" />

        <div className="mx-auto">
          {isLoading ? (
            <div className="flex items-center justify-center min-h-[400px]">
              <div className="text-center">
                <div className="w-16 h-16 border-4 border-blue-600 border-t-transparent rounded-full animate-spin mb-4 mx-auto"></div>
                <h1 className="text-xl font-semibold text-gray-700">Memuat data ....</h1>
              </div>
            </div>
          ) : !perdinData ? (
            <div className="flex items-center justify-center min-h-[400px]">
              <div className="text-center bg-white rounded-xl p-12 shadow-sm">
                <FileText className="w-16 h-16 text-gray-300 mx-auto mb-4" />
                <h1 className="text-xl font-semibold text-gray-700">Data tidak ditemukan</h1>
              </div>
            </div>
          ) : (
            <div className="space-y-6">
              {/* Main Content */}
              <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
                {/* Left Column - Contact Info */}
                <div className="col-span-12 lg:col-span-6 space-y-6">
                  <div className="bg-white rounded-xl shadow-sm border border-gray-300">
                    <div className="border-b border-gray-300 px-6 py-4">
                      <h3 className="text-lg font-bold text-gray-900 flex items-center gap-2">
                        <IdCard className="w-5 h-5 text-blue-600" />
                        Informasi Kontak
                      </h3>
                    </div>
                    <div className="p-2">
                      <DetailRow icon={User} label="Nama Lengkap" value={perdinData.name} />
                      <DetailRow icon={Phone} label="Nomor Handphone" value={perdinData.phone} />
                      <DetailRow icon={Mail} label="Email" value={perdinData?.email ?? "-"} />
                      <DetailRow icon={CalendarPlus} label="Tanggal Dibuat" value={dayjs(perdinData.createdAt).format("DD MMMM YYYY")} />
                    </div>
                  </div>
                </div>

                {/* Right Column - Trip Info */}
                <div className="col-span-12 lg:col-span-6 space-y-6">
                  <div className="bg-white rounded-xl shadow-sm border border-gray-300">
                    <div className="border-b border-gray-300 px-6 py-4">
                      <h3 className="text-lg font-bold text-gray-900 flex items-center gap-2">
                        <MapPin className="w-5 h-5 text-purple-600" />
                        Detail Perjalanan
                      </h3>
                    </div>
                    <div className="p-2">
                      <DetailRow icon={MapPin} label="Destinasi" value={perdinData.destination} />
                      <DetailRow icon={Users} label="Jumlah Peserta" value={`${perdinData.totalParticipant ? perdinData.totalParticipant : "-"}`} />
                      <DetailRow icon={Clock9} label="Durasi Trip" value={`${perdinData.days ? perdinData.days + " Hari" : "-"}`} />
                      <DetailRow icon={Calendar} label="Tanggal Keberangkatan" value={dayjs(perdinData.departDate).format("DD MMMM YYYY")} />
                    </div>
                  </div>
                </div>

                {/* Notes */}
                <div className="bg-white col-span-12 rounded-xl shadow-sm border border-gray-300">
                  <div className="border-b border-gray-300 px-6 py-4">
                    <h3 className="text-lg font-bold text-gray-900 flex items-center gap-2">
                      <FileText className="w-5 h-5 text-yellow-600" />
                      Catatan
                    </h3>
                  </div>
                  <div className="p-6">
                    <div className="bg-yellow-50 border-l-4 border-yellow-400 rounded-r-lg p-4">
                      <p className="text-gray-800 leading-relaxed break-words">{perdinData.note ?? "-"}</p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>
      </section>
    </>
  );
}
