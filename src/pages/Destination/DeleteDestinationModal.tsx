import { Dialog, Transition } from "@headlessui/react";
import { X } from "lucide-react";
import { Fragment } from "react/jsx-runtime";
import Button from "../../components/ui/button/Button";

interface DeleteModalProps {
  isOpen: boolean;
  isDeleting: boolean;
  handleCloseModal: () => void;
  handleSubmitDelete: () => void;
  destination: any;
}

export const DeleteDestinationModal = ({
  destination,
  isOpen,
  isDeleting,
  handleCloseModal,
  handleSubmitDelete,
}: DeleteModalProps) => {
  return (
    <Transition appear show={isOpen} as={Fragment}>
      <Dialog as="div" className="relative z-50" onClose={handleCloseModal}>
        <Transition.Child
          as={Fragment}
          enter="ease-out duration-300"
          enterFrom="opacity-0"
          enterTo="opacity-100"
          leave="ease-in duration-200"
          leaveFrom="opacity-100"
          leaveTo="opacity-0"
        >
          <div className="fixed inset-0 bg-black/25" />
        </Transition.Child>

        <div className="fixed inset-0 overflow-y-auto">
          <div className="flex min-h-full items-center justify-center p-4 text-center">
            <Transition.Child
              as={Fragment}
              enter="ease-out duration-300"
              enterFrom="opacity-0 scale-95"
              enterTo="opacity-100 scale-100"
              leave="ease-in duration-200"
              leaveFrom="opacity-100 scale-100"
              leaveTo="opacity-0 scale-95"
            >
              <Dialog.Panel className="w-full max-w-2xl transform overflow-hidden rounded-2xl bg-white p-6 text-left align-middle shadow-xl transition-all">
                <Dialog.Title>
                  <div className="flex justify-between items-center">
                    <h2 className="font-bold text-[20px]">Hapus Item</h2>
                    <X className="cursor-pointer" onClick={handleCloseModal} />
                  </div>
                </Dialog.Title>
                <div className="my-4 space-y-4">
                  Destinasi {destination?.title} digunakan pada{" "}
                  {destination?.trips?.length} Trip berikut:
                  <ul className="list-disc list-inside mt-2">
                    {destination?.trips?.map((t: { title: string }) => (
                      <li className="font-bold pl-1">{t?.title}</li>
                    ))}
                  </ul>
                  <span className="mt-2">
                    Untuk menghapus destinasi ini, lakukan salah satu langkah
                    berikut:
                  </span>
                  <ul className="list-disc list-inside">
                    <li className="pl-1">Ganti destinasi di trip tersebut</li>
                    <li className="pl-1">
                      Hapus destinasi dari trip (membuat trip menjadi tidak
                      lengkap)
                    </li>
                    <li className="pl-1">Batalkan penghapusan</li>
                  </ul>
                  <span className="mt-2 font-bold">Mohon pilih tindakan.</span>
                </div>

                <div className="flex justify-end gap-2">
                  <Button variant="outline" onClick={handleCloseModal}>
                    Batal
                  </Button>
                  <Button
                    loading={isDeleting}
                    disabled={isDeleting}
                    loadingText="Menghapus..."
                    variant="red"
                    onClick={handleSubmitDelete}
                  >
                    Hapus
                  </Button>
                </div>
              </Dialog.Panel>
            </Transition.Child>
          </div>
        </div>
      </Dialog>
    </Transition>
  );
};
