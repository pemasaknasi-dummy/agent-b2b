// services/auth/refresh.ts
import { http } from "../../utils/http";

export interface RefreshTokenDTO {
  refreshToken: string;
}

export interface RefreshResponse {
  token: string;
  refreshToken?: string;
  data?: {
    name: string;
    email: string;
    id: number;
  };
}

export async function refreshToken(
  refreshToken: string
): Promise<RefreshResponse> {
  return http("/auth/agent/refresh-token", {
    method: "POST",
    data: { refreshToken },
  });
}
