import { useEffect, useState } from "react";
import { useParams, useNavigate } from "react-router";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import Button from "../../components/ui/button/Button";
import Checkbox from "../../components/form/input/Checkbox";
import { useRoleById } from "../../services/roles/use-role-detail";
import { useUpdateRolePermissions } from "../../services/roles/use-role-update-permissions";
import { renderRole } from "../User/ListUser";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { ArrowLeft, Save } from "lucide-react";
import { useAuth } from "../../context/AuthContext";

export default function EditRolePermissions() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();
  const { user } = useAuth();

  // Redirect if user is not root (roleId !== 1)
  useEffect(() => {
    if (user && user.roleId !== 1) {
      navigate("/", { replace: true });
    }
  }, [user, navigate]);
  const roleId = id ? parseInt(id) : 0;

  const { data: roleData, isLoading } = useRoleById(roleId);
  const { mutate: updatePermissions, isPending } = useUpdateRolePermissions();

  const [selectedPermissions, setSelectedPermissions] = useState<string[]>([]);

  const seeOnly = !permissions?.includes("user.update");

  // Initialize selected permissions when data loads
  useEffect(() => {
    if (roleData?.assignedPermissions) {
      setSelectedPermissions(roleData.assignedPermissions);
    }
  }, [roleData]);

  // Group permissions by module
  const groupedPermissions =
    roleData?.allPermissions.reduce(
      (acc, permission) => {
        const [module] = permission.key.split(".");
        if (!acc[module]) {
          acc[module] = [];
        }
        acc[module].push(permission);
        return acc;
      },
      {} as Record<string, typeof roleData.allPermissions>,
    ) || {};

  const handlePermissionToggle = (permissionKey: string, checked: boolean) => {
    if (checked) {
      setSelectedPermissions((prev) => [...prev, permissionKey]);
    } else {
      setSelectedPermissions((prev) => prev.filter((key) => key !== permissionKey));
    }
  };

  const handleSelectAllModule = (module: string, checked: boolean) => {
    const modulePermissions = groupedPermissions[module] || [];
    const moduleKeys = modulePermissions.map((p) => p.key);

    if (checked) {
      setSelectedPermissions((prev) => {
        const newPerms = [...prev];
        moduleKeys.forEach((key) => {
          if (!newPerms.includes(key)) {
            newPerms.push(key);
          }
        });
        return newPerms;
      });
    } else {
      setSelectedPermissions((prev) => prev.filter((key) => !moduleKeys.includes(key)));
    }
  };

  const handleSelectAll = (checked: boolean) => {
    if (checked) {
      const allKeys = roleData?.allPermissions.map((p) => p.key) || [];
      setSelectedPermissions(allKeys);
    } else {
      setSelectedPermissions([]);
    }
  };

  const handleSave = () => {
    if (!roleId) return;
    updatePermissions(
      {
        roleId,
        permissionKeys: selectedPermissions,
      },
      {
        onSuccess: () => {
          navigate("/role");
        },
      },
    );
  };

  const isModuleAllSelected = (module: string) => {
    const modulePermissions = groupedPermissions[module] || [];
    return modulePermissions.length > 0 && modulePermissions.every((p) => selectedPermissions.includes(p.key));
  };

  const isModulePartiallySelected = (module: string) => {
    const modulePermissions = groupedPermissions[module] || [];
    const selectedCount = modulePermissions.filter((p) => selectedPermissions.includes(p.key)).length;
    return selectedCount > 0 && selectedCount < modulePermissions.length;
  };

  const isAllSelected = roleData?.allPermissions?.length! > 0 && roleData?.allPermissions.every((p) => selectedPermissions.includes(p.key));

  if (isLoading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="text-lg">Loading...</div>
      </div>
    );
  }

  if (!roleData) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="text-lg">Role not found</div>
      </div>
    );
  }

  return (
    <>
      <PageMeta title={`Edit Permissions - ${renderRole(roleData.name)} - Travel Buddies Admin Panel`} description="Manage role permissions" />
      <PageBreadcrumb
        pageTitle={`Kelola Permission: ${renderRole(roleData.name)}`}
        rightSlot={
          // Desktop view - hidden on mobile
          <div className="hidden sm:flex items-center gap-4">
            <Button variant="outline" onClick={() => navigate("/role")} startIcon={<ArrowLeft width={15} height={15} />}>
              Kembali
            </Button>
            <Button variant="outline-blue" onClick={handleSave} disabled={seeOnly || isPending} startIcon={<Save width={15} height={15} />}>
              {isPending ? "Menyimpan..." : "Simpan Perubahan"}
            </Button>
          </div>
        }
      />

      {/* Mobile Action Buttons - Only visible on mobile */}
      <div className="sm:hidden flex flex-col bg-white pb-5 px-5 gap-2 mb-4">
        <Button variant="outline" onClick={() => navigate("/role")} startIcon={<ArrowLeft width={15} height={15} />} className="w-full justify-center">
          Kembali
        </Button>
        <Button variant="outline-blue" onClick={handleSave} disabled={seeOnly || isPending} startIcon={<Save width={15} height={15} />} className="w-full justify-center">
          {isPending ? "Menyimpan..." : "Simpan Perubahan"}
        </Button>
      </div>

      <div className="space-y-4 sm:space-y-6">
        {/* Summary Card */}
        <div className="bg-white dark:bg-gray-800 rounded-lg shadow-sm p-4 sm:p-6 border border-gray-200 dark:border-gray-700">
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 sm:gap-4">
            <div className="flex justify-between sm:flex-col items-center sm:items-start">
              <p className="text-xs sm:text-sm text-gray-500 dark:text-gray-400">Total Permissions</p>
              <p className="text-lg sm:text-2xl font-semibold text-gray-900 dark:text-white">{roleData.allPermissions.length}</p>
            </div>
            <div className="flex justify-between sm:flex-col items-center sm:items-start">
              <p className="text-xs sm:text-sm text-gray-500 dark:text-gray-400">Assigned Permissions</p>
              <p className="text-lg sm:text-2xl font-semibold text-green-600 dark:text-green-400">{selectedPermissions.length}</p>
            </div>
            <div className="flex justify-between sm:flex-col items-center sm:items-start">
              <p className="text-xs sm:text-sm text-gray-500 dark:text-gray-400">Users with this Role</p>
              <p className="text-lg sm:text-2xl font-semibold text-gray-900 dark:text-white">{roleData.userCount}</p>
            </div>
          </div>
        </div>

        {/* Select All */}
        <div className="bg-white dark:bg-gray-800 rounded-lg shadow-sm p-4 sm:p-6 border border-gray-200 dark:border-gray-700">
          <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-0">
            <h3 className="text-base sm:text-lg font-semibold text-gray-900 dark:text-white">Select All Permissions</h3>
            <div className="w-full sm:w-auto">
              <Checkbox checked={isAllSelected!} onChange={handleSelectAll} disabled={seeOnly} label="Select All" />
            </div>
          </div>
        </div>

        {/* Permissions by Module */}
        <div className="space-y-3 sm:space-y-4">
          {Object.entries(groupedPermissions).map(([module, perms]) => {
            const moduleSelected = isModuleAllSelected(module);
            const modulePartial = isModulePartiallySelected(module);

            return (
              <div key={module} className="bg-white dark:bg-gray-800 rounded-lg shadow-sm border border-gray-200 dark:border-gray-700 overflow-hidden">
                {/* Module Header */}
                <div className="p-3 sm:p-4 border-b border-gray-200 dark:border-gray-700 bg-gray-50 dark:bg-gray-700/50">
                  <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-2">
                    <h3 className="text-base sm:text-lg font-semibold text-gray-900 dark:text-white capitalize">{module}</h3>
                    <div className="w-full sm:w-auto">
                      <Checkbox checked={moduleSelected} onChange={(checked) => handleSelectAllModule(module, checked)} disabled={seeOnly} label={`Select All ${module}`} />
                    </div>
                  </div>
                </div>

                {/* Permissions Grid - Flex Wrap */}
                <div className="p-3 sm:p-4">
                  <div className="flex flex-wrap gap-2 sm:gap-3">
                    {perms.map((permission) => {
                      const [moduleName, action] = permission.key.split(".");
                      const isChecked = selectedPermissions.includes(permission.key);

                      return (
                        <div key={permission.id} className="flex items-center bg-gray-50 sm:bg-transparent rounded-lg px-2 py-1 sm:px-0 sm:py-0">
                          <Checkbox id={`permission-${permission.id}`} checked={isChecked} onChange={(checked) => handlePermissionToggle(permission.key, checked)} disabled={seeOnly} label={`${action.charAt(0).toUpperCase() + action.slice(1)}`} className="text-xs sm:text-sm whitespace-nowrap" />
                        </div>
                      );
                    })}
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </>
  );
}
