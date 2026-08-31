import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

export interface AgentDetail {
  id: number;
  name: string;
  picName: string | null;
  ownerName: string | null;
  email: string | null;
  picPhone: string | null;
  address: string | null;
  commissionPercentage: number | null;
  createdAt: string | null;
  updatedAt?: string | null;
}

async function fetchAgentById(agentId: number) {
  const data = await http<AgentDetail>(`agent/${agentId}`);
  return data ?? null;
}

export function useAgentById(agentId?: number | null) {
  return useQuery({
    queryKey: ["agent-detail", agentId],
    queryFn: () => fetchAgentById(agentId!),
    enabled: !!agentId,
  });
}
