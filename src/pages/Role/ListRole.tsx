import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Search, Settings } from "lucide-react";
import { useRoleList } from "../../services/roles/use-role-list";
import { useEffect, useState } from "react";
import { useNavigate } from "react-router";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { renderRole } from "../User/ListUser";
import { useAuth } from "../../context/AuthContext";

export default function ListRole() {
  const { permissions } = useStoredPermissions();
  const { user } = useAuth();
  const navigate = useNavigate();
  const [roleInputTerm, setRoleInputTerm] = useState("");
  const [roleInputFinal, setRoleInputFinal] = useState("");

  const { getDataTableProps, refetch } = useRoleList({
    q: roleInputFinal,
  });
  const { data, pagination, pageCount, onPaginationChange, total } =
    getDataTableProps();

  // Redirect if user is not root (roleId !== 1)
  useEffect(() => {
    if (user && user.roleId !== 1) {
      navigate("/", { replace: true });
    }
  }, [user, navigate]);

  const seeOnly = !permissions?.includes("user.read");

  const columns = [
    {
      key: "no",
      label: "No.",
      render: (_row: any, rowIndex: number) => {
        return (
          <span>
            {pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}
          </span>
        );
      },
    },
    {
      key: "name",
      label: "Nama Role",
      render: (row: any) => <div>{renderRole(row.name)}</div>,
    },
    {
      key: "permissionCount",
      label: "Jumlah Permission",
      render: (row: any) => <div>{row.permissionCount} permissions</div>,
    },
    {
      key: "userCount",
      label: "Jumlah User",
      render: (row: any) => <div>{row.userCount} users</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: any) => (
        <div className="flex items-center gap-4">
          <Button
            onClick={() => navigate(`/role/${row?.id}/permissions`)}
            variant="outline"
            disabled={seeOnly}
          >
            <Settings width={15} height={15} /> Kelola Permission
          </Button>
        </div>
      ),
    },
  ];

  const handleChangeRole = (e: React.ChangeEvent<HTMLInputElement>) => {
    setRoleInputTerm(e.target.value);
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setRoleInputFinal(roleInputTerm);
    }, 1000); // 1000ms debounce

    return () => clearTimeout(delayDebounce);
  }, [roleInputTerm]);

  return (
    <>
      <PageMeta
        title="Role - Travel Buddies Admin Panel"
        description="Manage roles and permissions here"
      />
      <PageBreadcrumb
        pageTitle="Daftar Role"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input
                type="text"
                placeholder="Cari nama role"
                className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]"
                onChange={handleChangeRole}
              />
            </div>
          </div>
        }
      />

      <div className="sm:hidden bg-white px-5 pb-5">
        <div className="flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input
                type="text"
                placeholder="Cari nama role"
                className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]"
                onChange={handleChangeRole}
              />
            </div>
          </div>
      </div>

      <div className="space-y-6">
        <GlobalTable
          columns={columns}
          data={data}
          rowKey={(row) => row.id}
          pagination={{
            pageIndex: pagination.pageIndex,
            pageSize: pagination.pageSize,
            total: total,
            pageCount: pageCount,
            onPaginationChange: onPaginationChange,
          }}
        />
      </div>
    </>
  );
}

