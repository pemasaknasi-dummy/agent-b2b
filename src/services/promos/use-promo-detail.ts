import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { Promo } from "../../pages/Promo/type";


async function fetchPromoById(promoId: number, params?: { date?: string }) {
    let url = `promos/${promoId}`;
    if (params?.date) {
        url += `?date=${params.date}`;
    }
    const data = await http<Promo>(url);
    return data ?? null;
  }
  
  export function usePromoById(promoId: number, params?: { date?: string }) {
    return useQuery({
        queryKey: ['promo-items', promoId, params?.date],
        queryFn: () => fetchPromoById(promoId, params),
        enabled: !!promoId
    }
    );
  
  }