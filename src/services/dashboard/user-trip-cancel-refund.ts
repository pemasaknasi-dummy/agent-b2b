import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const tripcancelrefundAPI = async () => {
  const data = await http(`dashboard/trip-cancel-refund`);
  return data ?? null;
};

export const useTripCancelRefund = () => {
  return useQuery({
    queryKey: ["tripcancelrefund"],
    queryFn: tripcancelrefundAPI,
  });
};
