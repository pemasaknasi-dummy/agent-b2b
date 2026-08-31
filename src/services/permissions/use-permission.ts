import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

export interface PermissionResponse {
  permissions: string[];
}

async function fetchPermission(
  userId: number
): Promise<PermissionResponse | null> {
  const data = await http(`users/permissions/${userId}`);
  return data ?? null;
}

export function usePermission(userId: number) {
  return useQuery({
    queryKey: ["user-permissions", userId],
    queryFn: () => fetchPermission(userId),
    enabled: !!userId,
  });
}

/**
 * Direct function to fetch permissions (for use in login flow)
 */
export async function fetchUserPermissions(userId: number): Promise<string[]> {
  const response = await fetchPermission(userId);
  return response?.permissions ?? [];
}
