import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { LeadsPrivate } from "../../pages/LeadsPrivate/type";

async function fetchLeadsById(leadsId: number) {
  const data = await http<LeadsPrivate>(`leads-private-trip/${leadsId}`);
  return data ?? null;
}

export function useLeadsById(leadsId: number) {
  return useQuery({
    queryKey: ["leads-detail", leadsId],
    queryFn: () => fetchLeadsById(leadsId),
    enabled: !!leadsId,
  });
}
