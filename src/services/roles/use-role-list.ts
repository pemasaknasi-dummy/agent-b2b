import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export interface Role {
  id: number;
  name: string;
  permissionCount: number;
  userCount: number;
  permissions: string[];
}

export function fetchRoleList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/roles", baseUrl);

  if (params?.q) {
    endpointUrl.searchParams?.append("q", params?.q);
  }

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    ...params,
  });

  return http<WithPagination<Role>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useRoleList(params?: Partial<any>) {
  return usePaginationQuery(["role", params?.q], (paginationState) =>
    fetchRoleList({ ...params, ...paginationState })
  );
}

