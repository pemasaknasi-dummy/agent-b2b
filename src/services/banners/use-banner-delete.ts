import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteBannerById(bannerId: number): Promise<void> {
  await http(`banners/${bannerId}`, {
    method: "DELETE",
  });
}

export function useDeleteBannerById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (bannerId: number) => deleteBannerById(bannerId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["banner"] });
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
