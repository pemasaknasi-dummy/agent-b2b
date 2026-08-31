import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { TripDetail } from "../../pages/Trip/type";

async function fetchTripById(tripId: number) {
  const data = await http<TripDetail>(`trips/${tripId}`);
  return data ?? null;
}

export function useTripById(tripId: number) {
  return useQuery({
    queryKey: ["trip-items", tripId],
    queryFn: () => fetchTripById(tripId),
    enabled: !!tripId,
  });
}
