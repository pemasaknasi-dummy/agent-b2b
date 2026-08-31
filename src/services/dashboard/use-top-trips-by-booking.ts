import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

const topTripsByBookingAPI = async () => {
  const data = await http(`dashboard/top-trips-by-booking`);
  return data ?? null;
};

export const useTopTripsByBooking = () => {
  return useQuery({
    queryKey: ["top-trips-by-booking"],
    queryFn: () => topTripsByBookingAPI(),
    staleTime: 5 * 60 * 1000,
    refetchOnWindowFocus: false,
    refetchOnReconnect: false,
    refetchOnMount: false,
  });
};