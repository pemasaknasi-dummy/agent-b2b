import { Mail } from "lucide-react";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import { useNotificationList } from "../../services/notifications/use-notification-list";
import "dayjs/locale/id";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";
import { useNavigate, useSearchParams } from "react-router";
import { Notification } from "./type";
import { formatTimeAgo } from "../../utils/time-diff";

export default function ListNotification() {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();

  const page = Number(searchParams.get("page")) || 1;
  const pageSize = Number(searchParams.get("pageSize")) || 10;
  const { data, isLoading } = useNotificationList({
    page,
    pageSize,
  });

  const handleDetail = async (row: Notification) => {
    try {
      if (!row.isRead) {
        const url = `${API_URL}/notifications/${row.id}/read`;
        await fetch(url, {
          method: "PATCH",
          headers: {
            Accept: "application/json",
            "Content-Type": "application/json",
            Authorization: `Bearer ${getSession()}`,
          },
        });
      }

      switch (row.type) {
        case "LEADS_CREATED":
          navigate(`/leads-private/${row.referenceId}`);
          break;
        case "PAYMENT_PAID":
          navigate(`/departure/${row.tripDateId}`);
          break;
        case "REMINDER_DEPART_STATUS":
          navigate(`/departure/${row.referenceId}`);
          break;
        case "TRIP_DATE_CANCELLED":
          navigate(`/departure/${row.referenceId}`);
          break;
        case "REMINDER_DOCUMENTATION_LINK":
          navigate(`/departure/${row.referenceId}`);
          break;
        case "TRIP_DATE_FULL":
          navigate(`/departure/${row.referenceId}`);
          break;
        case "BOOKING_PARTICIPANT_UPDATED":
          navigate(`/departure/${row.referenceId}`);
          break;
        default:
          return;
      }
    } catch (error) {
      console.error("Error read notification: ", error);
    }
  };

  return (
    <>
      <PageMeta title="Notifikasi - Travel Buddies Admin Panel" description="Manage our notification here" />
      <PageBreadcrumb pageTitle="Notifikasi" />

      <div className="bg-white border-t border-gray-300 pb-5">
        {/* Loading State */}
        {isLoading ? (
          <h1 className="text-center mt-5 text-base sm:text-xl font-semibold">Memuat data ....</h1>
        ) : data.items.length === 0 ? (
          <h1 className="text-center mt-5 text-base sm:text-xl font-semibold">Belum ada Notifikasi</h1>
        ) : (
          /* Notification Items */
          data.items.map((item: Notification) => {
            return (
              <div
                key={item.id}
                className={`
              p-4 sm:p-5 m-3 sm:m-5 rounded-lg flex flex-col sm:flex-row 
              items-start sm:items-center justify-between gap-4 sm:gap-0
              ${item?.isRead ? "ring-2 ring-gray-300/50 bg-white" : "bg-blue-100/50"}
            `}
              >
                {/* Left Section - Icon and Details */}
                <div className="flex items-start gap-3 sm:gap-x-5 w-full sm:w-auto">
                  {/* Icon Mail with Badge */}
                  <div className="relative p-2 sm:p-3 rounded-full bg-blue-200/50 flex-shrink-0">
                    <Mail color="blue" size={20} className="sm:w-6 sm:h-6" />
                    {!item?.isRead && <span className="absolute size-2.5 sm:size-3 top-0 right-0 rounded-full bg-red-500"></span>}
                  </div>

                  {/* Detail Text */}
                  <div className="flex-1 sm:mr-10">
                    <h3 className="font-bold text-blue-500 text-sm sm:text-base">{item?.title}</h3>
                    <p className="text-xs sm:text-[14px] text-justify break-words">{item?.message}</p>
                  </div>
                </div>

                {/* Right Section - Time and Button */}
                <div className="flex flex-row sm:flex-col items-center justify-between sm:items-end w-full sm:w-auto gap-3 sm:gap-y-3">
                  <p className="font-semibold text-xs sm:text-sm">{formatTimeAgo(item.createdAt)}</p>
                  <button
                    onClick={() => handleDetail(item)}
                    className="ring-1 ring-blue-500 text-blue-500 px-4 sm:px-5 py-1.5 sm:py-1 rounded-3xl 
                         hover:bg-blue-500 shadow-lg hover:text-white transition-colors duration-300 
                         text-xs sm:text-sm whitespace-nowrap"
                  >
                    Lihat Detail
                  </button>
                </div>
              </div>
            );
          })
        )}

        {/* Pagination Section */}
        <div className="flex flex-col sm:flex-row items-center justify-between px-4 sm:px-10 gap-4 sm:gap-0 mt-6">
          {/* Empty div for spacing on desktop */}
          <div className="hidden sm:block"></div>

          {/* Pagination Controls */}
          <div className="flex justify-center gap-2 sm:gap-3 order-2 sm:order-1">
            <button
              disabled={page === 1}
              onClick={() =>
                setSearchParams({
                  page: String(page - 1),
                  pageSize: String(pageSize),
                })
              }
              className="px-3 sm:px-4 py-1.5 sm:py-2 text-sm sm:text-base border border-gray-300 
                   hover:border-gray-600 rounded-lg disabled:cursor-not-allowed 
                   disabled:opacity-50 transition-colors"
            >
              Prev
            </button>

            <span className="px-3 sm:px-4 py-1.5 sm:py-2 text-sm sm:text-base font-semibold">
              Page {page} / {data.pageCount}
            </span>

            <button
              disabled={page === data.pageCount}
              onClick={() =>
                setSearchParams({
                  page: String(page + 1),
                  pageSize: String(pageSize),
                })
              }
              className="px-3 sm:px-4 py-1.5 sm:py-2 text-sm sm:text-base border border-gray-300 
                   hover:border-gray-600 rounded-lg disabled:cursor-not-allowed 
                   disabled:opacity-50 transition-colors"
            >
              Next
            </button>
          </div>

          {/* Page Size Selector */}
          <div className="flex items-center gap-x-2 order-1 sm:order-2 w-full sm:w-auto justify-center sm:justify-end">
            <p className="text-xs sm:text-sm whitespace-nowrap">Rows per page:</p>
            <select name="pageSize" id="pageSize" className="ring-2 ring-gray-300 w-14 sm:w-16 py-1.5 sm:py-1 text-center rounded-md text-sm sm:text-base" value={pageSize} onChange={(e) => setSearchParams((prev) => ({ ...prev, pageSize: e.target.value }))}>
              <option value={5}>5</option>
              <option value={10}>10</option>
              <option value={25}>25</option>
              <option value={50}>50</option>
              <option value={100}>100</option>
            </select>
          </div>
        </div>
      </div>
    </>
  );
}
