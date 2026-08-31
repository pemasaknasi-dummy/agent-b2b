import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import { Search, CalendarDays } from "lucide-react";
import { useLocation, useNavigate, useSearchParams } from "react-router";
import { useCalendarHolidayList, CalendarHoliday } from "../../services/calendarHoliday/use-calendar-holiday-list";
import { useEffect, useMemo, useState, useRef } from "react";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { format, startOfMonth, endOfMonth } from "date-fns";

// FullCalendar imports
import FullCalendar from "@fullcalendar/react";
import dayGridPlugin from "@fullcalendar/daygrid";
import timeGridPlugin from "@fullcalendar/timegrid";
import interactionPlugin from "@fullcalendar/interaction";
import listPlugin from "@fullcalendar/list";

// Custom CSS
import "./CalendarHoliday.css";

// Define event type for FullCalendar
interface CalendarEvent {
  id: string;
  title: string;
  start: string;
  allDay: boolean;
  backgroundColor: string;
  borderColor: string;
  className: string;
  extendedProps: {
    isNational: boolean;
    tripInfo: string | null;
    holidayId: number;
  };
}

export default function ListCalendarHolidays() {
  const location = useLocation();
  const isHomePage = location.pathname === "/";
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  const calendarRef = useRef<FullCalendar>(null);
  const isProgrammaticChange = useRef(false);

  // STATE Search
  const [searchInput, setSearchInput] = useState<string>("");
  const [filterType, setFilterType] = useState<string>("all");
  const [currentView, setCurrentView] = useState<string>("dayGridMonth");
  const [currentDate, setCurrentDate] = useState<Date>(new Date());

  const qParam = searchParams.get("q") ?? "";
  const typeParam = searchParams.get("type") ?? "all";

  // Calculate date range for API query
  // When searching, expand to entire year; otherwise use current month
  const dateRange = useMemo(() => {
    if (qParam.trim()) {
      // Search mode: Get entire year
      const year = currentDate.getFullYear();
      return {
        startDate: `${year}-01-01`,
        endDate: `${year}-12-31`,
      };
    } else {
      // Normal mode: Get current month only
      const start = startOfMonth(currentDate);
      const end = endOfMonth(currentDate);
      return {
        startDate: format(start, "yyyy-MM-dd"),
        endDate: format(end, "yyyy-MM-dd"),
      };
    }
  }, [currentDate, qParam]);

  const queryParams = useMemo(
    () => ({
      search: qParam,
      isNationalHoliday: typeParam === "national" ? "true" : typeParam === "regional" ? "false" : undefined,
      startDate: dateRange.startDate,
      endDate: dateRange.endDate,
      pageSize: 1000, // Fetch all holidays in the date range
      sortBy: "holidayDate",
      sortOrder: "asc",
    }),
    [qParam, typeParam, dateRange],
  );

  // GET Data
  const { getDataTableProps } = useCalendarHolidayList(queryParams);
  const { data } = getDataTableProps();

  const seeOnly = !permissions?.includes("calendarHoliday.create");

  const handleSearch = (e: React.ChangeEvent<HTMLInputElement>) => {
    setSearchInput(e.target.value);
  };

  const handleFilterChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    setFilterType(e.target.value);
    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      if (e.target.value !== "all") {
        params.set("type", e.target.value);
      } else {
        params.delete("type");
      }
      return params;
    });
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (searchInput.trim()) {
          if (prevQ !== searchInput) {
            params.set("q", searchInput);
          }
        } else {
          if (prevQ) {
            params.delete("q");
          }
        }

        return params;
      });
    }, 1000);

    return () => clearTimeout(delayDebounce);
  }, [searchInput, setSearchParams]);

  useEffect(() => {
    setSearchInput(qParam);
    setFilterType(typeParam);
  }, [qParam, typeParam]);

  // Transform CalendarHoliday data to FullCalendar events
  const events: CalendarEvent[] = useMemo(() => {
    if (!data || data.length === 0) return [];

    return data.map((holiday: CalendarHoliday) => ({
      id: holiday.id.toString(),
      title: holiday.holidayName,
      start: holiday.holidayDate,
      allDay: true,
      backgroundColor: "#dc2626",
      borderColor: "#dc2626",
      className: holiday.isNationalHoliday ? "event-national" : "event-regional",
      extendedProps: {
        isNational: holiday.isNationalHoliday,
        tripInfo: holiday.tripDate?.trip.title || null,
        holidayId: holiday.id,
      },
    }));
  }, [data]);

  // Handle event click - navigate to detail page
  const handleEventClick = (clickInfo: any) => {
    const holidayId = clickInfo.event.extendedProps.holidayId;
    // TODO: navigate to detail page
    // navigate(`/calendar/${holidayId}`);
  };

  // Handle date navigation
  const handleDatesSet = (dateInfo: any) => {
    // Only update state if this is a user-initiated change (not programmatic)
    if (!isProgrammaticChange.current) {
      setCurrentDate(dateInfo.view.currentStart);
    }
    // Reset the flag after handling
    isProgrammaticChange.current = false;
  };

  // Handle view change using FullCalendar API
  const handleViewChange = (viewName: string) => {
    setCurrentView(viewName);
    if (calendarRef.current) {
      const calendarApi = calendarRef.current.getApi();
      calendarApi.changeView(viewName);
    }
  };

  // Handle month dropdown change
  const handleMonthChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const newMonth = parseInt(e.target.value);
    if (calendarRef.current) {
      isProgrammaticChange.current = true;
      const calendarApi = calendarRef.current.getApi();
      const newDate = new Date(currentDate);
      newDate.setMonth(newMonth);
      setCurrentDate(newDate);
      calendarApi.gotoDate(newDate);
    }
  };

  // Handle year dropdown change
  const handleYearChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const newYear = parseInt(e.target.value);
    if (calendarRef.current) {
      isProgrammaticChange.current = true;
      const calendarApi = calendarRef.current.getApi();
      const newDate = new Date(currentDate);
      newDate.setFullYear(newYear);
      setCurrentDate(newDate);
      calendarApi.gotoDate(newDate);
    }
  };

  // Generate month options (Indonesian)
  const monthNames = ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"];

  // Generate year options (current year ± 5 years)
  const currentYear = new Date().getFullYear();
  const yearOptions = Array.from({ length: 11 }, (_, i) => currentYear - 5 + i);

  return (
    <>
      {!isHomePage && <PageMeta title="Kalender - Travel Buddies Admin Panel" description="Manage calendar holidays here" />}

      {/* Header */}
      <PageBreadcrumb
        showBreadCrumb={!isHomePage}
        pageTitle="Kalender"
        rightSlot={
          // Desktop only - hidden on mobile
          <div className="hidden sm:flex items-center gap-4 flex-wrap">
            <div className="flex items-center relative w-full max-w-sm bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A] w-5 h-5 flex-shrink-0" />
              <input type="text" value={searchInput} onChange={handleSearch} placeholder="Cari nama hari libur" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] bg-transparent w-full" />
            </div>
          </div>
        }
      />

      <div className="sm:hidden py-2">
        <div className="flex items-center gap-4 flex-wrap">
          <div className="flex items-center relative w-full max-w-sm bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A] w-5 h-5 flex-shrink-0" />
            <input type="text" value={searchInput} onChange={handleSearch} placeholder="Cari nama hari libur" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] bg-transparent w-full" />
          </div>
        </div>
      </div>

      {/* Calendar View Toggle - Mobile Responsive */}
      <div className="mb-6 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        {/* View Toggle Buttons - Horizontal scroll on mobile if needed */}
        <div className="view-toggle-container w-full sm:w-auto overflow-x-auto pb-2 sm:pb-0">
          <div className="flex items-center gap-1 min-w-max sm:min-w-0">
            <button className={`view-toggle-btn whitespace-nowrap px-4 py-2 text-sm sm:text-base ${currentView === "dayGridMonth" ? "active" : ""}`} onClick={() => handleViewChange("dayGridMonth")}>
              Bulan
            </button>
            <button className={`view-toggle-btn whitespace-nowrap px-4 py-2 text-sm sm:text-base ${currentView === "timeGridWeek" ? "active" : ""}`} onClick={() => handleViewChange("timeGridWeek")}>
              Minggu
            </button>
            <button className={`view-toggle-btn whitespace-nowrap px-4 py-2 text-sm sm:text-base ${currentView === "timeGridDay" ? "active" : ""}`} onClick={() => handleViewChange("timeGridDay")}>
              Hari
            </button>
            <button className={`view-toggle-btn whitespace-nowrap px-4 py-2 text-sm sm:text-base ${currentView === "listMonth" ? "active" : ""}`} onClick={() => handleViewChange("listMonth")}>
              Daftar
            </button>
          </div>
        </div>

        {/* Month & Year Dropdowns - Stack on mobile */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:gap-3 w-full sm:w-auto">
          <select value={currentDate.getMonth()} onChange={handleMonthChange} className="bg-gray-50 border border-gray-200 rounded-[8px] py-2.5 sm:py-2 px-3 text-[14px] focus:outline-none focus:ring-2 focus:ring-blue-500 w-full sm:w-auto">
            {monthNames.map((month, index) => (
              <option key={index} value={index}>
                {month}
              </option>
            ))}
          </select>

          <select value={currentDate.getFullYear()} onChange={handleYearChange} className="bg-gray-50 border border-gray-200 rounded-[8px] py-2.5 sm:py-2 px-3 text-[14px] focus:outline-none focus:ring-2 focus:ring-blue-500 w-full sm:w-auto">
            {yearOptions.map((year) => (
              <option key={year} value={year}>
                {year}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Calendar Container */}
      <div className="calendar-container">
        <FullCalendar
          ref={calendarRef}
          plugins={[dayGridPlugin, timeGridPlugin, interactionPlugin, listPlugin]}
          initialView={currentView}
          initialDate={currentDate}
          headerToolbar={{
            left: "prev,next today",
            center: "title",
            right: "", // We're using custom view toggle above
          }}
          views={{
            dayGridMonth: {
              titleFormat: { year: "numeric", month: "long" },
            },
            timeGridWeek: {
              titleFormat: { year: "numeric", month: "long", day: "numeric" },
            },
            timeGridDay: {
              titleFormat: { year: "numeric", month: "long", day: "numeric" },
            },
            listMonth: {
              titleFormat: { year: "numeric", month: "long" },
            },
          }}
          events={events}
          eventClick={handleEventClick}
          datesSet={handleDatesSet}
          height="auto"
          locale="id"
          firstDay={0} // Sunday
          buttonText={{
            today: "Hari Ini",
            month: "Bulan",
            week: "Minggu",
            day: "Hari",
            list: "Daftar",
          }}
          noEventsContent="Tidak ada hari libur pada periode ini"
          eventTimeFormat={{
            hour: "2-digit",
            minute: "2-digit",
            meridiem: false,
          }}
          slotLabelFormat={{
            hour: "2-digit",
            minute: "2-digit",
            meridiem: false,
          }}
          // Views are now changed via API using calendarRef
        />
      </div>

      {/* Empty State */}
      {events.length === 0 && (
        <div className="calendar-empty-state mt-8">
          <div className="calendar-empty-state-icon">
            <CalendarDays size={48} className="mx-auto text-gray-400" />
          </div>
          <div className="calendar-empty-state-title">Tidak Ada Hari Libur</div>
          <div className="calendar-empty-state-description">{qParam ? `Tidak ditemukan hasil untuk "${qParam}"` : "Tidak ada hari libur yang terdaftar pada periode ini"}</div>
        </div>
      )}
    </>
  );
}
