import { BookingAgentSubmission } from "../../pages/Booking/type-submission";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";

export function fetchBookingAgentSubmissions(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/agent/booking", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams.append("q", params.q);
  }

  if (params?.status && params.status !== "all") {
    endpointUrl.searchParams.append("status", params.status);
  }

  if (params?.startDate) {
    endpointUrl.searchParams.append("startDate", params.startDate);
  }

  if (params?.endDate) {
    endpointUrl.searchParams.append("endDate", params.endDate);
  }

  if (params?.paymentScheme && params.paymentScheme !== "all") {
    endpointUrl.searchParams.append("paymentScheme", params.paymentScheme);
  }

  if (params?.pageSize != null) {
    endpointUrl.searchParams.append("pageSize", params.pageSize.toString());
  }

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    pageIndex: params.pageIndex,
    pageSize: params.pageSize,
    ...params,
  });

  return http<WithPagination<BookingAgentSubmission>>(
    endpointUrl.toString().replace(baseUrl, "")
  );
}

export function useBookingAgentSubmissions(params?: Partial<any>) {
  return usePaginationQuery(
    [
      "booking-agent-submissions",
      params?.q,
      params?.status,
      params?.startDate,
      params?.endDate,
      params?.paymentScheme,
    ],
    (paginationState) =>
      fetchBookingAgentSubmissions({ ...params, ...paginationState })
  );
}

export async function createBookingAgentSubmission(body: {
  tripId: number;
  tripDateId?: number | null;
  payload: {
    picName?: string;
    note?: string;
    participants: {
      name: string;
      phone: string;
      email: string;
      noKtp: string;
    }[];
    tripType?: string;
    paymentMethod?: string;
    paymentProofUrl?: string;
    pricePerPax?: number;
    totalPrice?: number;
  };
}) {
  const res = await fetch(`${API_URL}/agent/booking`, {
    method: "POST",
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      Authorization: `Bearer ${getSession()}`,
    },
    body: JSON.stringify(body),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error || "Gagal membuat booking submission");
  return data;
}
