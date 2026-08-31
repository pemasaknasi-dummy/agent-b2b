// context/AuthContext.tsx
import React, {
  createContext,
  useContext,
  ReactNode,
  useEffect,
  useState,
} from "react";
import { LoginCredentialsDTO, loginUser } from "../services/auth/login";
import { refreshToken as refreshTokenService } from "../services/auth/refresh-token";
import * as sessionService from "../utils/session";
import { useLocation, useNavigate } from "react-router-dom";
import { jwtDecode, JwtPayload } from "jwt-decode";
import toast from "react-hot-toast";
import { fetchUserPermissions } from "../services/permissions/use-permission";
import {
  storePermissions,
  clearPermissions,
} from "../utils/permission-storage";

export interface User {
  id: number;
  name: string;
  email: string;
  roleId?: number | null;
  agent?: {
    id: number;
    name: string;
    picName?: string | null;
    ownerName?: string | null;
    email?: string | null;
    picPhone?: string | null;
    address?: string | null;
    commissionPercentage: number;
    commisionPercentage: number;
    createdAt?: string | null;
  } | null;
}

interface AuthContextType {
  user: User | null;
  login: (formData: LoginCredentialsDTO) => Promise<void>;
  logout: () => Promise<void>;
  isAuth: boolean;
  getAccessToken: () => string | null;
  fetchWithAuth: (url: string, options?: RequestInit) => Promise<Response>;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: ReactNode }> = ({
  children,
}) => {
  const location = useLocation();
  const navigate = useNavigate();
  const [accessToken, setAccessToken] = useState<string | null>(() =>
    sessionService.getSession()
  );
  const [userInfo, setUserInfo] = useState<User | null>(() =>
    sessionService.getUser()
  );

  // --- Login ---
  const login = async (formData: LoginCredentialsDTO) => {
    try {
      const response = await loginUser(formData);
      const { token, refreshToken, data } = response;

      setAccessToken(token);
      setUserInfo(data);

      sessionService.setSession(token, data);
      sessionService.setRefreshToken(refreshToken); // store refresh token securely

      // Fetch and store permissions after successful login
      try {
        const permissions = await fetchUserPermissions(data.id);
        console.log(permissions, "permissions");
        if (permissions && permissions.length > 0) {
          await storePermissions(permissions);
          // Dispatch custom event to notify that permissions were stored
          window.dispatchEvent(new CustomEvent("permissions-stored"));
        }
      } catch (permError) {
        console.error("Failed to fetch permissions:", permError);
        // Don't block login if permissions fail, but log the error
      }

      toast.success("Login Berhasil!");
      const isAuthRoute = ["/login", "/forgot-password", "/reset-password", "/new-password"].includes(location.pathname);
      if (isAuthRoute || location.pathname === "/") {
        navigate("/");
      } else {
        navigate(location.pathname);
      }
    } catch (error: any) {
      toast.error(error.message, {
        position: "top-center",
      });
    }
  };

  // --- Logout ---
  const logout = async () => {
    console.log('logout')
    setAccessToken(null);
    setUserInfo(null);
    sessionService.flushSession();
    sessionService.flushRefreshToken();
    clearPermissions(); // Clear encrypted permissions
    try {
      window.sessionStorage.removeItem("createBooking_draft");
    } catch (e) {
      console.error("Failed to clear booking draft:", e);
    }
    navigate("/");
  };

  // --- Refresh access token ---
  const refreshAccessToken = async (): Promise<string | null> => {
    try {
      const refreshToken = sessionService.getRefreshToken();
      if (!refreshToken) throw new Error("No refresh token found");

      const data = await refreshTokenService(refreshToken);

      setAccessToken(data.token);
      sessionService.setSession(data.token, userInfo);

      if (data.refreshToken) sessionService.setRefreshToken(data.refreshToken);

      return data.token;
    } catch (err) {
      console.error("Refresh token failed", err);
      logout();
      return null;
    }
  };

  // --- Auto-refresh every 14 minutes ---

  useEffect(() => {
    let timeout: NodeJS.Timeout;

    const scheduleRefresh = () => {
      if (!accessToken) return;

      try {
        const decoded: JwtPayload = jwtDecode(accessToken);
        const expMs = decoded?.exp * 1000;
        const now = Date.now();
        const delay = expMs - now - 60 * 1000; // refresh 1 min before expiry

        if (delay <= 0) {
          refreshAccessToken();
        } else {
          timeout = setTimeout(refreshAccessToken, delay);
        }
      } catch (err) {
        console.error("Failed to decode JWT", err);
        refreshAccessToken();
      }
    };

    // refresh when tab becomes active again
    const handleVisibilityChange = () => {
      if (document.visibilityState === "visible") {
        const decoded: JwtPayload = jwtDecode(accessToken!);
        const expMs = decoded?.exp * 1000;
        if (Date.now() > expMs - 60 * 1000) {
          refreshAccessToken();
        }
      }
    };

    document.addEventListener("visibilitychange", handleVisibilityChange);

    scheduleRefresh();

    return () => {
      clearTimeout(timeout);
      document.removeEventListener("visibilitychange", handleVisibilityChange);
    };
  }, [accessToken]);

  // --- Fetch wrapper using access token ---
  const fetchWithAuth = async (url: string, options: RequestInit = {}) => {
    const token = accessToken || (await refreshAccessToken());
    if (!token) throw new Error("No access token available");

    const res = await fetch(url, {
      ...options,
      headers: {
        ...(options.headers || {}),
        Authorization: `Bearer ${token}`,
      },
    });

    if (res.status === 401) {
      // access token expired, try refresh
      const newToken = await refreshAccessToken();
      if (!newToken) throw new Error("Unable to refresh token");

      return fetch(url, {
        ...options,
        headers: {
          ...(options.headers || {}),
          Authorization: `Bearer ${newToken}`,
        },
      });
    }

    return res;
  };

  return (
    <AuthContext.Provider
      value={{
        user: userInfo,
        isAuth: !!accessToken,
        login,
        logout,
        getAccessToken: () => accessToken,
        fetchWithAuth,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = (): AuthContextType => {
  const context = useContext(AuthContext);
  if (!context) throw new Error("useAuth must be used within an AuthProvider");
  return context;
};
