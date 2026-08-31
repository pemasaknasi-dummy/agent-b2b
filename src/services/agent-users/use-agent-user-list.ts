import { AgentUser } from "../../pages/AgentUser/type";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchAgentUserList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/users/agent", baseUrl);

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

  return http<WithPagination<AgentUser>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useAgentUserList(params?: Partial<any>) {
  return usePaginationQuery(["agent-user", params?.q], (paginationState) => fetchAgentUserList({ ...params, ...paginationState }));
}
