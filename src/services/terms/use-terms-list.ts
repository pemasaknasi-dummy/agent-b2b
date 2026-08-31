import { Term } from "../../pages/Terms/type";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchTermsList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/terms", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams?.append("q", params?.q);
  }

  if (params?.pageSize != null) endpointUrl.searchParams.append("pageSize", params.pageSize.toString());

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    pageIndex: params.pageIndex,
    pageSize: params.pageSize,
    ...params,
  });

  return http<WithPagination<Term>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useTermsList(params?: Partial<any>) {
  return usePaginationQuery(["terms", params?.q], (paginationState) => fetchTermsList({ ...params, ...paginationState }));
}
