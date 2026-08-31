import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

export interface CreateCalendarHolidayPayload {
  holidayDate: string;
  holidayName: string;
  isNationalHoliday: boolean;
  tripDateId?: number;
}

export function createCalendarHoliday(payload: CreateCalendarHolidayPayload) {
  return http<{ message: string; id: number }>("/calendar-holidays", {
    method: "POST",
    data: payload,
  });
}

export function useCreateCalendarHoliday() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: createCalendarHoliday,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["calendarHolidays"] });
      toast.success("Berhasil membuat hari libur");
    },
    onError: () => {
      toast.error("Gagal membuat hari libur");
    },
  });
}
