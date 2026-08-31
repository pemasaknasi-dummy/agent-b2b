import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

export interface Banner {
  id: number;
  name: string;
  imageUrl: string;
  position?: number;
  url?: string | null;
}

export function useBanners() {
  return useQuery({
    queryKey: ["banners"],
    queryFn: () => http<{ items: Banner[] }>("/banners"),
    staleTime: 5 * 60 * 1000,
    retry: 1,
  });
}
