import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const conversionRateAPI = async () => {
  const data = await http(`dashboard/conversion-rate`);
  return data ?? null;
};

export const useConversionRate = () => {
  return useQuery({
    queryKey: ["conversion-rate"],
    queryFn: conversionRateAPI,
  });
};
