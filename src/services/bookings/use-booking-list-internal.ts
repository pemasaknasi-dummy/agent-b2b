import { BookingDetail } from "../../pages/Booking/type";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchBookingListInternal(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/bookings/internal", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams?.append("q", params?.q);
  }

  if (params?.label) {
    endpointUrl.searchParams?.append("label", params?.label);
  }

  if (params?.phone) {
    endpointUrl.searchParams?.append("phone", params?.phone);
  }

  if (params?.startDate && params?.endDate) {
    endpointUrl.searchParams?.append("startDate", params?.startDate);
    endpointUrl.searchParams?.append("endDate", params?.endDate);
  }

  if (params?.createdAtStart && params?.createdAtEnd) {
    endpointUrl.searchParams?.append("createdAtStart", params?.createdAtStart);
    endpointUrl.searchParams?.append("createdAtEnd", params?.createdAtEnd);
  }

   if (params?.pageSize != null)
    endpointUrl.searchParams.append("pageSize", params.pageSize.toString());

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    pageIndex: params.pageIndex,
    pageSize: params.pageSize,
    ...params,
  });

  return http<WithPagination<BookingDetail>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useBookingListInternal(params?: Partial<any>) {
  return usePaginationQuery(["booking", params?.q, params?.phone, params?.label, params?.startDate, params?.endDate, params?.createdAtStart, params?.createdAtEnd], (paginationState) =>
    fetchBookingListInternal({ ...params, ...paginationState })
  );
}
