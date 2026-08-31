import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import { Search, Eye, Trash } from "lucide-react";
import Button from "../../components/ui/button/Button";
import GlobalTable from "../../components/tables/GlobalTable";
import { useAdditionalList } from "../../services/additionals/use-additionals-list";
import React, { useEffect, useMemo, useState } from "react";
import { AdditionalFormModal } from "./components/AdditionalFormModal";
import { useDeleteAdditionalById } from "../../services/additionals/use-additionals-delete";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Additional } from "./type";
import { useSearchParams } from "react-router";

export default function ListAdditional() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  // STATE Search
  const [additionalInputTerm, setAdditionalInputTerm] = useState("");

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

  // GET Data
  const { getDataTableProps, refetch } = useAdditionalList(queryParams);
  const { data, pagination, total, pageCount, onPaginationChange } = getDataTableProps();

  // STATE Form Modal
  const [openModal, setOpenModal] = useState<boolean>(false);
  const [selectedAdditional, setSelectedAdditional] = useState<Partial<Additional>>({});

  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const { mutate: deleteAdditionalById } = useDeleteAdditionalById();
  const seeOnly = !permissions?.includes("additional.create");

  const handleOpenModalDetail = (row: Additional) => {
    setOpenModal(true);
    setSelectedAdditional(row);
  };

  const onDeleteItem = (id: number) => {
    setSelectedId(id);
    setIsOpenDeleteModal(true);
  };

  const handleChangeAdditional = (e: React.ChangeEvent<HTMLInputElement>) => {
    setAdditionalInputTerm(e.target.value);
  };

  const handleSubmitDelete = () => {
    if (!selectedId) return;
    setIsDeleting(true);
    deleteAdditionalById(selectedId, {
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

        if (additionalInputTerm.trim()) {
          if (prevQ !== additionalInputTerm) {
            params.set("q", additionalInputTerm);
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
  }, [additionalInputTerm]);

  useEffect(() => {
    setAdditionalInputTerm(qParam);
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
      render: (_row: Additional, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "name",
      label: "Nama Additional",
      // sortable: true,
    },
    {
      key: "unit",
      label: "Satuan",
      // sortable: true,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: Additional) => {
        return (
          <div className="flex items-center gap-4">
            <Button onClick={() => handleOpenModalDetail(row)} variant="black">
              <Eye width={15} height={15} /> <span className="hidden sm:block">Lihat</span>
            </Button>

            <Button disabled={seeOnly} onClick={() => onDeleteItem(row?.id)} variant="outline">
              <Trash width={15} height={15} color="red" />
              <span className="hidden sm:block">Hapus</span>
            </Button>
          </div>
        );
      },
    },
  ];

  return (
    <>
      <PageMeta title="Additional - Travel Buddies Admin Panel" description="Manage additional items" />

      {/* Header */}
      <PageBreadcrumb
        pageTitle="Daftar Item Tambahan"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={additionalInputTerm} onChange={handleChangeAdditional} placeholder="Cari nama item" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" />
            </div>

            <Button
              variant="outline-blue"
              onClick={() => {
                (setSelectedAdditional({}), setOpenModal(true));
              }}
              className={`w-56`}
              disabled={seeOnly}
              startIcon={<img src="/images/icons/plus.svg" alt="plus" />}
            >
              Item Baru
            </Button>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5">
        <div className="flex flex-col items-center gap-4 px-5">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={additionalInputTerm} onChange={handleChangeAdditional} placeholder="Cari nama item" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" />
          </div>

          <Button
            variant="outline-blue"
            onClick={() => {
              (setSelectedAdditional({}), setOpenModal(true));
            }}
            className={`w-full `}
            disabled={seeOnly}
            startIcon={<img src="/images/icons/plus.svg" alt="plus" />}
          >
            Item Baru
          </Button>
        </div>
      </div>

      {/* Table */}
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

      <AdditionalFormModal
        seeOnly={seeOnly}
        selectedAdditional={selectedAdditional}
        isOpen={openModal}
        handleCloseModal={() => {
          (setOpenModal(false), setSelectedAdditional({}));
        }}
        refetch={refetch}
      />
      <DeleteModal isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} />
    </>
  );
}
