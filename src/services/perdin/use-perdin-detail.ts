import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { Perdin } from "../../pages/Perdin/type";

async function fetchPerdinById(perdinId: number) {
  const data = await http<Perdin>(`perdin-trip/${perdinId}`);
  return data ?? null;
}

export function usePerdinById(perdinId: number) {
  return useQuery({
    queryKey: ["perdin-detail", perdinId],
    queryFn: () => fetchPerdinById(perdinId),
    enabled: !!perdinId,
  });
}
