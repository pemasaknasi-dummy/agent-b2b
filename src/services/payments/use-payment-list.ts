import { Payment } from "../../types/common";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchPaymentList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/payments", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams?.append("q", params?.q);
  }

  if (params?.startDate && params?.endDate) {
    endpointUrl.searchParams?.append("startDate", params?.startDate);
    endpointUrl.searchParams?.append("endDate", params?.endDate);
  }

  if (params?.pageSize != null) {
    endpointUrl.searchParams.append("pageSize", params.pageSize.toString());
  }

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    ...params,
  });

  return http<WithPagination<Payment>>(
    endpointUrl.toString().replace(baseUrl, "")
  );
}

export function usePaymentList(params?: Partial<any>) {
  return usePaginationQuery(
    ["payment", params?.q, params?.startDate, params?.endDate],
    (paginationState) => fetchPaymentList({ ...params, ...paginationState })
  );
}
