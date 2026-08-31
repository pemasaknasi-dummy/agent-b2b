import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Pencil, Search, Trash } from "lucide-react";
import { useAgentUserList } from "../../services/agent-users/use-agent-user-list";
import { AgentUserFormModal } from "./components/AgentUserFormModal";
import { useEffect, useMemo, useState } from "react";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useDeleteAgentUserById } from "../../services/agent-users/use-agent-user-delete";
import { AgentUser } from "./type";
import { useSearchParams } from "react-router";

export const renderRole = (role: string) => {
  switch (role) {
    case "super_admin":
      return "Super Admin";
    case "agent_manager":
      return "Agent Manager";
    case "agent_staff":
      return "Agent Staff";
    default:
      return role || "-";
  }
};

export default function ListAgentUser() {
  const [searchParams, setSearchParams] = useSearchParams();
  const [selectedUser, setSelectedUser] = useState({});
  const [userInputTerm, setUserInputTerm] = useState("");
  const [openUserModal, setOpenUserModal] = useState(false);

  const qParam = searchParams.get("q") ?? "";
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);
  const queryParams = useMemo(
    () => ({
      q: qParam,
      pageIndex: pageIndex,
    }),
    [qParam, pageIndex],
  );
  const { getDataTableProps, refetch } = useAgentUserList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const { mutate: deleteUserById } = useDeleteAgentUserById();

  const onDeleteItem = (id: number) => {
    setSelectedId(id);
    setIsOpenDeleteModal(true);
  };

  const onAddUser = () => {
    setOpenUserModal(true);
  };

  const handleChangeUser = (e: React.ChangeEvent<HTMLInputElement>) => {
    setUserInputTerm(e.target.value);
  };

  const handleSubmitDelete = () => {
    if (!selectedId) return;
    setIsDeleting(true);
    deleteUserById(selectedId, {
      onSuccess: () => {
        setIsDeleting(false);
        setIsOpenDeleteModal(false);
      },
      onError: () => {
        setIsDeleting(false);
      },
    });
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (userInputTerm.trim()) {
          if (prevQ !== userInputTerm) {
            params.set("q", userInputTerm);
            params.set("page", "1");
          }
        } else {
          if (prevQ) {
            params.delete("q");
            params.set("page", "1");
          }
        }

        return params;
      });
    }, 1000);

    return () => clearTimeout(delayDebounce);
  }, [userInputTerm]);

  useEffect(() => {
    setUserInputTerm(qParam);
  }, []);

  const handlePaginationChange = (updater: any) => {
    const next = typeof updater === "function" ? updater(pagination) : updater;

    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      const currentPage = Number(params.get("page") ?? 1);

      if (currentPage !== next.pageIndex + 1) {
        params.set("page", String(next.pageIndex + 1));
      }

      return params;
    });

    onPaginationChange(next);
  };

  useEffect(() => {
    const urlPage = Number(searchParams.get("page") ?? 1);
    const nextPageIndex = Math.max(urlPage - 1, 0);

    if (pagination.pageIndex !== nextPageIndex) {
      onPaginationChange({
        ...pagination,
        pageIndex: nextPageIndex,
      });
    }
  }, [searchParams]);

  const columns = [
    {
      key: "no",
      label: "No.",
      render: (_row: AgentUser, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "name",
      label: "Nama",
    },
    {
      key: "email",
      label: "Email",
    },
    {
      key: "role.name",
      label: "Role",
      render: (row: AgentUser) => <div>{renderRole(row.role?.name)}</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: any) => (
        <div className="flex items-center gap-4">
          <Button
            onClick={() => {
              setOpenUserModal(true);
              setSelectedUser(row);
            }}
            variant="outline"
          >
            <Pencil width={15} height={15} /> Edit
          </Button>
          <Button onClick={() => onDeleteItem(row?.id)} variant="outline">
            <Trash width={15} height={15} color="red" />
            Hapus
          </Button>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="Agent User - Agent Panel" description="Manage agent users" />
      <PageBreadcrumb
        pageTitle="Daftar Agent User"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={userInputTerm} placeholder="Cari nama agent user" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeUser} />
            </div>

            <Button variant="outline-blue" onClick={onAddUser} className={`w-56`} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
              Agent User
            </Button>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5 w-full">
        <div className="flex flex-col items-center w-full gap-4 px-5">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={userInputTerm} placeholder="Cari nama agent user" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeUser} />
          </div>

          <Button variant="outline-blue" onClick={onAddUser} className={`w-full`} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
            Agent User
          </Button>
        </div>
      </div>

      <div className="space-y-6">
        <GlobalTable
          columns={columns}
          data={data}
          rowKey={(row) => row.id}
          pagination={{
            pageIndex: pageIndex,
            pageSize: pagination.pageSize,
            total: total,
            pageCount: pageCount,
            onPaginationChange: handlePaginationChange,
          }}
        />
      </div>

      <AgentUserFormModal
        seeOnly={false}
        selectedUser={selectedUser}
        isOpen={openUserModal}
        handleCloseModal={() => {
          setOpenUserModal(false);
          setSelectedUser({});
        }}
        refetch={refetch}
      />

      <DeleteModal isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} />
    </>
  );
}
