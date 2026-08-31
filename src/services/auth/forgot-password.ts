import { http } from "../../utils/http";

export const forgotPasswordAgent = async (email: string) => {
  const data = await http<any>("/auth/agent/forgot-password", {
    method: "POST",
    data: { email },
  });
  return data;
};

export const verifyOtpAgent = async (payload: { email: string; otp: string }) => {
  const data = await http<any>("/auth/agent/verify-otp", {
    method: "POST",
    data: payload,
  });
  return data;
};

export const resetPasswordWithOtpAgent = async (payload: {
  email: string;
  otp: string;
  newPassword: string;
}) => {
  const data = await http<any>("/auth/agent/reset-password-with-otp", {
    method: "POST",
    data: payload,
  });
  return data;
};
