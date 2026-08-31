import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteTripById(tripId: number): Promise<void> {
  await http(`trips/${tripId}`, {
    method: "DELETE",
  });
}

export function useDeleteTripById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (tripId: number) => deleteTripById(tripId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["trip"] });
    },
    onError: (error: unknown) => {
      const reason =
        error instanceof Error ? error.message : "Something went wrong";

      toast.error(`${reason ?? "Gagal menghapus item, silahkan coba lagi"}`, {
        position: "top-center",
      });
    },
  });
}
