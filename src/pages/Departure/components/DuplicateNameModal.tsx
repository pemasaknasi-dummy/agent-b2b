import { Dialog, Transition } from "@headlessui/react";
import { Fragment } from "react/jsx-runtime";
import Button from "../../../components/ui/button/Button";

interface DuplicateInfo {
  name: string;
  indices: number[];
}

interface DuplicateNameModalProps {
  isOpen: boolean;
  duplicates: DuplicateInfo[];
  handleCloseModal: () => void;
}

export const DuplicateNameModal = ({
  isOpen,
  duplicates,
  handleCloseModal,
}: DuplicateNameModalProps) => {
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
                    <h2 className="font-bold text-[20px]">Peringatan: Nama Peserta Duplikat</h2>
                  </div>
                </Dialog.Title>
                <div className="my-4 space-y-4">
                  <p>
                    Ditemukan <strong>{duplicates.length}</strong> nama peserta yang sama. 
                    Mohon pastikan setiap peserta memiliki nama yang unik.
                  </p>
                  
                  <div className="bg-red-50 border border-red-200 rounded-lg p-4">
                    <h3 className="font-semibold text-red-800 mb-3">Daftar Nama Duplikat:</h3>
                    <ul className="space-y-2">
                      {duplicates.map((duplicate, index) => (
                        <li key={index} className="text-sm">
                          <span className="font-medium text-red-700">"{duplicate.name}"</span>
                          <span className="text-gray-600"> - ditemukan pada peserta: </span>
                          <span className="font-semibold text-red-600">
                            {duplicate.indices.map((idx) => `#${idx + 1}`).join(", ")}
                          </span>
                        </li>
                      ))}
                    </ul>
                  </div>

                  <p className="text-sm text-gray-600">
                    Silakan ubah nama peserta yang duplikat sebelum melanjutkan.
                  </p>
                </div>

                <div className="flex justify-end gap-2">
                  <Button variant="primary" onClick={handleCloseModal}>
                    Ok, Mengerti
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
