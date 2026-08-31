import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const userOverviewAPI = async () => {
  const data = await http(`dashboard/users`);
  return data ?? null;
};

export const useUserOverview = () => {
  return useQuery({
    queryKey: ["useroverview"],
    queryFn: userOverviewAPI,
  });
};
