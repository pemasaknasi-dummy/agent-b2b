import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { Crew } from "../../pages/Crew/type";

interface CrewAPI {
  items: Crew[]
}

async function fetchCrews() {
  const data = await http<CrewAPI>(`crews/`);
  return data ?? null;
}

export function useCrewListAll() {
  return useQuery({
    queryKey: ["crew"],
    queryFn: () => fetchCrews(),
    enabled: true,
  });
}
