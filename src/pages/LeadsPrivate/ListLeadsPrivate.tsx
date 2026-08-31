import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Eye, Search } from "lucide-react";
import { useEffect, useMemo, useState } from "react";
import { useLeadsPrivateTrip } from "../../services/leadsPrivateTrip/use-leads-private-list";
import dayjs from "dayjs";
import { LeadsPrivate } from "./type";
import { useNavigate, useSearchParams } from "react-router";

export default function ListLeadsPrivate() {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const [leadsInputTerm, setLeadsInputTerm] = useState("");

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

  const { getDataTableProps } = useLeadsPrivateTrip(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const handleChangeLeads = (e: React.ChangeEvent<HTMLInputElement>) => {
    setLeadsInputTerm(e.target.value);
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (leadsInputTerm.trim()) {
          if (prevQ !== leadsInputTerm) {
            params.set("q", leadsInputTerm);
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
  }, [leadsInputTerm]);

  useEffect(() => {
    setLeadsInputTerm(qParam);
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
      render: (_row: LeadsPrivate, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "name",
      label: "Nama",
      render: (row: LeadsPrivate) => <div>{row.name}</div>,
    },
    {
      key: "phone",
      label: "Nomor Handphone",
      render: (row: LeadsPrivate) => <div>{row.phone}</div>,
    },
    {
      key: "email",
      label: "Alamat Email",
      render: (row: LeadsPrivate) => <div>{row.email ?? "-"}</div>,
    },
    {
      key: "destination",
      label: "Destinasi",
      render: (row: LeadsPrivate) => <div>{row.destination}</div>,
    },
    {
      key: "totalParticipant",
      label: "Peserta",
      render: (row: LeadsPrivate) => (
        <div className="">
          <p>{row?.totalParticipant || "-"}</p>
        </div>
      ),
    },
    {
      key: "createdAt",
      label: "Tanggal Dibuat",
      render: (row: LeadsPrivate) => (
        <div className="">
          <p>{dayjs(row?.createdAt).format("DD-MM-YYYY")}</p>
        </div>
      ),
    },
    {
      key: "departDate",
      label: "Tanggal Berangkat",
      render: (row: LeadsPrivate) => (
        <div className="">
          <p>{dayjs(row?.departDate).format("DD-MM-YYYY")}</p>
        </div>
      ),
    },
    {
      key: "days",
      label: "Durasi Trip",
      render: (row: LeadsPrivate) => (
        <div className="">
          <p>{row?.days ? `${row?.days} hari` : "-"}</p>
        </div>
      ),
    },
    {
      key: "note",
      label: "Catatan",
      render: (row: LeadsPrivate) => <div className="">{row?.note ? <p>{row.note.length > 20 ? row.note.substring(0, 20) + "...." : row.note}</p> : <p>-</p>}</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: LeadsPrivate) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/leads-private/${row.id}`)} variant="black">
            <Eye width={15} height={15} /> Lihat
          </Button>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="Crew - Travel Buddies Admin Panel" description="Manage our crew here" />
      <PageBreadcrumb
        pageTitle="Leads Private Trip"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={leadsInputTerm} placeholder="Cari nama leads" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeLeads} />
            </div>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5 px-5">
        <div className="sm:flex items-center gap-4">
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A]" />
            <input type="text" value={leadsInputTerm} placeholder="Cari nama leads" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeLeads} />
          </div>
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
    </>
  );
}
