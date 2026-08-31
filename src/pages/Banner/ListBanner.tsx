import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageMeta from "../../components/common/PageMeta";
import GlobalTable from "../../components/tables/GlobalTable";
import Button from "../../components/ui/button/Button";
import { Eye, Pencil, PlusIcon, Trash } from "lucide-react";
import { useBannerList } from "../../services/banners/use-banner-list";
import { Link, useNavigate } from "react-router";
import { Banner } from "./type";
import toast from "react-hot-toast";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";
import { DeleteModal } from "../../components/tables/DeleteModal";
import { useState } from "react";
import { useDeleteBannerById } from "../../services/banners/use-banner-delete";

export default function ListBanner() {
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [isOpenDeleteModal, setIsOpenDeleteModal] = useState<boolean>(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const { getDataTableProps } = useBannerList();
  const navigate = useNavigate();
  const { mutate: deleteBannerById } = useDeleteBannerById();

  const { data, pagination, pageCount, onPaginationChange, total } = getDataTableProps();

  const onDeleteItem = (id: number) => {
    setSelectedId(id);
    setIsOpenDeleteModal(true);
  };

  const columns = [
    {
      key: "no",
      label: "No.",
      render: (_row: Banner, rowIndex: number) => {
        return <span>{pagination.pageIndex * pagination.pageSize + (rowIndex + 1)}</span>;
      },
    },
    {
      key: "image",
      label: "Gambar",
      render: (row: Banner) => (
        <div className="w-[300px]">
          <img className="object-fit max-w-[300px]" src={row.imageUrl} />
        </div>
      ),
    },
    {
      key: "name",
      label: "Nama",
    },
    {
      key: "position",
      label: "Posisi",
      render: (row: Banner) => <div>{row.position}</div>,
    },
    {
      key: "action",
      label: "Aksi",
      render: (row: Banner) => (
        <div className="flex items-center gap-4">
          <Button onClick={() => navigate(`/banner/${row.id}`)} variant="black">
            <Eye width={15} height={15} /> Lihat
          </Button>

          <Button
            // disabled={seeOnly}
            onClick={() => onDeleteItem(row.id)}
            variant="outline"
          >
            <Trash width={15} height={15} color="red" />
            Hapus
          </Button>
        </div>
      ),
    },
  ];

  const handleSubmitDelete = () => {
    if (!selectedId) return;
    setIsDeleting(true);
    deleteBannerById(selectedId, {
      onSuccess: () => {
        setIsDeleting(false);
        setIsOpenDeleteModal(false);
      },
      onError: () => {
        setIsDeleting(false);
      },
    });
  };
  return (
    <>
      <PageMeta title="Banner - Travel Buddies Admin Panel" description="Manage our banner here" />
      <PageBreadcrumb
        pageTitle="List Banner"
        rightSlot={
          <Link to="new" className="hidden sm:block">
            <Button variant="outline-blue" className={`w-56`} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
              Banner
            </Button>
          </Link>
        }
      />

      <div className="sm:hidden pb-5 bg-white w-full px-5">
        <Link to="new" className="w-full">
          <Button variant="outline-blue" className={`w-full`} startIcon={<img src="/images/icons/plus.svg" alt="plus" />}>
            Banner
          </Button>
        </Link>
      </div>

      <div className="space-y-6">
        <GlobalTable
          columns={columns}
          data={data}
          rowKey={(row) => row.id}
          pagination={{
            pageIndex: pagination.pageIndex,
            pageSize: pagination.pageSize,
            total: total,
            pageCount: pageCount,
            onPaginationChange: onPaginationChange,
          }}
        />
      </div>

      <DeleteModal isDeleting={isDeleting} isOpen={isOpenDeleteModal} handleCloseModal={() => setIsOpenDeleteModal(false)} handleSubmitDelete={handleSubmitDelete} />
    </>
  );
}
