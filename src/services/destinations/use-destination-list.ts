import { DestinationList } from "../../pages/Destination/type";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchDestinationList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/destinations?source=cms", baseUrl);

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

  return http<WithPagination<DestinationList>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useDestinationList(params?: Partial<any>) {
  return usePaginationQuery(["destination", params?.q], (paginationState) => fetchDestinationList({ ...params, ...paginationState }));
}
