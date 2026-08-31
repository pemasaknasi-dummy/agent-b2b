import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { DestinationDetail } from "../../pages/Destination/type";

async function fetchDestinationById(destinationId: number) {
  const data = await http<DestinationDetail>(`destinations/${destinationId}`);
  return data ?? null;
}

export function useDestinationById(destinationId: number) {
  return useQuery({
    queryKey: ["destination-items", destinationId],
    queryFn: () => fetchDestinationById(destinationId),
    enabled: !!destinationId,
  });
}
