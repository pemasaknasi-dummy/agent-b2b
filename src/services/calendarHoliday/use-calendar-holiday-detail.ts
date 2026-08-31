import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { CalendarHoliday } from "./use-calendar-holiday-list";

export function fetchCalendarHolidayDetail(id: number) {
  return http<CalendarHoliday>(`/calendar-holidays/${id}`);
}

export function useCalendarHolidayDetail(id: number) {
  return useQuery({
    queryKey: ["calendarHoliday", id],
    queryFn: () => fetchCalendarHolidayDetail(id),
    enabled: !!id,
  });
}
