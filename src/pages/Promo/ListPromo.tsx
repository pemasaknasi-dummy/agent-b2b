import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import { Eye, Search } from "lucide-react";
import { Link, useSearchParams } from "react-router";
import { usePromoList } from "../../services/promos/use-promo-list";
import { useEffect, useMemo, useState } from "react";
import Button from "../../components/ui/button/Button";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Promo } from "./type";
import { formatRupiah } from "../../utils/format-rupiah";
import dayjs from "dayjs";

export default function ListPromo() {
  const { permissions } = useStoredPermissions();
  const [searchParams, setSearchParams] = useSearchParams();

  // STATE Search Promo
  const [promoInputTerm, setPromoInputTerm] = useState<string>("");

  const qParam = searchParams.get("q") ?? "";
  // pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);
  const queryParams = useMemo(
    () => ({
      q: qParam,
      pageIndex,
    }),
    [qParam, pageIndex]
  );

  // GET Data Promo
  const { getDataTableProps } = usePromoList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const seeOnly = !permissions?.includes("promo.create");
  
  // onDeleteItem and delete modals moved to Detail page

  const handleSearchPromo = (e: React.ChangeEvent<HTMLInputElement>) => {
    setPromoInputTerm(e.target.value);
  };

  // handleSubmitDelete removed

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (promoInputTerm.trim()) {
          if (prevQ !== promoInputTerm) {
            params.set("q", promoInputTerm);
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
  }, [promoInputTerm]);

  useEffect(() => {
    setPromoInputTerm(qParam);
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
      render: (_row: Promo, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "name",
      label: "Nama",
      // sortable: true,
    },
    {
      key: "name",
      label: "Nama Trip",
      // sortable: true,
      render: (row: Promo) => row.isGlobalPromo ? <span className="text-blue">Semua Trip</span> : <div>{(row?.trips?.length ?? 0) > 1 ?  
        <div>
          {row?.trips?.slice(0,1).map((trip) => trip?.trip?.title).join(", ") ?? ""}{" "}
          <span className="text-brand-500">{(row?.trips?.length ?? 0) - 1}+</span>
        </div>
        : <span className="text-blue">{row?.trips?.[0]?.trip?.title}</span>}</div>,
    },
    {
      key: "periode",
      label: "Periode",
      // sortable: true,
      render: (row: Promo) => <div>{dayjs(row.usagePeriodFrom).format("YYYY-MM-DD")} ke {dayjs(row.usagePeriodTo).format("YYYY-MM-DD")}</div>,
    },

    {
      key: "used",
      label: "Terpakai",
      // sortable: true,
      render: (row: Promo) => {
        // Calculate total quotaMaximum
        let totalQuotaMaximum = 0;
        if (row.isGlobalPromo) {
           totalQuotaMaximum = row.quotaMaximum ?? 0;
        } else {
           // For trip-specific promos, sum from trip configs
           totalQuotaMaximum = row?.trips?.reduce((sum, trip) => 
             sum + (trip?.quotaMaximum ?? 0), 0) ?? 0;
        }

        const percentage = totalQuotaMaximum ? ((row?.used ?? 0) / totalQuotaMaximum) * 100 : 0;
        return ( <div className="flex items-center gap-2">
          {/* <div className="bg-gray-200 rounded-full w-24 h-3">
            <div className="bg-brand-500 rounded-full h-3" style={{ width: `${percentage}%` }}></div>
          </div> */}
          <span>{row?.used}</span>
        </div>
        );
      },
    },
    {
      key: "statusPublish",
      label: "Status",
      sortable: true,
      render: (row: Promo) => (
        <p className={`${row.statusPublish === "draft" ? "text-red-500 capitalize" : "text-green-500 capitalize"}`}>{row.statusPublish === "published" ? "Aktif" : "Tidak aktif"}</p>
      ),
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: Promo) => (
        <div className="flex items-center gap-2">
          {/* View / Detail Button */}
          <Link to={`/promo/${row?.id}/detail`}>
            <div className="border border-blue-500 rounded p-1.5 hover:bg-blue-50 transition-colors w-8 h-8 flex items-center justify-center">
              <Eye width={16} height={16} className="text-blue-500" />
            </div>
          </Link>
          
          {/* Edit Button */}
          <Link to={`/promo/${row?.id}`}>
            <div className="border border-gray-900 rounded p-1.5 hover:bg-gray-100 transition-colors w-8 h-8 flex items-center justify-center">
               {/* Using a Pencil icon if available or just reuse existing style. 
                   Assuming lucide-react has Pencil or Edit. 
                   Let's check imports first. 
               */}
               <svg 
                xmlns="http://www.w3.org/2000/svg" 
                width="16" 
                height="16" 
                viewBox="0 0 24 24" 
                fill="none" 
                stroke="currentColor" 
                strokeWidth="2" 
                strokeLinecap="round" 
                strokeLinejoin="round" 
                className="text-gray-900"
               >
                 <path d="M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z"/>
                 <path d="m15 5 4 4"/>
               </svg>
            </div>
          </Link>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="Promo - Travel Buddies Admin Panel" description="Manage our promo here" />
      {/* Header */}
      <PageBreadcrumb
        pageTitle="Daftar Promo"
        rightSlot={
          <div className="hidden sm:flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input
                type="text"
                value={promoInputTerm}
                onChange={handleSearchPromo}
                placeholder="Cari nama promo"
                className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]"
              />
            </div>

            <Link to={"new"}>
              <Button variant="outline-blue" className={`w-56`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
                Promo Baru
              </Button>
            </Link>
          </div>
        }
      />

      <div className="sm:hidden bg-white w-full pb-5">
        <div className="flex flex-col items-center w-full gap-4 px-5">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input
                type="text"
                value={promoInputTerm}
                onChange={handleSearchPromo}
                placeholder="Cari nama promo"
                className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]"
              />
            </div>

            <Link to={"new"} className="w-full">
              <Button variant="outline-blue" className={`w-full`} disabled={seeOnly} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
                Promo Baru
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
    </>
  );
}
