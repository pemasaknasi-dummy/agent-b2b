import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const cancelAnalysisAPI = async () => {
  const data = await http(`dashboard/cancel-analysis`);
  return data ?? null;
};

export const useCancelAnalysis = () => {
  return useQuery({
    queryKey: ["cancel-analysis"],
    queryFn: () => cancelAnalysisAPI(),
    staleTime: 5 * 60 * 1000,
    refetchOnWindowFocus: false,
    refetchOnReconnect: false,
    refetchOnMount: false,
  });
};