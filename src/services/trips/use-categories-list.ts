import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { Categories } from "../../types/common";

async function fetchCategories() {
  const data = await http<Categories>(`trips/categories`);
  return data ?? null;
}

export function useCategoryList() {
  return useQuery({
    queryKey: ["category-trip"],
    queryFn: () => fetchCategories(),
    enabled: true,
  });
}
