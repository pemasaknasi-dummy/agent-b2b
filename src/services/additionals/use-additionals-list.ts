import { http } from "../../utils/http";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { WithPagination } from "../../utils/types";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { Additional } from "../../pages/Additional/type";

async function fetchAdditionalList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/additionals", baseUrl);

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

  return http<WithPagination<Additional>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useAdditionalList(params?: Partial<any>) {
  return usePaginationQuery(["additional", params?.q], (paginationState) =>
    fetchAdditionalList({ ...params, ...paginationState })
  );
}
