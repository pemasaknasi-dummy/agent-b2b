import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

async function fetchMeetingPoints() {
  const data = await http(`destinations/meeting-points`);
  return data ?? null;
}

export function useMeetingPointList() {
  return useQuery({
    queryKey: ["meeting-point"],
    queryFn: () => fetchMeetingPoints(),
    enabled: true,
  });
}
