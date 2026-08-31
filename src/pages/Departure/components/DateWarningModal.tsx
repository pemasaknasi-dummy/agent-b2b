import { Dialog, Transition } from "@headlessui/react";
import { Fragment } from "react/jsx-runtime";
import Button from "../../../components/ui/button/Button";

interface DateWarningModalProps {
  isOpen: boolean;
  warningDate: Date | null;
  handleCloseModal: () => void;
}

export const DateWarningModal = ({
  isOpen,
  warningDate,
  handleCloseModal,
}: DateWarningModalProps) => {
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
                    <h2 className="font-bold text-[20px]">Pemberitahuan</h2>
                  </div>
                </Dialog.Title>
                <div className="my-4 space-y-4">
                  Tanggal{" "}
                  <strong>
                    {warningDate?.toLocaleDateString("id-ID", {
                      day: "2-digit",
                      month: "long",
                      year: "numeric",
                    })}
                  </strong>{" "}
                  untuk trip ini sudah{" "}
                  <strong>ditutup/batal/reschedule/sudah diberangkatkan</strong>
                  . Jika Anda bukan bagian dari tim <strong>operasional</strong>
                  , silakan bernegosiasi langsung dengan tim terkait, atau{" "}
                  <strong>pilih tanggal keberangkatan lain</strong>.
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
