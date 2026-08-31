import { useQuery, type QueryKey } from '@tanstack/react-query';
import type { PaginationState } from '@tanstack/react-table';
import { useSetState } from './use-set-state';
import type { WithPagination } from '../types';

export const DEFAULT_LIMIT = 10;
export const limitSelections = [5, 10, 25, 50, 100] as const;

export function usePaginationQuery<TData>(
  queryKey: QueryKey,
  queryFn: (pagination: PaginationState) => Promise<WithPagination<TData>>,
  defaultPageSize?: number
) {
  const initialState = {
    pageSize: defaultPageSize ?? DEFAULT_LIMIT,
    pageIndex: 0,
  };
  const [{ pageIndex, pageSize }, setPagination] = useSetState<PaginationState>(initialState);

  const query = useQuery({
    queryKey: [...queryKey, pageSize, pageIndex],
    queryFn: () => queryFn({ pageIndex, pageSize }),
    keepPreviousData: true,
  });

  const queryData = {
    items: query.data?.items ?? [],
    meta: {
      total: query.data?.total ?? 0,
      page: query.data?.page ?? 1,
      pageCount: query.data?.pageCount ?? 1,
      // pageLinks: query?.data?.meta?.links ?? []
    },
  };
  

  // function prevPageHandler() {
  //   setPagination({ pageIndex: Math.max(0, pageIndex - 1) });
  // }

  // function nextPageHandler() {
  //   const hasMore = queryData.meta.page < queryData.meta.pageCount;

  //   if (!query.isPreviousData && hasMore) {
  //     setPagination({ pageIndex: pageIndex + 1 });
  //   }
  // }

  function jumpToPageHandler(gotoPage: number) {
    setPagination({ pageIndex: gotoPage });
  }

  function changePageSizeHandler(nextPageSize: number) {
    setPagination({ pageSize: nextPageSize });
  }

  function getDataTableProps() {
    return {
      data: queryData.items,
      total: queryData.meta.total,
      pageCount: queryData.meta.pageCount,
      // pageLinks: queryData?.meta?.pageLinks,
      pagination: { pageIndex, pageSize },
      onPaginationChange: setPagination,
    };
  }

  return {
    ...query,
    data: queryData,
    isEmpty: queryData.items.length < 1,
    // prevPageHandler,
    // nextPageHandler,
    jumpToPageHandler,
    changePageSizeHandler,
    getDataTableProps,
  };
}
