import { useMutation } from "@tanstack/react-query";
import { httpPut } from "../../utils/http";

interface UpdateParticipantStatusParams {
  participantId: number;
  departStatus: string;
  departStatusReason?: string;
}

async function updateParticipantStatus({ participantId, departStatus, departStatusReason }: UpdateParticipantStatusParams) {
  const data = await httpPut(`bookings/participant/${participantId}/status`, {
    departStatus,
    departStatusReason,
  });
  return data;
}

export function useUpdateParticipantStatus() {
  return useMutation({
    mutationFn: updateParticipantStatus,
  });
}
