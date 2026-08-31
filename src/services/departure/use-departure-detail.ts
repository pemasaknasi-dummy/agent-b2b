import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { DepartureDetail } from "../../pages/Departure/type";

async function fetchDepartureById(departureId: number) {
  const data = await http<DepartureDetail>(`departures/${departureId}`);
  return data ?? null;
}

export function useDepartureById(departureId: number) {
  return useQuery({
    queryKey: ["departure-items", departureId],
    queryFn: () => fetchDepartureById(departureId),
    enabled: !!departureId,
  });
}
