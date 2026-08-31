import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const revenueXenditAPI = async (year: number) => {
  const data = await http(`dashboard/revenue-xendit?year=${year}`);
  return data ?? null;
};

export const useRevenueXendit = (year: number) => {
  return useQuery({
    queryKey: ["revenue-xendit", year],
    queryFn: () => revenueXenditAPI(year),
    staleTime: 5 * 60 * 1000,
    refetchOnWindowFocus: false,
    refetchOnReconnect: false,
    refetchOnMount: false,
  });
};
