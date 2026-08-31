import { useState, useEffect, useCallback } from "react";
import {
  getPermissions,
  hasPermission,
  hasAnyPermission,
  hasAllPermissions,
} from "../utils/permission-storage";
import { useAuth } from "../context/AuthContext";

/**
 * Hook to access stored permissions with reactive state
 */
export function useStoredPermissions() {
  const { isAuth, user } = useAuth();
  const [permissions, setPermissions] = useState<string[] | null>(null);
  const [loading, setLoading] = useState(true);

  const loadPermissions = useCallback(async () => {
    try {
      const stored = await getPermissions();
      setPermissions(stored);
    } catch (error) {
      console.error("Failed to load permissions:", error);
      setPermissions(null);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    // Load permissions on mount
    loadPermissions();
  }, [loadPermissions]);

  // Reload permissions when user logs in or user info changes
  useEffect(() => {
    if (isAuth && user) {
      // Small delay to ensure user_info is stored in localStorage
      const timer = setTimeout(() => {
        loadPermissions();
      }, 100);
      return () => clearTimeout(timer);
    } else if (!isAuth) {
      // Clear permissions when user logs out
      setPermissions(null);
      setLoading(false);
    }
  }, [isAuth, user?.id, loadPermissions]);

  // Listen for custom event when permissions are stored (after login)
  useEffect(() => {
    const handlePermissionsStored = () => {
      // Small delay to ensure user_info is available in localStorage
      setTimeout(() => {
        loadPermissions();
      }, 200);
    };

    window.addEventListener("permissions-stored", handlePermissionsStored);
    return () =>
      window.removeEventListener("permissions-stored", handlePermissionsStored);
  }, [loadPermissions]);

  const checkPermission = async (permission: string): Promise<boolean> => {
    return await hasPermission(permission);
  };

  const checkAnyPermission = async (
    permissions: string[]
  ): Promise<boolean> => {
    return await hasAnyPermission(permissions);
  };

  const checkAllPermissions = async (
    permissions: string[]
  ): Promise<boolean> => {
    return await hasAllPermissions(permissions);
  };

  return {
    permissions,
    loading,
    reloadPermissions: loadPermissions, // Expose reload function
    hasPermission: checkPermission,
    hasAnyPermission: checkAnyPermission,
    hasAllPermissions: checkAllPermissions,
    // Synchronous helpers that use the loaded permissions
    hasPermissionSync: (permission: string) => {
      if (!permissions) return false;
      return permissions.includes(permission);
    },
    hasAnyPermissionSync: (perms: string[]) => {
      if (!permissions) return false;
      return perms.some((perm) => permissions.includes(perm));
    },
    hasAllPermissionsSync: (perms: string[]) => {
      if (!permissions) return false;
      return perms.every((perm) => permissions.includes(perm));
    },
  };
}
