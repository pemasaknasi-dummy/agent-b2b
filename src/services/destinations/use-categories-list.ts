import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";
import { Categories } from "../../types/common";

async function fetchCategories() {
  const data = await http<Categories>(`destinations/categories`);
  return data ?? null;
}

export function useCategoryList() {
  return useQuery({
    queryKey: ["category-destination"],
    queryFn: () => fetchCategories(),
    enabled: true,
  });
}
