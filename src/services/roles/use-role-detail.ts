import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

export interface Permission {
  id: number;
  key: string;
  isAssigned: boolean;
}

export interface RoleDetail {
  id: number;
  name: string;
  userCount: number;
  assignedPermissions: string[];
  allPermissions: Permission[];
}

async function fetchRoleById(roleId: number) {
  const data = await http<RoleDetail>(`roles/${roleId}`);
  return data ?? null;
}

export function useRoleById(roleId: number) {
  return useQuery({
    queryKey: ["role-detail", roleId],
    queryFn: () => fetchRoleById(roleId),
    enabled: !!roleId,
  });
}

