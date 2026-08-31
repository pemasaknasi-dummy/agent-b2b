import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

export interface UpdateCalendarHolidayPayload {
  holidayDate?: string;
  holidayName?: string;
  isNationalHoliday?: boolean;
  tripDateId?: number;
}

export function updateCalendarHoliday(id: number, payload: UpdateCalendarHolidayPayload) {
  return http<{ message: string }>(`/calendar-holidays/${id}`, {
    method: "PUT",
    data: payload,
  });
}

export function useUpdateCalendarHoliday() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, payload }: { id: number; payload: UpdateCalendarHolidayPayload }) =>
      updateCalendarHoliday(id, payload),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["calendarHolidays"] });
      toast.success("Berhasil mengupdate hari libur");
    },
    onError: () => {
      toast.error("Gagal mengupdate hari libur");
    },
  });
}
