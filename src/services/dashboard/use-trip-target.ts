import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const tripTargetAPI = async () => {
  const data = await http(`dashboard/trip-target`);
  return data ?? null;
};

export const useTripTarget = () => {
  return useQuery({
    queryKey: ["triptarget"],
    queryFn: tripTargetAPI,
  });
};
