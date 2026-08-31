import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";
import { Term } from "../../pages/Terms/type";

interface UpdateTermsPayload {
  title?: string;
  content?: string;
  statusPublish?: string;
  version?: string;
  [key: string]: unknown;
}

export function updateTerms(id: number, payload: UpdateTermsPayload) {
  return http<Term>(`/terms/${id}`, {
    method: "PUT",
    data: payload,
  });
}

export function useUpdateTerms() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, payload }: { id: number; payload: UpdateTermsPayload }) => updateTerms(id, payload),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["terms"] });
      toast.success("Berhasil mengupdate Syarat dan Kondisi");
    },
    onError: () => {
      toast.error("Gagal mengupdate Syarat dan Kondisi");
    },
  });
}
