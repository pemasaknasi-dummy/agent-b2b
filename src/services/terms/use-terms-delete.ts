import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

export function deleteTermsById(id: number) {
  return http(`/terms/${id}`, {
    method: "POST",
  });
}

export function useDeleteTermsById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: deleteTermsById,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["terms"] });
      toast.success("Berhasil menghapus Syarat dan Kondisi");
    },
    onError: () => {
      toast.error("Gagal menghapus Syarat dan Kondisi");
    },
  });
}
