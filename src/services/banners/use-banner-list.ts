import { Banner } from "../../pages/Banner/type";
import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export function fetchBannerList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL('/banners', baseUrl);

  if (params?.name) {
    endpointUrl.searchParams?.append('name_sort', params?.name);
  }
  
  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    ...params,
  });


  return http<WithPagination<Banner>>(
    endpointUrl.toString().replace(baseUrl, '')
  );
}

export function useBannerList(params?: Partial<any>) {
  return usePaginationQuery(
    ['banner', params?.keyword, params?.active, params?.order, params?.platform, params?.name],
    (paginationState) => fetchBannerList({ ...params, ...paginationState })
  );
}
