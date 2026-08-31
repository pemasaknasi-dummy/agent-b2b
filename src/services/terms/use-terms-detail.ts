import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { Term } from "../../pages/Terms/type";

export function fetchTermsById(id: number) {
  return http<Term>(`/terms/${id}`);
}

export function useTermsById(id: number) {
  return useQuery({
    queryKey: ["terms", id],
    queryFn: () => fetchTermsById(id),
    enabled: !!id,
  });
}
