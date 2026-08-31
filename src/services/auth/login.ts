import { http } from "../../utils/http";

export interface LoginCredentialsDTO {
  email: string;
  password: string;
}

export async function loginUser(formData: LoginCredentialsDTO) {
  return http("/auth/agent/login", {
    data: {
      email: formData.email,
      password: formData.password,
    },
  });
}
