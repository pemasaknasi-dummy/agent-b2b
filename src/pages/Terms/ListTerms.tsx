import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import { Eye, Search, Trash } from "lucide-react";
import { Link, useNavigate, useSearchParams } from "react-router";
import { useTermsList } from "../../services/terms/use-terms-list";
import { useEffect, useMemo, useState } from "react";
import Button from "../../components/ui/button/Button";
import { useDeleteTermsById } from "../../services/terms/use-terms-delete";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Term } from "./type";

export default function ListTerms() {
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();

  // STATE Search Terms
  const [termsInputTerm, setTermsInputTerm] = useState<string>("");

  const qParam = searchParams.get("q") ?? "";
  // pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);
  const queryParams = useMemo(
    () => ({
      q: qParam,
      pageIndex,
    }),
    [qParam, pageIndex],
  );

  // GET Data Terms
  const { getDataTableProps } = useTermsList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const [isDeleting, setIsDeleting] = useState(false);

  const { mutate: deleteTermsById } = useDeleteTermsById();

  const seeOnly = !permissions?.includes("terms.create");

  const onDeleteItem = (id: number) => {
    setSelectedId(id);
    setIsOpenDeleteModal(true);
  };

  const handleSearchTerms = (e: React.ChangeEvent<HTMLInputElement>) => {
    setTermsInputTerm(e.target.value);
  };

  const handleSubmitDelete = () => {
    if (!selectedId) return;
    setIsDeleting(true);
    deleteTermsById(selectedId, {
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

        if (termsInputTerm.trim()) {
          if (prevQ !== termsInputTerm) {
            params.set("q", termsInputTerm);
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
  }, [termsInputTerm]);

  useEffect(() => {
    setTermsInputTerm(qParam);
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
      render: (_row: Term, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "title",
      label: "Judul",
      // sortable: true,
    },
    {
      key: "content",
      label: "Konten",
      render: (row: Term) => <div className="max-w-md truncate">{row.content.length > 100 ? `${row.content.substring(0, 100)}...` : row.content}</div>,
    },
    {
      key: "version",
      label: "Versi",
      // sortable: true,
    },
    {
      key: "statusPublish",
      label: "Status",
      sortable: true,
      render: (row: Term) => <p className={`${row.statusPublish === "draft" ? "text-red-500 capitalize" : "text-green-500 capitalize"}`}>{row.statusPublish}</p>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: Term) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/terms/${row?.id}`)} variant="black">
            <Eye width={15} height={15} /> Lihat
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
      <PageMeta title="Syarat dan Kondisi - Travel Buddies Admin Panel" description="Manage terms and conditions here" />
      {/* Header */}
      <PageBreadcrumb
        pageTitle="Daftar Syarat dan Kondisi"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={termsInputTerm} onChange={handleSearchTerms} placeholder="Cari nama syarat dan kondisi" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" />
            </div>

            <Link to={"new"}>
              <Button variant="outline-blue" className={`w-56`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
                Syarat dan Kondisi Baru
              </Button>
            </Link>
          </div>
        }
      />

      <div className="sm:hidden bg-white w-full pb-5 px-5">
        <div className="flex flex-col items-center w-full gap-4">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={termsInputTerm} onChange={handleSearchTerms} placeholder="Cari nama syarat dan kondisi" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" />
          </div>

          <Link to={"new"} className="w-full">
            <Button variant="outline-blue" className={`w-full`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
              Syarat dan Kondisi Baru
            </Button>
          </Link>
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

      <DeleteModal isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} />
    </>
  );
}
