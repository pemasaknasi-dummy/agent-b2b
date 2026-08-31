import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteUserById(userId: number): Promise<void> {
  await http(`users/internal/${userId}`, {
    method: "DELETE",
  });
}

export function useDeleteUserById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (userId: number) => deleteUserById(userId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["user"] });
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
