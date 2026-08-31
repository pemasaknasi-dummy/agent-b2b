import { Dialog, Transition } from "@headlessui/react";
import { X } from "lucide-react";
import { Fragment } from "react/jsx-runtime";
import Button from "../../../components/ui/button/Button";

interface ChangeStatusModalProps {
  isOpen: boolean;
  value: string;
  errorReason?: string;
  isLoadingOnSubmit: boolean;
  handleCloseModal: () => void;
  handleReasonChange: (e: any) => void;
  onSubmitChangeStatus: (val: any) => void;
}

export const ChangeStatusModal = ({
  isOpen,
  value,
  errorReason,
  isLoadingOnSubmit,
  handleCloseModal,
  handleReasonChange,
  onSubmitChangeStatus,
}: ChangeStatusModalProps) => {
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
                    <h2 className="font-bold text-[20px]">Ganti Status</h2>
                    <X className="cursor-pointer" onClick={handleCloseModal} />
                  </div>
                </Dialog.Title>
                <div className="mt-4 space-y-4">
                  <div className="flex flex-col gap-2">
                    <label
                      className="text-[14px] font-medium"
                      htmlFor="statusReason"
                    ></label>
                    <textarea
                      id="statusReason"
                      rows={4}
                      value={value}
                      onChange={handleReasonChange}
                      className={`w-full bg-gray-50 border rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none placeholder:text-[#9A9A9A] ${
                        errorReason ? "border-red-500" : "border-gray-200"
                      }`}
                      placeholder="Masukkan alasan penggantian status keberangkatan"
                    />
                    {errorReason && (
                      <span className="text-sm text-red-500">
                        {errorReason}
                      </span>
                    )}
                  </div>
                </div>

                <div className="flex mt-6 justify-end">
                  <Button
                    type="button"
                    variant="orange"
                    onClick={onSubmitChangeStatus}
                    loading={isLoadingOnSubmit}
                    loadingText="Menyimpan..."
                  >
                    Simpan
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
