import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import type { Payment } from "../../types/common";

export const usePaymentDetail = (paymentId: string | undefined) => {
  return useQuery<Payment>({
    queryKey: ["payment", paymentId],
    queryFn: async () => {
      return await http<Payment>(`/payments/${paymentId}`);
    },
    enabled: !!paymentId,
  });
};
