import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteDestinationById(destinationId: number): Promise<void> {
  await http(`destinations/${destinationId}`, {
    method: "DELETE",
  });
}

export function useDeleteDestinationById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (destinationId: number) => deleteDestinationById(destinationId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["destination"] });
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
