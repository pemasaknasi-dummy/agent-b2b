import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const revenueBySourceAPI = async (year: number) => {
  const data = await http(`dashboard/revenue-by-source?year=${year}`);
  return data ?? null;
};

export const useRevenueBySource = (year: number) => {
  return useQuery({
    queryKey: ["revenue-by-source", year],
    queryFn: () => revenueBySourceAPI(year),
    staleTime: 5 * 60 * 1000,
    refetchOnWindowFocus: false,
    refetchOnReconnect: false,
    refetchOnMount: false,
  });
};