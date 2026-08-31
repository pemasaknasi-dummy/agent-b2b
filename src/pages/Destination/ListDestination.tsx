import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Eye, Search, Trash } from "lucide-react";
import { Link, useNavigate, useSearchParams } from "react-router";
import { useDestinationList } from "../../services/destinations/use-destination-list";
import { useEffect, useMemo, useState } from "react";
import { useDeleteDestinationById } from "../../services/destinations/use-destination-delete";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { DeleteDestinationModal } from "./DeleteDestinationModal";
import { DestinationList } from "./type";

export default function ListDestination() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  const [destinationInputTerm, setDestinationInputTerm] = useState("");
  const [selectedDestination, setSelectedDestination] = useState<Partial<DestinationList>>({});
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const { mutate: deleteDestinationByID } = useDeleteDestinationById();
  const [isDeleting, setIsDeleting] = useState(false);
  const seeOnly = !permissions?.includes("destination.create");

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

  const { getDataTableProps } = useDestinationList(queryParams);
  const { data, pagination, total, pageCount, onPaginationChange } = getDataTableProps();
  const navigate = useNavigate();

  const onDeleteItem = (row: DestinationList) => {
    setSelectedDestination(row);
    setIsOpenDeleteModal(true);
  };

  const handleChangeDestination = (e: React.ChangeEvent<HTMLInputElement>) => {
    setDestinationInputTerm(e.target.value);
  };

  const handleSubmitDelete = () => {
    if (!selectedDestination?.id) return;
    setIsDeleting(true);
    deleteDestinationByID(selectedDestination?.id, {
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

        if (destinationInputTerm.trim()) {
          if (prevQ !== destinationInputTerm) {
            params.set("q", destinationInputTerm);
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
  }, [destinationInputTerm]);

  useEffect(() => {
    setDestinationInputTerm(qParam);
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
      render: (_row: DestinationList, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "image",
      label: "Gambar",
      render: (row: DestinationList) => {
        return (
          <div className="w-[100px]">
            <img className="rounded-lg object-fit max-w-[100px]" src={row.image ?? "/images/empty_image.webp"} />
          </div>
        );
      },
    },
    {
      key: "title",
      label: "Nama Destinasi",
      // sortable: true,
    },
    {
      key: "description",
      label: "Deskripsi",
      // sortable: true,
      render: (row: DestinationList) => <>{row?.description ? row.description.length > 50 ? `${row.description.slice(0, 50)}...` : row.description : <p>-</p>}</>,
    },
    {
      key: "categories",
      label: "Kategori",
      // sortable: true,
      render: (row: DestinationList) => (
        <>
          {row?.categories?.map((cat: any, i: number) => (
            <span key={cat.id || i}>
              {cat.name}
              {i < row.categories.length - 1 ? ", " : ""}
            </span>
          ))}
        </>
      ),
    },
    {
      key: "statusPublish",
      label: "Status",
      sortable: true,
      render: (row: DestinationList) => <div>{row?.statusPublish === "published" ? <span className="text-green-500">Published</span> : <span className="text-red-500">Draft</span>}</div>,
    },

    {
      key: "action",
      label: "Aksi",
      render: (row: DestinationList) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/destination/${row?.id}`)} variant="black">
            <Eye width={15} height={15} /> Lihat
          </Button>
          <Button disabled={seeOnly} onClick={() => onDeleteItem(row)} variant="outline">
            <Trash width={15} height={15} color="red" />
            Hapus
          </Button>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="Trip - Travel Buddies Admin Panel" description="Manage our trip here" />
      <PageBreadcrumb
        pageTitle="Daftar Destinasi"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={destinationInputTerm} placeholder="Cari nama destinasi" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeDestination} />
            </div>
            <Link to="new">
              <Button variant="outline-blue" className={`w-56`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
                Tambah Destinasi
              </Button>
            </Link>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5">
        <div className="flex flex-col w-full gap-4 px-5">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={destinationInputTerm} placeholder="Cari nama destinasi" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeDestination} />
          </div>
          <Link to="new" className="w-full">
            <Button variant="outline-blue" className={`w-56 w-full`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
              Tambah Destinasi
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
      {(selectedDestination?.trips?.length ?? 0) > 0 ? <DeleteDestinationModal destination={selectedDestination} isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} /> : <DeleteModal isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} />}
    </>
  );
}
