import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Pencil, Search, Trash } from "lucide-react";
import { useCrewList } from "../../services/crews/use-crew-list";
import { useEffect, useMemo, useState } from "react";
import { CrewFormModal } from "./components/CrewFormModal";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useDeleteCrewById } from "../../services/crews/use-crew-delete";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Crew } from "./type";
import { useSearchParams } from "react-router";

export default function ListCrew() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();
  const [selectedCrew, setSelectedCrew] = useState({});
  const [crewInputTerm, setCrewInputTerm] = useState("");
  const [openCrewModal, setOpenCrewModal] = useState(false);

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
  const { getDataTableProps, refetch } = useCrewList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const { mutate: deleteCrewById } = useDeleteCrewById();

  const seeOnly = !permissions?.includes("crew.create");

  const onDeleteItem = (id: number) => {
    if (!id) return;
    setSelectedId(id);
    setIsOpenDeleteModal(true);
  };

  const onAddCrew = () => {
    setOpenCrewModal(true);
  };

  const handleChangeCrew = (e: React.ChangeEvent<HTMLInputElement>) => {
    setCrewInputTerm(e.target.value);
  };

  const handleSubmitDelete = () => {
    if (!selectedId) return;
    setIsDeleting(true);
    deleteCrewById(selectedId, {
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

        if (crewInputTerm.trim()) {
          if (prevQ !== crewInputTerm) {
            params.set("q", crewInputTerm);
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
  }, [crewInputTerm]);

  useEffect(() => {
    setCrewInputTerm(qParam);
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
      render: (_row: Crew, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "name",
      label: "Nama Tour Leader",
      // sortable: true,
      render: (row: Crew) => (
        <div className="flex items-center gap-3">
          <img src={row.photo ?? "images/user/default.png"} className="rounded-full w-8 h-8" />
          <span>{row?.name}</span>
        </div>
      ),
    },
    {
      key: "phone",
      label: "Nomor Handphone",
      // sortable: true,
    },
    {
      key: "email",
      label: "Alamat Email",
      render: (row: Crew) => (
        <div className="flex items-center">
          <p>{row.email ? row.email : "-"}</p>
        </div>
      ),
      // sortable: true,
    },
    {
      key: "type",
      label: "Team Status",
      sortable: true,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: Crew) => (
        <div className="flex items-center gap-4">
          <Button
            onClick={() => {
              setOpenCrewModal(true);
              setSelectedCrew(row);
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
      <PageMeta title="Crew - Travel Buddies Admin Panel" description="Manage our crew here" />
      <PageBreadcrumb
        pageTitle="Daftar Crew"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={crewInputTerm} placeholder="Cari nama crew" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeCrew} />
            </div>

            <Button variant="outline-blue" onClick={onAddCrew} className={`w-56`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
              Crew
            </Button>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5 px-5 w-full">
        <div className="flex flex-col w-full items-center gap-4">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={crewInputTerm} placeholder="Cari nama crew" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeCrew} />
          </div>

          <Button variant="outline-blue" onClick={onAddCrew} className={`w-full`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
            Crew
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

      <CrewFormModal
        seeOnly={seeOnly}
        selectedCrew={selectedCrew}
        isOpen={openCrewModal}
        handleCloseModal={() => {
          setOpenCrewModal(false);
          setSelectedCrew({});
        }}
        refetch={refetch}
      />

      <DeleteModal isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} />
    </>
  );
}
