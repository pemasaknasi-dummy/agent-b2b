import { Dialog, Transition } from "@headlessui/react";
import { CalendarIcon, Trash, X } from "lucide-react";
import React, { Fragment, SetStateAction } from "react";
import { Select } from "../../../components/form-input/dropdown";
import { Control } from "react-hook-form";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import dayjs from "dayjs";
import { DayPicker, SelectProps } from "react-day-picker";

interface SingleDateEntry {
  date: string;
  quota: string;
  minimum: string;
  price?: number | null;
}

interface AvailableDate {
  dates: SingleDateEntry[];
}
interface AvailableDateModalProps {
  isShowAvailableDatesModal: boolean;
  setIsShowAvailableDatesModal: React.Dispatch<SetStateAction<boolean>>;
  control: Control<any, any, any>;
  selectedMonth: number;
  selectedYear: SelectProps | null;
  month: (index: number) => "Januari" | "Februari" | "Maret" | "April" | "Mei" | "Juni" | "Juli" | "Agustus" | "September" | "Oktober" | "November" | "Desember" | undefined;
  setSelectedMonth: React.Dispatch<SetStateAction<number>>;
  availableDates: AvailableDate[];
  handleChangeAvailableDate: (e: Date | undefined | React.ChangeEvent<HTMLInputElement>, monthIndex: number, availableDateIndex: number, field: "date" | "quota" | "minimum" | "price") => void;
  onDeleteAvailableDate: (monthIndex: number, availableDateIndex: number) => void;
  addAvailableDate: (monthIndex: number) => void;
  onSaveAvailableDates: () => void;
  parsedDayDuration: number;
}

export const AvailableDateModal = ({ isShowAvailableDatesModal, setIsShowAvailableDatesModal, control, selectedMonth, selectedYear, month, setSelectedMonth, availableDates, handleChangeAvailableDate, onDeleteAvailableDate, addAvailableDate, onSaveAvailableDates, parsedDayDuration }: AvailableDateModalProps) => {
  const startOfMonth = dayjs(selectedYear?.id).month(selectedMonth).startOf("month").toDate();
  const endOfMonth = dayjs(selectedYear?.id).month(selectedMonth).endOf("month").toDate();

  return (
    <Transition appear show={isShowAvailableDatesModal} as={Fragment}>
      <Dialog as="div" className="relative z-99" onClose={() => setIsShowAvailableDatesModal(false)}>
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
                    <h2 className="font-bold text-lg sm:text-[20px]">Atur Jadwal</h2>
                    <X className="cursor-pointer w-5 h-5 sm:w-6 sm:h-6 hover:bg-gray-100 rounded-full p-1 transition-colors" onClick={() => setIsShowAvailableDatesModal(false)} />
                  </div>
                </Dialog.Title>

                {/* Content */}
                <div className="mt-4 space-y-4">
                  {/* Month Selector */}
                  <div className="flex items-center gap-4 mb-4">
                    <div className="w-full">
                      <Select
                        value={{
                          id: (selectedMonth + 1).toString(),
                          label: month(selectedMonth) ?? "",
                        }}
                        name="selectedMonth"
                        control={control}
                        label="Pilih Bulan"
                        options={Array.from({ length: 12 }, (_, i) => ({
                          id: (i + 1).toString(),
                          label: `${month(i)}`,
                        })).filter((item) => (selectedYear?.id === "2025" ? item.label === "Desember" : item))}
                        onChangeExtra={(val) => {
                          console.log(val, "log: val");
                          setSelectedMonth(Number(val?.id) - 1);
                        }}
                      />
                    </div>
                  </div>

                  {/* Available Dates List */}
                  <div className="mb-6 max-h-[400px] sm:max-h-[500px] overflow-y-auto pr-1">
                    {availableDates[selectedMonth]?.dates.map((availableDate, aIndex) => {
                      const isSameYear = !availableDate?.date || !selectedYear?.id || dayjs(availableDate.date).format("YYYY") === selectedYear.id;

                      if (!isSameYear) return null;

                      return (
                        <div key={aIndex} className="flex flex-col gap-4 mb-6 p-4 bg-gray-50 rounded-lg border border-gray-100">
                          {/* Tanggal */}
                          <div className="flex flex-col gap-2 w-full">
                            <label className="text-[14px] font-medium">Tanggal</label>
                            <Popover>
                              <PopoverTrigger asChild>
                                <div className="bg-white flex items-center gap-2 rounded-[8px] p-[10px] text-[14px] border border-gray-200 cursor-pointer hover:bg-gray-50 transition-colors w-full">
                                  <CalendarIcon className="text-gray-400 w-4 h-4 flex-shrink-0" />
                                  {availableDate?.date ? (
                                    (() => {
                                      const start = dayjs(availableDate.date);
                                      const end = start.add(parsedDayDuration - 1, "day");
                                      return (
                                        <span className="truncate">
                                          {start.format("DD")} - {end.format("DD")}
                                        </span>
                                      );
                                    })()
                                  ) : (
                                    <span className="text-[#9A9A9A]">dd/mm/yyyy</span>
                                  )}
                                </div>
                              </PopoverTrigger>
                              <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50 w-[280px] sm:w-auto">
                                <DayPicker
                                  mode="single"
                                  selected={availableDate?.date ? new Date(availableDate.date) : undefined}
                                  onSelect={(val) => handleChangeAvailableDate(val, selectedMonth, aIndex, "date")}
                                  weekStartsOn={1}
                                  disabled={[
                                    {
                                      before: startOfMonth,
                                      after: endOfMonth,
                                    },
                                  ]}
                                  defaultMonth={startOfMonth}
                                  className="w-full"
                                />
                              </PopoverContent>
                            </Popover>
                          </div>

                          {/* Grid untuk 3 kolom di mobile */}
                          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                            {/* Kuota Target */}
                            <div className="flex flex-col gap-2 w-full">
                              <label className="text-[14px] font-medium">Kuota Target (max)</label>
                              <input type="text" value={availableDate?.quota} onChange={(e) => handleChangeAvailableDate(e, selectedMonth, aIndex, "quota")} className="bg-white border border-gray-200 rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent placeholder:text-[#9A9A9A] w-full" placeholder="Isi kuota target" />
                            </div>

                            {/* Kuota Minimal */}
                            <div className="flex flex-col gap-2 w-full">
                              <label className="text-[14px] font-medium">Kuota Minimal</label>
                              <input type="text" value={availableDate.minimum} onChange={(e) => handleChangeAvailableDate(e, selectedMonth, aIndex, "minimum")} className="bg-white border border-gray-200 rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent placeholder:text-[#9A9A9A] w-full" placeholder="Isi kuota minimal" />
                            </div>

                            {/* Harga Khusus + Delete Button */}
                            <div className="flex flex-col gap-2 w-full">
                              <label className="text-[14px] font-medium">Harga Khusus</label>
                              <div className="flex items-center gap-2">
                                <div className="flex-1">
                                  <input type="text" value={(availableDate?.price?.toLocaleString("de-DE") || "") ?? ""} onChange={(e) => handleChangeAvailableDate(e, selectedMonth, aIndex, "price")} className="bg-white border border-gray-200 rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent placeholder:text-[#9A9A9A] w-full" placeholder="Isi harga spesial" />
                                </div>
                                <div onClick={() => onDeleteAvailableDate(selectedMonth, aIndex)} className="bg-[#FFE2E2] p-2.5 rounded-lg cursor-pointer hover:bg-[#FFC2C2] transition-colors flex-shrink-0">
                                  <Trash color="#FF3D00" size={18} />
                                </div>
                              </div>
                            </div>
                          </div>
                        </div>
                      );
                    })}

                    {/* Add Date Button */}
                    <button onClick={() => addAvailableDate(selectedMonth)} className="w-full sm:w-auto text-[#0097D8] border border-[#0097D8] px-4 py-3 sm:py-2 rounded-lg flex items-center justify-center gap-2 mt-4 hover:bg-blue-50 transition-colors text-sm sm:text-base">
                      <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                      Tambah Tanggal
                    </button>
                  </div>
                </div>

                {/* Footer */}
                <div className="flex justify-end mt-6">
                  <button onClick={onSaveAvailableDates} className="w-full sm:w-auto bg-[#F98500] px-6 py-3 sm:py-2.5 text-white rounded-lg flex items-center justify-center gap-2 hover:bg-[#E07700] transition-colors text-sm sm:text-base font-medium">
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
