import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Eye, Search } from "lucide-react";
import { Link } from "react-router";

export default function ListRab() {
  const columns = [
    // {
    //   key: "no",
    //   label: "No.",
    //   render: (_row: TripList, rowIndex: number) => {
    //     return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
    //   },
    // },
    {
      key: "title",
      label: "Nama Trip",
      // sortable: true,
      render: () => <span className="line-clamp-2">Snorkeling di peucang</span>,
    },
    {
      key: "type",
      label: "Type",
      // sortable: true,
      render: () => <span className="line-clamp-2">Snorkeling di peucang</span>,
    },
    {
      key: "season",
      label: "Season",
      // sortable: true,
      render: () => <span className="line-clamp-2">Snorkeling di peucang</span>,
    },
    {
      key: "pax",
      label: "Pax",
      // sortable: true,
      render: () => <span className="line-clamp-2">Snorkeling di peucang</span>,
    },
    {
      key: "pax",
      label: "Pax",
      // sortable: true,
      render: () => <span className="line-clamp-2">Snorkeling di peucang</span>,
    },
    {
      key: "action",
      label: "Aksi",
      render: () => (
        <div className="flex items-center gap-4">
          <Button variant="black">
            <Eye width={15} height={15} /> Lihat
          </Button>
        </div>
      ),
    },
  ];

  return (
    <>
      <PageMeta title="RAB - Travel Buddies Admin Panel" description="Manage our RAB here" />
      <PageBreadcrumb
        pageTitle="RAB Trip"
        rightSlot={
          <div className="flex items-center gap-4">
            <div className="flex items-center relative w-full bg-gray-50 border border-gray-200 rounded-[8px] py-3 px-4">
              <Search className="text-[#9A9A9A]" />
              <input type="text" placeholder="Cari nama trip" className="ml-2 focus:outline-none text-[14px] placeholder:text-[#9A9A9A]" />
            </div>
            <Link to="new">
              <Button variant="outline-blue" className={`w-56`} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
                Paket
              </Button>
            </Link>
          </div>
        }
      />

      {/* <div className="space-y-6">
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
      <DeleteModal
        isDeleting={isDeleting}
        isOpen={isOpenDeleteModal}
        handleCloseModal={() => setIsOpenDeleteModal(false)}
        handleSubmitDelete={handleSubmitDelete}
      /> */}
    </>
  );
}
