import { useInfiniteQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { WithPagination } from "../../utils/types";

export interface TripSearchParams {
  q?: string;
  days?: number | string | null;
  category?: number | string | null;
  date?: string | null;
  minPrice?: number | string | null;
  maxPrice?: number | string | null;
  pageSize?: number;
  tripType?: "open" | "private";
  isGuarantee?: boolean;
}

export function useInfiniteTripList(params: TripSearchParams) {
  return useInfiniteQuery({
    queryKey: ["trips-infinite", params],
    queryFn: async ({ pageParam = 1 }) => {
      const baseUrl = window.location.origin;
      const endpointUrl = new URL("/trips?source=agent", baseUrl);

      endpointUrl.searchParams.append("page", pageParam.toString());
      endpointUrl.searchParams.append("pageSize", (params.pageSize || 12).toString());

      if (params.q?.trim()) {
        endpointUrl.searchParams.append("q", params.q.trim());
      }
      if (params.days != null && params.days !== "") {
        endpointUrl.searchParams.append("days", params.days.toString());
      }
      if (params.category != null && params.category !== "") {
        endpointUrl.searchParams.append("category", params.category.toString());
      }
      if (params.date?.trim()) {
        endpointUrl.searchParams.append("date", params.date.trim());
      }
      if (params.minPrice != null && params.minPrice !== "") {
        endpointUrl.searchParams.append("minPrice", params.minPrice.toString());
      }
      if (params.maxPrice != null && params.maxPrice !== "") {
        endpointUrl.searchParams.append("maxPrice", params.maxPrice.toString());
      }
      if (params.isGuarantee !== undefined) {
        endpointUrl.searchParams.append("isGuarantee", params.isGuarantee.toString());
        endpointUrl.searchParams.append("isTripGuarantee", params.isGuarantee.toString());
      } else if (params.tripType === "private") {
        endpointUrl.searchParams.append("isGuarantee", "true");
        endpointUrl.searchParams.append("isTripGuarantee", "true");
      }

      const relativeUrl = endpointUrl.toString().replace(baseUrl, "");
      const res = await http<WithPagination<any>>(relativeUrl);
      return res;
    },
    getNextPageParam: (lastPage) => {
      const currentPage = lastPage?.page ?? 1;
      const pageCount = lastPage?.pageCount ?? 1;
      if (currentPage < pageCount) {
        return currentPage + 1;
      }
      return undefined;
    },
  });
}
