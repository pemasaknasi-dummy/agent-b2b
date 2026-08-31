import { useMutation, useQueryClient } from "@tanstack/react-query";
import { http } from "../../utils/http";
import toast from "react-hot-toast";

interface CreateTermsPayload {
  title: string;
  content: string;
  statusPublish: string;
  version?: string;
  [key: string]: unknown;
}

export function createTerms(payload: CreateTermsPayload) {
  return http<{ message: string; id: number }>("/terms", {
    method: "POST",
    data: payload,
  });
}

export function useCreateTerms() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: createTerms,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["terms"] });
      toast.success("Berhasil membuat Syarat dan Kondisi");
    },
    onError: () => {
      toast.error("Gagal membuat Syarat dan Kondisi");
    },
  });
}
