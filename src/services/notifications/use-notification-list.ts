// services/notifications/use-notification-list.ts
import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

interface PaginationParams {
  page?: number;
  pageSize?: number;
}

async function fetchNotifications(params: PaginationParams) {
  const { page = 1, pageSize = 10 } = params;

  // Build query string dengan URLSearchParams
  const queryParams = new URLSearchParams({
    page: page.toString(),
    pageSize: pageSize.toString(),
  });

  const data = await http(`notifications?${queryParams.toString()}`);
  return data ?? null;
}

export function useNotificationList(params: PaginationParams = {}) {
  const { page = 1, pageSize = 10 } = params;

  return useQuery({
    queryKey: ["notification", page, pageSize], // Include page & pageSize di query key
    queryFn: () => fetchNotifications({ page, pageSize }),
    enabled: true,
  });
}
