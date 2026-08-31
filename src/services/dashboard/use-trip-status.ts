import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const tripStatusAPI = async () => {
  const data = await http(`dashboard/trip-status`);
  return data ?? null;
};

export const useTripStatus = () => {
  return useQuery({
    queryKey: ["tripstatus"],
    queryFn: tripStatusAPI,
  });
};
