import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deletePromoById(promoId: number): Promise<void> {
  await http(`promos/${promoId}`, {
    method: "DELETE",
  });
}

export function useDeletePromoById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (promoId: number) => deletePromoById(promoId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["promo"] });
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
