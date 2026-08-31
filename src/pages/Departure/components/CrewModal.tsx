import { Combobox, Dialog, Transition } from "@headlessui/react";
import { Phone, Search, Trash, X } from "lucide-react";
import { Fragment } from "react/jsx-runtime";
import { Crew } from "../../Crew/type";
import Button from "../../../components/ui/button/Button";

interface CrewModalProps {
  crews: Crew[] | null;
  isOpen: boolean;
  handleCloseModal: () => void;
  // crewsData: any;
  queries: string[];
  resultCrews: Record<number, Crew[]>;
  handleSelectCrew: (item: any, index: number) => void;
  onDeleteCrew: (index: number) => void;
  addCrew: () => void;
  handleBlurCrew: (index: number) => void;
  handleQueryChange: (index: number, value: string) => void;
  onSaveCrews: () => void;
}

export const CrewModal = ({
  isOpen,
  handleCloseModal,
  crews,
  // crewsData,
  queries,
  resultCrews,
  handleSelectCrew,
  onDeleteCrew,
  addCrew,
  handleBlurCrew,
  handleQueryChange,
  onSaveCrews,
}: CrewModalProps) => {
  return (
    <Transition appear show={isOpen} as={Fragment}>
      <Dialog as="div" className="relative z-50" onClose={handleCloseModal}>
        <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
          <div className="fixed inset-0 bg-black/25" />
        </Transition.Child>

        <div className="fixed inset-0 overflow-y-auto">
          <div className="flex min-h-full items-center justify-center p-2 sm:p-4 text-center">
            <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
              <Dialog.Panel className="w-full max-w-2xl transform rounded-2xl bg-white p-4 sm:p-6 text-left align-middle shadow-xl transition-all">
                {/* Header */}
                <Dialog.Title>
                  <div className="flex justify-between items-center">
                    <h2 className="font-bold text-lg sm:text-[20px]">Tambah Crew</h2>
                    <X className="cursor-pointer w-5 h-5 sm:w-6 sm:h-6 hover:bg-gray-100 rounded-full p-1 transition-colors" onClick={handleCloseModal} />
                  </div>
                </Dialog.Title>

                {/* Content */}
                <div className="mt-4 space-y-4 max-h-[60vh] sm:max-h-[70vh] overflow-y-auto pr-1">
                  {crews?.map((mp, index) => {
                    const selectedCrew = mp ?? null;
                    const query = queries[index] ?? "";

                    const filteredCrews = (resultCrews[index] ?? []).filter((item) => !crews.some((c) => c?.id === item.id));

                    return (
                      <div key={index} className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 p-4 bg-gray-50 rounded-lg border border-gray-100">
                        {/* Nama Crew - Full width on mobile */}
                        <div className="flex flex-col gap-1 w-full sm:w-[60%]">
                          <label htmlFor={`crew-${index}`} className="text-sm font-medium">
                            Nama Crew
                          </label>
                          <Combobox value={selectedCrew || null} onChange={(item) => handleSelectCrew(item, index)}>
                            <div className="relative">
                              {/* Input */}
                              <div className="relative w-full cursor-default overflow-hidden rounded-lg border border-gray-200 bg-white text-left focus:outline-none focus:ring-2 focus:ring-blue-500">
                                <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                                <Combobox.Input id={`crew-${index}`} className="w-full border-none bg-transparent p-2.5 sm:p-[10px] ml-7 pr-3 leading-5 text-gray-900 focus:ring-0 focus:outline-none text-sm" displayValue={(item: any) => item?.name ?? ""} onChange={(e) => handleQueryChange(index, e.target.value)} placeholder="Masukkan nama crew" autoComplete="off" />
                              </div>

                              {/* Options Dropdown */}
                              {query?.length > 0 && filteredCrews?.length === 0 ? (
                                <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                  <Combobox.Option value="not-found" className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                    <span className={`block truncate font-normal italic text-[#9A9A9A] text-sm`}>Crew tidak ditemukan</span>
                                  </Combobox.Option>
                                </Combobox.Options>
                              ) : (
                                query?.length > 0 && (
                                  <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                    {filteredCrews.map((item: Crew, idx: number) => (
                                      <Combobox.Option
                                        // onClick={() =>
                                        //   handleSelectMeetingPoint(item)
                                        // }
                                        key={idx}
                                        value={item}
                                        onBlur={() => handleBlurCrew(index)}
                                        className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}
                                      >
                                        {({ selected, active }) => (
                                          <>
                                            <span className={`block truncate text-sm ${selected ? "font-medium" : "font-normal"}`}>{item.name}</span>
                                            {selected ? <span className={`absolute inset-y-0 left-0 flex items-center pl-3 ${active ? "text-gray-900" : "text-gray-600"}`}></span> : null}
                                          </>
                                        )}
                                      </Combobox.Option>
                                    ))}
                                  </Combobox.Options>
                                )
                              )}
                            </div>
                          </Combobox>
                        </div>

                        {/* Nomor Handphone + Delete - In one row/line */}
                        <div className="flex flex-col w-full sm:w-[40%]">
                          <label htmlFor={`phone-${index}`} className="text-sm font-medium mb-1">
                            Nomor Handphone
                          </label>
                          <div className="flex items-center gap-2">
                            {/* Phone Number Field */}
                            <div className="flex-1 relative cursor-default overflow-hidden rounded-lg border border-gray-200 bg-white text-left focus:outline-none">
                              <Phone className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                              <div className="w-full border-none bg-transparent p-2.5 sm:p-[10px] ml-7 pr-3 leading-5 text-gray-900 focus:ring-0 focus:outline-none text-sm truncate">{selectedCrew?.phone ?? "-"}</div>
                            </div>

                            {/* Delete Button - In the same row */}
                            <div onClick={() => onDeleteCrew(index)} className={`bg-[#FFE2E2] p-2.5 rounded-lg flex-shrink-0 ${crews?.length === 1 ? "cursor-not-allowed opacity-50" : "cursor-pointer hover:bg-[#FFC2C2] transition-colors"}`}>
                              <Trash color="#FF3D00" size={18} />
                            </div>
                          </div>
                        </div>
                      </div>
                    );
                  })}

                  {/* Add Crew Button */}
                  <button onClick={addCrew} className="w-full sm:w-auto mt-4 flex items-center justify-center gap-2 py-3 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg hover:bg-blue-50 transition-colors text-sm sm:text-base">
                    <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                    Tambah Crew
                  </button>
                </div>

                {/* Footer */}
                <div className="flex justify-end mt-6">
                  <Button disabled={crews?.length === 0} variant="orange" onClick={onSaveCrews} className="w-full sm:w-auto bg-[#F98500] px-6 py-3 text-white rounded-lg flex items-center justify-center gap-2 hover:bg-[#E07700] transition-colors text-sm sm:text-base">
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
