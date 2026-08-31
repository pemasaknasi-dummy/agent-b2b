import { Dialog, Transition } from "@headlessui/react";
import { Trash, X } from "lucide-react";
import React, { SetStateAction } from "react";
import { Fragment } from "react/jsx-runtime";
import { Select } from "../../../components/form-input/dropdown";
import { Control } from "react-hook-form";
import { Itinerary } from "../type";

interface ItineraryModalProps {
  isShowItineraryModal: boolean;
  setIsShowItineraryModal: React.Dispatch<SetStateAction<boolean>>;
  control: Control<any, any, any>;
  selectedDay: number;
  setSelectedDay: React.Dispatch<SetStateAction<number>>;
  itineraries: Itinerary[]
  addDay: () => void;
  handleChangeActivity: (
    e: React.ChangeEvent<HTMLInputElement>,
    dayIndex: number,
    activityIndex: number,
    field: "time" | "activity"
  ) => void;
  days: number;
  addActivity: (dayIndex: number) => void;
  onSaveItineraries: () => void;
  onDeleteActivity: (dayIndex: number, activityIndex: number) => void;
}

export const ItineraryModal = ({
  isShowItineraryModal,
  setIsShowItineraryModal,
  control,
  selectedDay,
  setSelectedDay,
  itineraries,
  days,
  handleChangeActivity,
  addActivity,
  onSaveItineraries,
  onDeleteActivity,
}: ItineraryModalProps) => {
  return (
   <Transition appear show={isShowItineraryModal} as={Fragment}>
      <Dialog
        as="div"
        className="relative z-10"
        onClose={() => setIsShowItineraryModal(false)}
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
          <div className="flex min-h-full items-center justify-center p-2 sm:p-4 text-center">
            <Transition.Child
              as={Fragment}
              enter="ease-out duration-300"
              enterFrom="opacity-0 scale-95"
              enterTo="opacity-100 scale-100"
              leave="ease-in duration-200"
              leaveFrom="opacity-100 scale-100"
              leaveTo="opacity-0 scale-95"
            >
              <Dialog.Panel className="w-full max-w-2xl transform rounded-xl sm:rounded-2xl bg-white p-4 sm:p-6 text-left align-middle shadow-xl transition-all mx-2 sm:mx-0">
                <Dialog.Title>
                  <div className="flex justify-between items-center">
                    <h2 className="font-bold text-lg sm:text-[20px]">Daftar Itinerary</h2>
                    <X
                      className="cursor-pointer w-5 h-5 sm:w-6 sm:h-6"
                      onClick={() => setIsShowItineraryModal(false)}
                    />
                  </div>
                </Dialog.Title>
                <div className="mt-4 space-y-4">
                  <div className="flex items-center gap-2 sm:gap-4 mb-4">
                    <div className="w-full sm:w-[40%]">
                      <Select
                        // value={(selectedDay + 1).toString()} // show as "1", "2", etc.
                         value={{
                            id: (selectedDay + 1).toString(),
                            label: (selectedDay + 1).toString(),
                          }}
                        name="days"
                        control={control}
                        label="Hari ke"
                        options={Array.from({ length: days }, (_, i) => ({
                          id: (i + 1).toString(),
                          label: `${i + 1}`,
                        }))}
                        onChangeExtra={(val) => {
                          setSelectedDay(Number(val?.id) - 1);
                        }}
                      />
                    </div>
                  </div>

                  <div className="mb-6">
                    {itineraries[selectedDay]?.activities?.map(
                      (act, actIndex) => (
                        <div
                          key={actIndex}
                          className="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4 mb-3 w-full"
                        >
                          <div className="flex flex-col gap-2 w-full sm:w-[30%]">
                            <label className="text-[12px] sm:text-[14px] font-medium">
                              Jam Aktifitas
                            </label>
                            <input
                              type="time"
                              value={act.time}
                              onChange={(e) =>
                                handleChangeActivity(
                                  e,
                                  selectedDay,
                                  actIndex,
                                  "time"
                                )
                              }
                              className="bg-gray-50 border border-gray-200 rounded-[6px] sm:rounded-[8px] p-2 sm:p-[10px] text-[12px] sm:text-[14px] w-full"
                            />
                          </div>
                          <div className="flex flex-col gap-2 w-full sm:w-[70%]">
                            <label className="text-[12px] sm:text-[14px] font-medium">
                              Isi Aktifitas
                            </label>
                            <div className="flex items-center gap-2 sm:gap-4">
                              <input
                                type="text"
                                value={act.activity}
                                onChange={(e) =>
                                  handleChangeActivity(
                                    e,
                                    selectedDay,
                                    actIndex,
                                    "activity"
                                  )
                                }
                                className="bg-gray-50 border rounded-[6px] sm:rounded-[8px] p-2 sm:p-[10px] text-[12px] sm:text-[14px] resize-none focus:outline-none placeholder:text-[#9A9A9A] w-full"
                                placeholder="Isi Aktivitas"
                              />

                              <div
                                onClick={() =>
                                  onDeleteActivity(selectedDay, actIndex)
                                }
                                className={`bg-[#FFE2E2] p-1.5 sm:p-2 rounded-lg ${
                                  itineraries[selectedDay].activities.length ===
                                  1
                                    ? "cursor-not-allowed opacity-50"
                                    : "cursor-pointer"
                                }`}
                              >
                                <Trash className="w-4 h-4 sm:w-5 sm:h-5" color="#FF3D00" />
                              </div>
                            </div>
                          </div>
                        </div>
                      )
                    )}

                    <button
                      onClick={() => addActivity(selectedDay)}
                      className="text-[#0097D8] border border-[#0097D8] px-3 sm:px-4 py-2 sm:py-2 rounded-lg flex items-center gap-2 mt-2 text-sm sm:text-base w-full sm:w-auto justify-center sm:justify-start"
                    >
                      <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4 sm:w-5 sm:h-5" />
                      Tambah Daftar
                    </button>
                  </div>
                </div>
                <div className="flex justify-end">
                  <button
                    onClick={onSaveItineraries}
                    className="bg-[#F98500] px-4 sm:px-6 py-2.5 sm:py-3 text-white rounded-lg flex items-center gap-2 text-sm sm:text-base w-full sm:w-auto justify-center"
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
