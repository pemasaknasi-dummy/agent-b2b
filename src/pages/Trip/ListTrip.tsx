import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import { useTripList } from "../../services/trips/use-trip-list";
import Button from "../../components/ui/button/Button";
import { Eye, Search, Trash } from "lucide-react";
import { Link, useNavigate, useSearchParams } from "react-router";
import { useEffect, useMemo, useState } from "react";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useDeleteTripById } from "../../services/trips/use-trip-delete";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { TripList } from "./type";

export default function ListTrip() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  const navigate = useNavigate();
  const [tripInputTerm, setTripInputTerm] = useState("");
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const { mutate: deleteTripById } = useDeleteTripById();
  const [isDeleting, setIsDeleting] = useState(false);

  const seeOnly = !permissions?.includes("trip.create");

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

  const { getDataTableProps } = useTripList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const onDeleteItem = (id: number) => {
    setSelectedId(id);
    setIsOpenDeleteModal(true);
  };

  const handleChangeTrip = (e: React.ChangeEvent<HTMLInputElement>) => {
    setTripInputTerm(e.target.value);
  };

  const handleSubmitDelete = () => {
    if (!selectedId) return;
    setIsDeleting(true);
    deleteTripById(selectedId, {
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

        if (tripInputTerm.trim()) {
          if (prevQ !== tripInputTerm) {
            params.set("q", tripInputTerm);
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
  }, [tripInputTerm]);

  useEffect(() => {
    setTripInputTerm(qParam);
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
      render: (_row: TripList, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "title",
      label: "Nama Trip",
      // sortable: true,
      render: (row: TripList) => <span className="line-clamp-2">{row.title}</span>,
    },
    {
      key: "subtitle",
      label: "Subtitle",
      // sortable: true,
      render: (row: TripList) => <span className="line-clamp-2">{row.subtitle}</span>,
    },
    {
      key: "location",
      label: "Lokasi",
      // sortable: true,
      render: (row: TripList) => <div className="line-clamp-2">{row?.destinations[0]?.location}</div>,
    },
    {
      key: "days",
      label: "Durasi",
      // sortable: true,
      render: (row: TripList) => (
        <div>
          {row?.days ? (
            <p>
              {" "}
              {row?.days}D{row?.days - 1}N
            </p>
          ) : (
            <p>-</p>
          )}
        </div>
      ),
    },
    {
      key: "statusPublish",
      label: "Status",
      sortable: true,
      render: (row: TripList) => <div>{row?.statusPublish === "published" ? <span className="text-green-500">Published</span> : <span className="text-red-500">Draft</span>}</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: TripList) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/trip/${row?.id}`)} variant="black">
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
      <PageMeta title="Trip - Travel Buddies Admin Panel" description="Manage our trip here" />
      <PageBreadcrumb
        pageTitle="Daftar Paket Trip"
        rightSlot={
          // Desktop view (hidden on mobile)
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-2.5 sm:py-3 px-3 sm:px-4">
              <Search className="text-[#9A9A9A] w-4 h-4 sm:w-5 sm:h-5 flex-shrink-0" />
              <input type="text" value={tripInputTerm} placeholder="Cari nama trip" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] w-full bg-transparent" onChange={handleChangeTrip} />
            </div>
            <Link to="new">
              <Button variant="outline-blue" className="w-56 justify-center" disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4 sm:w-5 sm:h-5" />}>
                Paket
              </Button>
            </Link>
          </div>
        }
      />

      {/* Mobile View */}
      <div className="sm:hidden bg-white w-full px-4 pb-4">
        <div className="flex flex-col gap-3 w-full">
          {/* Search Input - Full width on mobile */}
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A] w-4 h-4 flex-shrink-0" />
            <input type="text" value={tripInputTerm} placeholder="Cari nama trip" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] w-full bg-transparent" onChange={handleChangeTrip} />
          </div>

          {/* Button - Full width on mobile */}
          <Link to="new" className="w-full">
            <Button variant="outline-blue" className="w-full justify-center" disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />}>
              Tambah Paket Trip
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
