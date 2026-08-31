import { http } from "../../utils/http";

export const resetPasswordByToken = async (payload: { token: string; newPassword: string }) => {
  const data = await http<any>("/auth/agent/reset-password-by-token", {
    method: "POST",
    data: payload,
  });
  return data;
};
