import { http } from "../../utils/http";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { WithPagination } from "../../utils/types";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { LeadsPrivate } from "../../pages/LeadsPrivate/type";

async function fetchLeadsPrivateTrip(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/leads-private-trip", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams.append("q", params?.q);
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

  return http<WithPagination<LeadsPrivate>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useLeadsPrivateTrip(params?: Partial<any>) {
  return usePaginationQuery(
    ["leadsPrivateTrip", params?.q],
    (paginationState) => fetchLeadsPrivateTrip({ ...params, ...paginationState })
  );
}
