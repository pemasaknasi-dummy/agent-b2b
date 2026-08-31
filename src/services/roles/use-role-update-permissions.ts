import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

async function updateRolePermissions(
  roleId: number,
  permissionKeys: string[]
): Promise<void> {
  await http(`roles/${roleId}/permissions`, {
    method: "PUT",
    data: { permissionKeys },
  });
}

export function useUpdateRolePermissions() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({
      roleId,
      permissionKeys,
    }: {
      roleId: number;
      permissionKeys: string[];
    }) => updateRolePermissions(roleId, permissionKeys),
    onSuccess: (_, variables) => {
      toast.success("Berhasil memperbarui permission role", {
        position: "top-center",
      });
      queryClient.invalidateQueries({ queryKey: ["role-detail", variables.roleId] });
      queryClient.invalidateQueries({ queryKey: ["role"] });
    },
    onError: (error: unknown) => {
      const reason =
        error instanceof Error ? error.message : "Something went wrong";

      toast.error(`${reason ?? "Gagal memperbarui permission, silahkan coba lagi"}`, {
        position: "top-center",
      });
    },
  });
}

