import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteCrewById(destinationId: number): Promise<void> {
  await http(`crews/${destinationId}`, {
    method: "DELETE",
  });
}

export function useDeleteCrewById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (destinationId: number) => deleteCrewById(destinationId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["crew"] });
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
