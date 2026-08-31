import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

export function deleteCalendarHoliday(id: number) {
  return http<{ message: string }>(`/calendar-holidays/${id}`, {
    method: "DELETE",
  });
}

export function useDeleteCalendarHoliday() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: deleteCalendarHoliday,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["calendarHolidays"] });
      toast.success("Berhasil menghapus hari libur");
    },
    onError: () => {
      toast.error("Gagal menghapus hari libur");
    },
  });
}
