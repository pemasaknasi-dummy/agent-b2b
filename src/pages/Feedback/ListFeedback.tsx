import { useEffect, useMemo, useState } from "react";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { CalendarIcon, CircleX, Eye, Search } from "lucide-react";
import { useFeedbackList } from "../../services/feedbacks/use-feedback-list";
import dayjs from "dayjs";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { FeedbackModal } from "./components/FeedbackModal";
import { DateRange, DayPicker } from "react-day-picker";

import "react-day-picker/dist/style.css";
import { Rating } from "../../components/ui/rating";
import { useSearchParams } from "react-router";

export default function ListFeedback() {
  const [searchParams, setSearchParams] = useSearchParams();

  const [selectedFeedback, setSelectedFeedback] = useState({});
  const [openFeedbackModal, setOpenFeedbackModal] = useState(false);

  // DATE STATE
  const [dateFilter, setDateFilter] = useState<DateRange | undefined>(undefined);
  const [month, setMonth] = useState<Date>(new Date());
  const startDate = dateFilter?.from ? dateFilter?.from.toLocaleDateString("id-ID") : ""; // dd/mm/yyyy
  const endDate = dateFilter?.to ? dateFilter?.to.toLocaleDateString("id-ID") : "";

  const [feedbackInputTerm, setFeedbackInputTerm] = useState("");

  const qParam = searchParams.get("q") ?? "";
  // pagination
  const urlPage = Number(searchParams.get("page") ?? 1);
  const pageIndex = Math.max(urlPage - 1, 0);
  // Date
  const startDateParam = searchParams.get("startDate");
  const endDateParam = searchParams.get("endDate");

  const queryParams = useMemo(
    () => ({
      q: qParam,
      startDate: startDateParam,
      endDate: endDateParam,
      pageIndex,
    }),
    [qParam, startDateParam, endDateParam, pageIndex],
  );

  const { getDataTableProps } = useFeedbackList(queryParams);
  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const handleChangeFeedback = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFeedbackInputTerm(e.target.value);
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      setSearchParams((prev) => {
        const params = new URLSearchParams(prev);
        const prevQ = params.get("q") ?? "";

        if (feedbackInputTerm.trim()) {
          if (prevQ !== feedbackInputTerm) {
            params.set("q", feedbackInputTerm);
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
  }, [feedbackInputTerm]);

  useEffect(() => {
    setFeedbackInputTerm(qParam);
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

  // HANDLE CALENDAR MONTH
  useEffect(() => {
    if (startDateParam && endDateParam) {
      setDateFilter({
        from: new Date(startDateParam),
        to: new Date(endDateParam),
      });
      setMonth(new Date(startDateParam));
    }
  }, []);

  const deleteFilterDate = () => {
    setDateFilter(undefined);

    setSearchParams((prev) => {
      const params = new URLSearchParams(prev);
      params.delete("startDate");
      params.delete("endDate");
      params.set("page", "1");
      return params;
    });
  };

  const columns = [
    {
      key: "no",
      label: "No.",
      render: (_row: any, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "averageRating",
      label: "Avg Rating",
      // sortable: true,
      render: (row: any) => {
        return (
          <div className="flex items-start flex-col gap-2">
            <span className="font-bold text-xl text-black">{row?.averageRating}</span>
            <Rating readonly value={row?.averageRating} />
          </div>
        );
      },
    },
    {
      key: "trip.title",
      label: "Destinasi",
      // sortable: true,
      render: (row: any) => {
        return row?.trip?.title;
      },
    },
    {
      key: "crews",
      label: "Nama TL",
      // sortable: true,
      render: (row: any) => <div className="flex items-center gap-2">{row?.crews?.length > 0 ? (row?.crews?.length > 1 ? `${row?.crews[0]?.name} ...` : row?.crews[0]?.name) : "-"}</div>,
    },
    {
      key: "picName",
      label: "Nama PIC",
      // sortable: true,
      render: (row: any) => {
        return row.picName;
      },
    },
    {
      key: "type",
      label: "Source",
      // sortable: true,
      render: (row: any) => {
        return row.type === "app" ? "App" : "Non-App";
      },
    },
    {
      key: "tripDate.date",
      label: "Tanggal Trip",
      // sortable: true,
      render: (row: any) => <div>{dayjs(row?.tripDate.date).format("DD-MM-YYYY")}</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: any) => (
        <div className="flex items-center gap-4">
          <Button
            onClick={() => {
              setOpenFeedbackModal(true);
              setSelectedFeedback(row);
            }}
            variant="black"
          >
            <Eye width={15} height={15} /> Lihat
          </Button>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="Feedback - Travel Buddies Admin Panel" description="Manage our crew here" />
      <PageBreadcrumb
        pageTitle="List Feedback"
        rightSlot={
          <div className="hidden sm:flex items-end gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" value={feedbackInputTerm} placeholder="Cari nama destinasi" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" onChange={handleChangeFeedback} />
            </div>
            <div className="flex flex-col gap-2">
              <label className="text-[14px] font-medium">Tanggal Trip</label>
              <Popover>
                <div className="relative">
                  <PopoverTrigger asChild>
                    <div className="bg-gray-50 w-[280px] flex items-center gap-2 rounded-[8px] p-3 text-[14px] border border-gray-200">
                      <CalendarIcon className="text-gray-200" />
                      <span className={`${dateFilter ? "text-black" : "text-[#9A9A9A]"}`}>{dateFilter ? `${startDate} - ${endDate}` : "dd/mm/yyyy - dd-mm-yyyy"}</span>
                    </div>
                  </PopoverTrigger>

                  <button onClick={deleteFilterDate} className="absolute top-1/2 -translate-y-1/2 right-3">
                    <CircleX size={20} className="hover:text-red-500 transition-colors duration-300 z-1" />
                  </button>
                </div>

                <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50">
                  <DayPicker
                    mode="range"
                    fromYear={2025}
                    toYear={2030}
                    captionLayout="dropdown"
                    month={month}
                    onMonthChange={setMonth}
                    selected={dateFilter}
                    onSelect={(range) => {
                      setDateFilter(range);

                      setSearchParams((prev) => {
                        const params = new URLSearchParams(prev);

                        if (range?.from && range?.to) {
                          params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
                          params.set("endDate", dayjs(range.to).format("YYYY-MM-DD"));
                          params.set("page", "1"); // reset ke page 1 saat filter berubah
                        } else {
                          params.delete("startDate");
                          params.delete("endDate");
                        }

                        return params;
                      });

                      if (range?.from) setMonth(range.from);
                    }}
                  />
                </PopoverContent>
              </Popover>
            </div>
          </div>
        }
      />

      <div className="sm:hidden bg-white pb-5 w-full px-4">
        <div className="flex flex-col items-center gap-4 w-full">
          {/* Search Input - Full width dengan icon yang proporsional */}
          <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
            <Search className="text-[#9A9A9A] w-5 h-5 flex-shrink-0" />
            <input type="text" value={feedbackInputTerm} placeholder="Cari nama destinasi" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A] w-full bg-transparent" onChange={handleChangeFeedback} />
          </div>

          {/* Date Filter - Full width dengan popover yang responsif */}
          <div className="flex flex-col gap-2 w-full">
            <label className="text-[14px] font-medium text-left">Tanggal Trip</label>
            <Popover>
              <div className="relative w-full">
                <PopoverTrigger asChild>
                  <div className="bg-gray-50 w-full flex items-center gap-2 rounded-[8px] p-3 text-[14px] border border-gray-200 cursor-pointer">
                    <CalendarIcon className="text-gray-200 w-5 h-5 flex-shrink-0" />
                    <span className={`truncate flex-1 text-left ${dateFilter ? "text-black" : "text-[#9A9A9A]"}`}>{dateFilter ? `${startDate} - ${endDate}` : "dd/mm/yyyy - dd-mm-yyyy"}</span>
                  </div>
                </PopoverTrigger>

                {/* Clear Date Button */}
                <button onClick={deleteFilterDate} className="absolute top-1/2 -translate-y-1/2 right-3 p-1 hover:bg-gray-200 rounded-full transition-colors">
                  <CircleX size={18} className="hover:text-red-500 transition-colors duration-300" />
                </button>
              </div>

              {/* Popover Content - Responsif untuk mobile */}
              <PopoverContent align="center" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50 w-[calc(100vw-32px)] max-w-[350px]">
                <DayPicker
                  mode="range"
                  fromYear={2025}
                  toYear={2030}
                  captionLayout="dropdown"
                  month={month}
                  onMonthChange={setMonth}
                  selected={dateFilter}
                  onSelect={(range) => {
                    setDateFilter(range);

                    setSearchParams((prev) => {
                      const params = new URLSearchParams(prev);

                      if (range?.from && range?.to) {
                        params.set("startDate", dayjs(range.from).format("YYYY-MM-DD"));
                        params.set("endDate", dayjs(range.to).format("YYYY-MM-DD"));
                        params.set("page", "1"); // reset ke page 1 saat filter berubah
                      } else {
                        params.delete("startDate");
                        params.delete("endDate");
                      }

                      return params;
                    });

                    if (range?.from) setMonth(range.from);
                  }}
                  className="w-full"
                />
              </PopoverContent>
            </Popover>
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
      <FeedbackModal isOpen={openFeedbackModal} selectedFeedback={selectedFeedback} handleCloseModal={() => setOpenFeedbackModal(false)} />
    </>
  );
}
