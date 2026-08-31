import { useQuery } from "@tanstack/react-query";
import { http } from "../../utils/http";

async function fetchFeedbackById(feedbackId: number) {
  const { data } = await http(`feedback/${feedbackId}`);
  return data ?? null;
}

export function useBannerById(feedbackId: number) {
  return useQuery({
    queryKey: ["feedbacks-items", feedbackId],
    queryFn: () => fetchFeedbackById(feedbackId),
    enabled: !!feedbackId,
  });
}
