import { http } from "../../utils/http";

export const setNewPassword = async (payload: { token: string; newPassword: string }) => {
  const data = await http<any>("/auth/agent/set-password", {
    method: "POST",
    data: payload
  });
  return data;
};
