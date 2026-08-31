/* eslint-disable @typescript-eslint/no-explicit-any */

const ACCESS_TOKEN_KEY = "session";
const REFRESH_TOKEN_KEY = "refresh_token";
const USER_KEY = "user_info";

// --- Access Token ---
export function getSession(): string | null {
  return window.localStorage.getItem(ACCESS_TOKEN_KEY);
}

export function setSession(token: string, user: any) {
  window.localStorage.setItem(ACCESS_TOKEN_KEY, token);
  window.localStorage.setItem(USER_KEY, JSON.stringify(user));
}

export function flushSession() {
  window.localStorage.removeItem(ACCESS_TOKEN_KEY);
  window.localStorage.removeItem(USER_KEY);
}

// --- Refresh Token ---
export function getRefreshToken(): string | null {
  return window.localStorage.getItem(REFRESH_TOKEN_KEY);
}

export function setRefreshToken(token: string) {
  window.localStorage.setItem(REFRESH_TOKEN_KEY, token);
}

export function flushRefreshToken() {
  window.localStorage.removeItem(REFRESH_TOKEN_KEY);
}

// --- User Info ---
export function getUser(): any {
  const user = window.localStorage.getItem(USER_KEY);
  return user ? JSON.parse(user) : null;
}

export function flushAll() {
  flushSession();
  flushRefreshToken();
}
