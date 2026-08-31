import { CheckIcon, ChevronDownIcon, ChevronLeft, ChevronRight, ChevronsUpDown, ChevronUp } from "lucide-react";
import Button from "../ui/button/Button";
import { Table, TableBody, TableCell, TableHeader, TableRow } from "../ui/table";
import * as Select from "@radix-ui/react-select";
import { useState, useMemo } from "react";

interface Column<T> {
  key: keyof T | string;
  label: string;
  className?: string;
  render?: (row: T, index: number) => React.ReactNode;
  sortable?: boolean;
}

interface PaginationProps {
  pageIndex: number;
  pageSize: number;
  total: number;
  pageCount: number;
  onPaginationChange: (pagination: { pageIndex: number; pageSize: number }) => void;
}

interface GlobalTableProps<T> {
  columns: Column<T>[];
  data: T[];
  rowKey: (row: T) => string | number;
  pagination?: PaginationProps;
  onSortChange?: (sort: { key: string; direction: "asc" | "desc" | null }) => void; // optional external handler
  rowClassName?: (row: T, index: number) => string; // optional row className generator
  headerRowClassName?: string; // optional header row className
}

export default function GlobalTable<T>({ columns, data, rowKey, pagination, onSortChange, rowClassName, headerRowClassName }: GlobalTableProps<T>) {
  const hasPagination = !!pagination;

  // --- Sorting state ---
  const [sortKey, setSortKey] = useState<string | null>(null);
  const [sortDirection, setSortDirection] = useState<"asc" | "desc" | null>(null);

  const handleSort = (key: string) => {
    let nextDirection: "asc" | "desc" | null = "asc";
    if (sortKey === key && sortDirection === "asc") nextDirection = "desc";
    else if (sortKey === key && sortDirection === "desc") nextDirection = null;

    setSortKey(nextDirection ? key : null);
    setSortDirection(nextDirection);

    onSortChange?.({ key, direction: nextDirection });
  };

  const isDateString = (value: any) => {
    return typeof value === "string" && /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}.\d{3}Z$/.test(value);
  };

  // Helper: safely get nested value by dot path (e.g. "trip.title")
  const getValue = (obj: any, path: string) => {
    return path.split(".").reduce((acc, key) => {
      if (acc == null) return undefined;
      return acc[key];
    }, obj);
  };

  // --- Sorted data ---
  const sortedData = useMemo(() => {
    // If onSortChange is provided, we're using backend sorting, so skip client-side sorting
    if (onSortChange) return data;

    if (!sortKey || !sortDirection) return data;

    return [...data].sort((a, b) => {
      const aValue = getValue(a, sortKey); // 👈 use helper
      const bValue = getValue(b, sortKey);

      if (aValue == null) return 1;
      if (bValue == null) return -1;

      // ✅ Handle numbers
      if (typeof aValue === "number" && typeof bValue === "number") {
        return sortDirection === "asc" ? aValue - bValue : bValue - aValue;
      }

      // ✅ Handle ISO date strings
      if (isDateString(aValue) && isDateString(bValue)) {
        const aTime = new Date(aValue).getTime();
        const bTime = new Date(bValue).getTime();
        return sortDirection === "asc" ? aTime - bTime : bTime - aTime;
      }

      // ✅ Default: compare as strings
      return sortDirection === "asc" ? String(aValue).localeCompare(String(bValue)) : String(bValue).localeCompare(String(aValue));
    });
  }, [data, sortKey, sortDirection, onSortChange]);

  // ✅ FIX: Hanya pass pageIndex dan pageSize yang diperlukan
  const handlePageChange = (newPage: number) => {
    if (!pagination) return;
    pagination.onPaginationChange({
      pageIndex: newPage,
      pageSize: pagination.pageSize,
    });
  };

  // ✅ FIX: Hanya pass pageIndex dan pageSize yang diperlukan
  const handlePageSizeChange = (newSize: number) => {
    if (!pagination) return;
    pagination.onPaginationChange({
      pageIndex: 0, // Reset ke page 1
      pageSize: newSize,
    });
  };

  return (
    <div className="overflow-hidden rounded-b-xl border border-gray-200 bg-white dark:border-white/[0.05] dark:bg-white/[0.03]">
      {/* Table Container dengan Horizontal Scroll */}
      <div className="max-w-full overflow-x-auto">
        <Table>
          {/* Header */}
          <TableHeader className="border-b border-gray-100 dark:border-white/[0.05]">
            <TableRow className={headerRowClassName}>
              {columns.map((col) => {
                return (
                  <TableCell key={col.key.toString()} isHeader className={`px-3 sm:px-5 py-3 sm:py-5 text-[14px] sm:text-[16px] font-medium text-gray-900 text-start text-theme-xs dark:text-gray-400 whitespace-nowrap ${col.className ?? ""} ${col.sortable ? "cursor-pointer select-none" : ""}`} onClick={() => col.sortable && handleSort(col.key.toString())}>
                    <div className="flex items-center gap-1 sm:gap-2">
                      <span className="truncate">{col.label}</span>
                      {col.sortable && sortKey === col.key && sortDirection && (sortDirection === "asc" ? <ChevronUp size={14} className="sm:w-4 sm:h-4 flex-shrink-0" /> : <ChevronDownIcon size={14} className="sm:w-4 sm:h-4 flex-shrink-0" />)}
                      {col.sortable && sortDirection === null && <ChevronsUpDown size={14} className="sm:w-4 sm:h-4 flex-shrink-0" />}
                    </div>
                  </TableCell>
                );
              })}
            </TableRow>
          </TableHeader>

          {/* Body */}
          <TableBody className="divide-y divide-gray-100 dark:divide-white/[0.05]">
            {!data || data.length === 0 ? (
              <TableRow>
                <TableCell className="relative h-[300px] sm:h-[550px]" colSpan={columns.length}>
                  <div className="flex flex-col items-center justify-center px-4 py-8 sm:py-12">
                    <img src="/images/icons/search-not-found.svg" alt="not-found-icons" className="w-32 h-32 sm:w-48 sm:h-48 mb-4" />
                    <p className="text-sm sm:text-base text-center text-gray-600 dark:text-gray-400">Masih belum ada data yang pernah ditambahkan</p>
                  </div>
                </TableCell>
              </TableRow>
            ) : (
              sortedData.map((row, index) => (
                <TableRow key={rowKey(row)} className={`${index % 2 === 1 ? "bg-[#F0FAFF]" : ""} ${rowClassName ? rowClassName(row, index) : ""}`}>
                  {columns.map((col) => (
                    <TableCell key={col.key.toString()} className={`px-3 sm:px-5 py-3 sm:py-5 text-gray-500 text-start text-theme-sm dark:text-gray-400 whitespace-nowrap ${col.className ?? ""}`}>
                      {col.render ? col.render(row, index) : (row as any)[col.key]}
                    </TableCell>
                  ))}
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      {/* Pagination Footer - Responsive */}
      {data.length > 0 && hasPagination && (
        <div className="flex flex-col sm:flex-row items-center justify-between gap-4 border-t border-gray-100 px-4 sm:px-5 py-4 sm:py-3 text-sm text-gray-600 dark:border-white/[0.05]">
          {/* Navigation Controls */}
          <div className="flex items-center justify-between sm:justify-start w-full sm:w-auto gap-4">
            <Button variant="outline" size="sm" disabled={pagination.pageIndex <= 0} onClick={() => handlePageChange(pagination.pageIndex - 1)} className="px-2.5 sm:px-3">
              <ChevronLeft className="w-4 h-4 sm:w-5 sm:h-5" />
            </Button>

            <span className="text-xs sm:text-sm whitespace-nowrap">
              Halaman <b className="font-semibold">{pagination.pageIndex + 1}</b> dari <b className="font-semibold">{pagination.pageCount}</b>
            </span>

            <Button variant="outline" size="sm" disabled={pagination.pageIndex + 1 >= pagination.pageCount} onClick={() => handlePageChange(pagination.pageIndex + 1)} className="px-2.5 sm:px-3">
              <ChevronRight className="w-4 h-4 sm:w-5 sm:h-5" />
            </Button>
          </div>

          {/* Rows Per Page - Responsive */}
          <div className="flex items-center justify-between sm:justify-end w-full sm:w-auto gap-2">
            <span className="text-xs sm:text-sm text-gray-600 dark:text-gray-400">
              <span className="hidden sm:inline">Rows per page:</span>
              <span className="sm:hidden">Rows:</span>
            </span>

            <Select.Root value={pagination.pageSize.toString()} onValueChange={(value) => handlePageSizeChange(Number(value))}>
              <Select.Trigger className="inline-flex items-center justify-between px-2 sm:px-3 py-1.5 sm:py-1 border rounded-md border-gray-300 dark:border-gray-700 bg-white dark:bg-gray-900 text-gray-700 dark:text-gray-300 w-16 sm:w-20 text-xs sm:text-sm">
                <Select.Value />
                <Select.Icon>
                  <ChevronDownIcon className="w-3 h-3 sm:w-4 sm:h-4" />
                </Select.Icon>
              </Select.Trigger>

              <Select.Content className="bg-white dark:bg-gray-900 rounded-md border border-gray-300 dark:border-gray-700 mt-1 shadow-md z-50">
                <Select.Viewport>
                  {[5, 10, 25, 50, 100].map((size) => (
                    <Select.Item key={size} value={size.toString()} className="px-3 sm:px-4 py-2 sm:py-2.5 cursor-pointer hover:bg-gray-100 dark:hover:bg-gray-700 flex items-center justify-between text-xs sm:text-sm">
                      <Select.ItemText>{size}</Select.ItemText>
                      <Select.ItemIndicator className="ml-2">
                        <CheckIcon className="w-3 h-3 sm:w-4 sm:h-4" />
                      </Select.ItemIndicator>
                    </Select.Item>
                  ))}
                </Select.Viewport>
              </Select.Content>
            </Select.Root>

            {/* Info total data - Tambahan untuk mobile */}
            <span className="hidden sm:inline text-xs text-gray-500 dark:text-gray-400">Total: {data.length} data</span>
          </div>
        </div>
      )}

      {/* Info tambahan untuk mobile - Total Data */}
      {data.length > 0 && hasPagination && <div className="sm:hidden px-4 pb-4 text-xs text-gray-500 dark:text-gray-400 border-t border-gray-100 pt-3">Total {data.length} data</div>}
    </div>
  );
}
