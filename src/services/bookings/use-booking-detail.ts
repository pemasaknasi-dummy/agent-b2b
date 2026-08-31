import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { BookingDetail } from "../../pages/Booking/type";

async function fetchBookingById(bookingId: string) {
  const data = await http<BookingDetail>(`bookings/${bookingId}`);
  return data ?? null;
}

export function useBookingById(bookingId: string) {
  return useQuery({
    queryKey: ["booking-items", bookingId],
    queryFn: () => fetchBookingById(bookingId),
    enabled: !!bookingId,
  });
}
