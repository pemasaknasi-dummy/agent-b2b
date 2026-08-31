import { useCallback, useMemo } from "react";
import { useAuth } from "../context/AuthContext";
import { useStoredPermissions } from "./use-stored-permissions";
import { navItems, otherItems } from "../layout/sidebarData";

export const useFilteredNavigation = () => {
  const { permissions } = useStoredPermissions();
  const { user } = useAuth();

  /**
   * Extract module name from path and return the required permission
   * Example: "/trip" -> "trip.read", "/destination" -> "destination.read"
   * Special case: "/" -> returns empty string (no permission required for dashboard)
   */
  const getRequiredPermission = useCallback((slug?: string): string => {
    // Handle root path
    if (slug === "dashboard") {
      return ""; // Dashboard doesn't require a specific permission
    }
    return `${slug}.read`;
  }, []);

  /**
   * Check if user has a permission (using permissions array directly)
   */
  const checkPermission = useCallback(
    (permission: string): boolean => {
      if (!permissions || !permission) return false;
      return permissions.includes(permission);
    },
    [permissions]
  );

  /**
   * Filter nav items and their subItems based on permissions
   * Memoized to prevent infinite re-renders
   */
  const filteredNavItems = useMemo(() => {
    return navItems
      .filter((item) => {
        // Role menu item - only show for root users (roleId === 1)
        if (item.path === "/role") {
          return user?.roleId === 1;
        }

        // If required permission is explicitly specified, check it
        // if (item.requiredPermission) {
        //   return checkPermission(item.requiredPermission);
        // }

        // For items with path, check if user has the read permission
        // if (item.path) {
        //   const permission = getRequiredPermission(item?.slug);
        //   // If permission is empty (e.g., dashboard), show it
        //   if (!permission) return true;
        //   return checkPermission(permission);
        // }

        // For items with subItems, check if any subItem is accessible
        // if (item.subItems && item.subItems.length > 0) {
        //   // Filter subItems based on permissions and check if any remain
        //   const visibleSubItems = item.subItems.filter((subItem) => {
        //     const permission = getRequiredPermission(subItem?.slug);
        //     // If permission is empty (e.g., dashboard), show it
        //     if (!permission) return true;
        //     return checkPermission(permission);
        //   });
        //   return visibleSubItems.length > 0;
        // }

        // Default: show if no path or subItems (e.g., Dashboard without specific permission)
        return true;
      })
      .map((item) => {
        // If item has subItems, filter them based on permissions
        if (item.subItems && item.subItems.length > 0) {
          const filteredSubItems = item.subItems.filter((subItem) => {
            const permission = getRequiredPermission(subItem?.slug);
            // If permission is empty (e.g., dashboard), show it
            if (!permission) return true;
            return checkPermission(permission);
          });
          return { ...item, subItems: filteredSubItems };
        }
        return item;
      });
  }, [permissions, getRequiredPermission, checkPermission, user?.roleId]);

  // Filter otherItems to only show Role for root users
  const filteredOtherItems = useMemo(() => {
    return otherItems.filter((item) => {
      // Role menu item - only show for root users (roleId === 1)
      if (item.path === "/role") {
        return user?.roleId === 1;
      }
      return true;
    });
  }, [user?.roleId]);

  return {
    filteredNavItems,
    filteredOtherItems,
  };
};
