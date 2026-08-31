import { http } from "../../utils/http";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { WithPagination } from "../../utils/types";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { Perdin } from "../../pages/Perdin/type";

async function fetchPerdinTrip(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/perdin-trip", baseUrl);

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

  return http<WithPagination<Perdin>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function usePerdinTrip(params?: Partial<any>) {
  return usePaginationQuery(
    ["perdinTrip", params?.q],
    (paginationState) => fetchPerdinTrip({ ...params, ...paginationState })
  );
}
