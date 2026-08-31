import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Pencil, Search, Trash } from "lucide-react";
import { useUserList } from "../../services/users/use-user-list";
import { UserFormModal } from "./components/UserFormModal";
import { useEffect, useMemo, useState } from "react";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useDeleteUserById } from "../../services/users/use-user-delete";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { InternalUser } from "./type";
import { useSearchParams } from "react-router";

export const renderRole = (role: string) => {
  switch (role) {
    case "cpo":
      return "Chief People Officer";
    case "coo":
      return "Chief Operational Officer";
    case "tc":
      return "Travel Consultant";
    case "spv-tc":
      return "Supervisor Travel Consultant";
    case "cso":
      return "Chief Sales Officer";
    case "cmo":
      return "Chief Marketing Officer";
    case "ceo":
      return "Chief Executive Officer";
    case "cfo":
      return "Chief Finance Officer";
    case "root":
      return "Super Admin";

    default:
      return "-";
  }
};

export default function ListUser() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  const [selectedUser, setSelectedUser] = useState({});
  const [userInputTerm, setUserInputTerm] = useState("");
  const [openUserModal, setOpenUserModal] = useState(false);

  const qParam = searchParams.get("q") ?? "";
  // pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);
  const queryParams = useMemo(
    () => ({
      q: qParam,
      pageIndex: pageIndex,
    }),
    [qParam, pageIndex],
  );
  const { getDataTableProps, refetch } = useUserList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const { mutate: deleteUserById } = useDeleteUserById();
  const seeOnly = !permissions?.includes("user.create");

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
    }, 1000); // 1000ms debounce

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
      render: (_row: InternalUser, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "name",
      label: "Nama",
      // sortable: true,
    },
    {
      key: "email",
      label: "Email",
      // sortable: true,
    },

    {
      key: "role.name",
      label: "Role",
      // sortable: true,
      render: (row: InternalUser) => <div>{renderRole(row.role.name)}</div>,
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
          <Button disabled={seeOnly} onClick={() => onDeleteItem(row?.id)} variant="outline">
            <Trash width={15} height={15} color="red" />
            Hapus
          </Button>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="User - Travel Buddies Admin Panel" description="Manage our user here" />
      <PageBreadcrumb
        pageTitle="Daftar User"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={userInputTerm} placeholder="Cari nama user" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeUser} />
            </div>

            <Button variant="outline-blue" onClick={onAddUser} className={`w-56`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
              User
            </Button>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5 w-full">
        <div className="flex flex-col items-center w-full gap-4 px-5">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={userInputTerm} placeholder="Cari nama user" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeUser} />
          </div>

          <Button variant="outline-blue" onClick={onAddUser} className={`w-full`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
            User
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

      <UserFormModal
        seeOnly={seeOnly}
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
