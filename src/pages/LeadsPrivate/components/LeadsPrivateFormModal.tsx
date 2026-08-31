import { Dialog, Transition } from "@headlessui/react";
import { X } from "lucide-react";
import { Fragment } from "react";
import { QueryObserverResult, RefetchOptions } from "@tanstack/react-query";
import dayjs from "dayjs";
import { LeadsPrivate } from "../type";

interface LeadsFormModalProps {
  isOpen: boolean;
  handleCloseModal: () => void;
  selectedLeads: Partial<LeadsPrivate>;
  refetch: (options?: RefetchOptions) => Promise<QueryObserverResult<unknown, Error>>;
}

export const LeadsPrivateFormModal = ({ isOpen, selectedLeads, handleCloseModal }: LeadsFormModalProps) => {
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
              <Dialog.Panel className="w-full max-w-2xl transform rounded-2xl bg-white p-6 text-left align-middle shadow-xl transition-all">
                <Dialog.Title>
                  <div className="flex justify-between pb-2 items-center border-b-2 border-slate-300">
                    <h2 className="font-bold text-[20px]">Detail Leads</h2>

                    <X className="cursor-pointer" onClick={handleCloseModal} />
                  </div>
                </Dialog.Title>

                <div className="py-5 flex flex-col w-full gap-y-7">
                  {/* Wrapper Name & phone */}
                  <div className="flex items-start justify-between w-full">
                    {/* NAME */}
                    <div className="w-1/2">
                      <label htmlFor="name" className="font-semibold text-lg">
                        Nama
                      </label>
                      <p>{selectedLeads?.name}</p>
                    </div>

                    {/* PHONE */}
                    <div className="w-1/2">
                      <label htmlFor="phone" className="font-semibold text-lg">
                        Nomor Handphone
                      </label>
                      <p>{selectedLeads?.phone}</p>
                    </div>
                  </div>

                  {/* Wrapper Destination & Participant */}
                  <div className="flex items-start justify-between w-full">
                    {/* DESTINATION */}
                    <div className="w-1/2">
                      <label htmlFor="destination" className="font-semibold text-lg">
                        Destinasi
                      </label>
                      <p>{selectedLeads?.destination}</p>
                    </div>

                    {/* PARTICIPANT */}
                    <div className="w-1/2">
                      <label htmlFor="participant" className="font-semibold text-lg">
                        Perserta
                      </label>
                      <p>{selectedLeads?.totalParticipant || "-"}</p>
                    </div>
                  </div>

                  {/* createdAt & Depart Date */}
                  <div className="flex items-start justify-between w-full">
                    <div className="w-1/2">
                      <label htmlFor="departDate" className="font-semibold text-lg">
                        Tanggal Dibuat
                      </label>
                      <p>{dayjs(selectedLeads?.createdAt).format("DD-MM-YYYY")}</p>
                    </div>

                    <div className="w-1/2">
                      <label htmlFor="departDate" className="font-semibold text-lg">
                        Tanggal Keberangkatan
                      </label>
                      <p>{dayjs(selectedLeads?.departDate).format("DD-MM-YYYY")}</p>
                    </div>
                  </div>

                  {/* Note */}
                  <div>
                    <label htmlFor="note" className="font-semibold text-lg">
                      Catatan
                    </label>
                    <p className="mt-2 p-3 ring-1 ring-slate-300 rounded-lg">{selectedLeads?.note || "-"}</p>
                  </div>
                </div>
              </Dialog.Panel>
            </Transition.Child>
          </div>
        </div>
      </Dialog>
    </Transition>
  );
};
