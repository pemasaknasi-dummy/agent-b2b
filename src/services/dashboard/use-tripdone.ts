import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const tripDoneAPI = async () => {
  const data = await http(`dashboard/trip-done`);
  return data ?? null;
};

export const useTripDone = () => {
  return useQuery({
    queryKey: ["tripdone"],
    queryFn: tripDoneAPI,
  });
};
