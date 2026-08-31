import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteAdditionalById(additionalId: number): Promise<void> {
  await http(`additionals/${additionalId}`, {
    method: "DELETE",
  });
}

export function useDeleteAdditionalById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (additionalId: number) => deleteAdditionalById(additionalId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["additional"] });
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
