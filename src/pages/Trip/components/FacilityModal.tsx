import { Dialog, Transition } from "@headlessui/react";
import { Trash, X } from "lucide-react";
import React, { Fragment, SetStateAction } from "react";

interface FacilityModalProps {
  isShowFacilityModal: boolean;
  setIsShowFacilityModal: React.Dispatch<SetStateAction<boolean>>;
  includes: string[];
  handleChangeFacility: (
    e: React.ChangeEvent<HTMLInputElement>,
    index: number
  ) => void;
  onDeleteFacility: (index: number) => void;
  addFacility: () => void;
  onSaveIncludes: () => void;
}

export const FacilityModal = ({
  isShowFacilityModal,
  setIsShowFacilityModal,
  includes,
  handleChangeFacility,
  onDeleteFacility,
  addFacility,
  onSaveIncludes,
}: FacilityModalProps) => {
  return (
    <Transition appear show={isShowFacilityModal} as={Fragment}>
      <Dialog
        as="div"
        className="relative z-10"
        onClose={() => setIsShowFacilityModal(false)}
      >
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
                    <h2 className="font-bold text-[20px]">
                      Masukkan daftar fasilitas
                    </h2>
                    <X
                      className="cursor-pointer"
                      onClick={() => setIsShowFacilityModal(false)}
                    />
                  </div>
                </Dialog.Title>
                <div className="mt-4 space-y-4">
                  {includes?.map((f, index) => {
                    return (
                      <div className="flex items-center justify-between gap-4">
                        <input
                          className="w-full bg-gray-50 border rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none placeholder:text-[#9A9A9A]"
                          value={f}
                          onChange={(e) => handleChangeFacility(e, index)}
                        />
                        <div
                          onClick={() => onDeleteFacility(index)}
                          className={`bg-[#FFE2E2] p-2 rounded-lg ${
                            includes?.length === 1
                              ? "cursor-not-allowed"
                              : "cursor-pointer"
                          }`}
                        >
                          <Trash color="#FF3D00" />
                        </div>
                      </div>
                    );
                  })}
                  <button
                    onClick={addFacility}
                    className="mt-4 flex items-center gap-2 py-3 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg"
                  >
                    <img src="/images/icons/plus.svg" alt="plus" />
                    Tambah daftar
                  </button>
                </div>
                <div className="flex justify-end">
                  <button
                    onClick={onSaveIncludes}
                    className="bg-[#F98500] px-6 py-3 text-white rounded-lg flex items-center gap-2"
                  >
                    Simpan
                  </button>
                </div>
              </Dialog.Panel>
            </Transition.Child>
          </div>
        </div>
      </Dialog>
    </Transition>
  );
};
