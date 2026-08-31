import { http } from "../../utils/http";

export interface BookingSummaryPayload {
  tripId: number;
  tripDateId?: number | null;
  slots: number;
  promoId?: number;
  voucherId?: number;
  additional_order?: {
    additionalId: number;
    quantity: number;
    name: string;
    price: number;
  }[];
  sourceId: number;
  agentId?: number | null;
  userId?: number;
  date?: string | null;
  paymentScheme?: string;
  customDpAmount?: number;
}

export interface BookingSummaryResponse {
  item_details: {
    id: string;
    name: string;
    price: number;
    quantity: number;
  }[];
  gross_amount?: number;
  total_discount?: number;
  final_amount?: number;
  totalAmount?: number;
  discountValue?: number;
  unique_number?: number;
  bookedSlots?: number;
  dpEligible?: boolean;
  dpDeadline?: string | null;
  dpAmount?: number | null;
  remainingAmount?: number | null;
  basePublicPrice?: number | null;
  remainingSlots?: number | null;
}

export function getBookingSummary(payload: BookingSummaryPayload) {
  return http<BookingSummaryResponse>("/bookings/summary-price", {
    method: "POST",
    body: JSON.stringify(payload),
  });
}
