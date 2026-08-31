import { DepartureList } from "../../pages/Departure/type";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";
import "react-day-picker/dist/style.css";

export function fetchDepartureList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/departures", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams?.set("q", params?.q);
  }

  if (params?.status) {
    endpointUrl.searchParams?.set("status", params?.status);
  }

  if (params?.pageSize != null) endpointUrl.searchParams.append("pageSize", params.pageSize.toString());

  if (params?.startDate && params?.endDate) {
    endpointUrl.searchParams?.set("startDate", params?.startDate);
    endpointUrl.searchParams?.set("endDate", params?.endDate);
  }

  if (params?.pageSize != null) {
    endpointUrl.searchParams.append("pageSize", params.pageSize.toString());
  }

  if (params?.sortBy) {
    endpointUrl.searchParams?.append("sortBy", params?.sortBy);
  }

  if (params?.sortOrder) {
    endpointUrl.searchParams?.append("sortOrder", params?.sortOrder);
  }

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    pageIndex: params.pageIndex,
    pageSize: params.pageSize,
    ...params,
  });

  return http<WithPagination<DepartureList>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useDepartureList(params?: Partial<any>) {
  return usePaginationQuery(
    ["departure", params?.q, params?.status, params?.startDate, params?.endDate, params?.sortBy, params?.sortOrder, params?.pageSize],
    (paginationState) => fetchDepartureList({ ...params, ...paginationState }),
    25
  );
}
