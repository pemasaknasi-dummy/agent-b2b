/**
 * Permission storage service with encryption
 */

import { encrypt, decrypt } from "./encryption";

const PERMISSION_STORAGE_KEY = "encrypted_permissions";

export interface PermissionData {
  permissions: string[];
}

/**
 * Store encrypted permissions in localStorage
 */
export async function storePermissions(permissions: string[]): Promise<void> {
  try {
    const data: PermissionData = { permissions };
    const jsonData = JSON.stringify(data);
    const encrypted = await encrypt(jsonData);
    localStorage.setItem(PERMISSION_STORAGE_KEY, encrypted);
  } catch (error) {
    console.error("Failed to store permissions:", error);
    throw error;
  }
}

/**
 * Retrieve and decrypt permissions from localStorage
 */
export async function getPermissions(): Promise<string[] | null> {
  try {
    const encrypted = localStorage.getItem(PERMISSION_STORAGE_KEY);
    if (!encrypted) return null;

    // Check if user_info is available before attempting decryption
    const userInfoStr = localStorage.getItem("user_info");
    if (!userInfoStr) {
      console.warn("User info not available, cannot decrypt permissions yet");
      return null;
    }

    const decrypted = await decrypt(encrypted);
    const data: PermissionData = JSON.parse(decrypted);
    return data.permissions;
  } catch (error) {
    console.error("Failed to retrieve permissions:", error);
    // Only clear data if it's a decryption error (not a missing user_info error)
    // This prevents clearing valid data when user_info isn't loaded yet
    if (error instanceof Error && error.message.includes("decrypt")) {
      console.warn("Decryption failed, but keeping encrypted data for retry");
    }
    return null;
  }
}

/**
 * Clear permissions from localStorage
 */
export function clearPermissions(): void {
  localStorage.removeItem(PERMISSION_STORAGE_KEY);
}

/**
 * Check if user has a specific permission
 */
export async function hasPermission(permission: string): Promise<boolean> {
  const permissions = await getPermissions();
  if (!permissions) return false;
  return permissions.includes(permission);
}

/**
 * Check if user has any of the specified permissions
 */
export async function hasAnyPermission(permissions: string[]): Promise<boolean> {
  const userPermissions = await getPermissions();
  if (!userPermissions) return false;
  return permissions.some((perm) => userPermissions.includes(perm));
}

/**
 * Check if user has all of the specified permissions
 */
export async function hasAllPermissions(permissions: string[]): Promise<boolean> {
  const userPermissions = await getPermissions();
  if (!userPermissions) return false;
  return permissions.every((perm) => userPermissions.includes(perm));
}

