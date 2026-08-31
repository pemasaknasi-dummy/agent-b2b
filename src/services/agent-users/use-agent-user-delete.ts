import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function deleteAgentUserById(userId: number): Promise<void> {
  await http(`users/agent/${userId}`, {
    method: "DELETE",
  });
}

export function useDeleteAgentUserById() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (userId: number) => deleteAgentUserById(userId),
    onSuccess: () => {
      toast.success(`Berhasil menghapus item`, {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["agent-user"] });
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
