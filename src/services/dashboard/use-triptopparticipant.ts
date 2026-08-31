import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const tripTopParticipantAPI = async ({ startDate, endDate }: { startDate?: string; endDate?: string }) => {
  const params = new URLSearchParams();

  if (startDate && endDate) {
    params.append("startDate", startDate);
    params.append("endDate", endDate);
  }

  const data = await http(`dashboard/trip-top-participant?${params.toString()}`);
  return data ?? null;
};

export const useTripTopParticipant = ({ startDate, endDate }: { startDate?: string; endDate?: string }) => {
  return useQuery({
    queryKey: ["triptopparticipant", startDate, endDate],
    queryFn: () => tripTopParticipantAPI({ startDate, endDate }),
    enabled: !!startDate && !!endDate,
  });
};
