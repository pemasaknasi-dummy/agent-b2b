import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchFeedbackList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/feedbacks", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams?.append("q", params?.q);
  }

  if (params?.startDate && params?.endDate) {
    endpointUrl.searchParams?.set("startDate", params?.startDate);
    endpointUrl.searchParams?.set("endDate", params?.endDate);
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

  return http<WithPagination<any>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useFeedbackList(params?: Partial<any>) {
  return usePaginationQuery(["feedback", params?.q, params?.startDate, params?.endDate], (paginationState) => fetchFeedbackList({ ...params, ...paginationState }));
}
