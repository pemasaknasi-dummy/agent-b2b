import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import type { Banner } from "../../pages/Banner/type";

async function fetchBannerById(bannerId: number) {
  // API returns the banner object directly, e.g.
  // { id, imageUrl, name, url, position, createdAt }
  const banner = await http<Banner>(`banners/${bannerId}`);
  return banner ?? null;
}

export function useBannerById(bannerId: number) {
  return useQuery({
    queryKey: ["banners-items", bannerId],
    queryFn: () => fetchBannerById(bannerId),
    enabled: !!bannerId,
  });
}