import { dataTableParamsBuilder } from "../../utils/data-table-params-builder";
import { usePaginationQuery } from "../../utils/hooks/use-pagination-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export interface CalendarHoliday {
  id: number;
  holidayDate: string;
  holidayName: string;
  isNationalHoliday: boolean;
  tripDateId?: number;
  tripDate?: {
    id: number;
    date: string;
    trip: {
      id: number;
      title: string;
    };
  };
  createdAt: string;
  updatedAt: string;
}

export function fetchCalendarHolidayList(params: Partial<any>) {
  const baseUrl = window.location.origin;
  const endpointUrl = new URL("/calendar-holidays?isCMS=true", baseUrl);

  if (params?.search) {
    endpointUrl.searchParams?.append("search", params?.search);
  }

  if (params?.isNationalHoliday !== undefined) {
    endpointUrl.searchParams?.append("isNationalHoliday", params?.isNationalHoliday);
  }

  if (params?.startDate) {
    endpointUrl.searchParams?.append("startDate", params?.startDate);
  }

  if (params?.endDate) {
    endpointUrl.searchParams?.append("endDate", params?.endDate);
  }

  if (params?.sortBy) {
    endpointUrl.searchParams?.append("sortBy", params?.sortBy);
  }

  if (params?.sortOrder) {
    endpointUrl.searchParams?.append("sortOrder", params?.sortOrder);
  }

  if (params?.pageSize != null) {
    endpointUrl.searchParams.append("pageSize", params.pageSize.toString());
  }

  dataTableParamsBuilder({
    searchParams: endpointUrl.searchParams,
    filterValues: [params?.order],
    pageIndex: params.pageIndex,
    pageSize: params.pageSize,
    ...params,
  });

  return http<WithPagination<CalendarHoliday>>(endpointUrl.toString().replace(baseUrl, ""));
}

export function useCalendarHolidayList(params?: Partial<any>) {
  return usePaginationQuery(
    ["calendarHolidays", params?.search, params?.isNationalHoliday, params?.startDate, params?.endDate, params?.sortBy, params?.sortOrder],
    (paginationState) => fetchCalendarHolidayList({ ...params, ...paginationState }),
    25
  );
}
