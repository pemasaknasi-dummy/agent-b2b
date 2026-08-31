import { Dialog, Transition } from "@headlessui/react";

import dayjs from "dayjs";
import { ArrowLeft, X } from "lucide-react";
import { Fragment } from "react";
import { Rating } from "../../../components/ui/rating";

interface FeedbackModalProps {
  isOpen: boolean;
  handleCloseModal: () => void;
  selectedFeedback: any;
}

export const FeedbackModal = ({ isOpen, selectedFeedback, handleCloseModal }: FeedbackModalProps) => {
  return (
    <Transition appear show={isOpen} as={Fragment}>
      <Dialog as="div" className="relative z-50" onClose={handleCloseModal}>
        <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
          <div className="fixed inset-0 bg-black/25" />
        </Transition.Child>

        <div className="fixed inset-0 overflow-y-auto mt-16">
          <div className="flex min-h-full items-start sm:items-center justify-center p-2 sm:p-4 text-center">
            <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
              <Dialog.Panel className="w-full max-w-2xl transform overflow-hidden rounded-2xl bg-white p-4 sm:p-6 text-left align-middle shadow-xl transition-all my-4">
                {/* Header */}
                <Dialog.Title>
                  <div className="flex justify-between items-center">
                    <div className="flex items-center gap-2 sm:gap-4">
                      <ArrowLeft onClick={handleCloseModal} className="cursor-pointer w-5 h-5 sm:w-6 sm:h-6 hover:bg-gray-100 rounded-full p-1 transition-colors" />
                      <h2 className="font-bold text-lg sm:text-[20px]">Detail Feedback</h2>
                    </div>
                  </div>
                </Dialog.Title>

                {/* Content */}
                <div className="space-y-4 mt-4 max-h-[70vh] overflow-y-auto pr-1">
                  {/* Crew Information */}
                  <div className="mt-2">
                    {/* Desktop Header */}
                    <div className="hidden sm:flex flex-row items-center gap-0 mb-2">
                      <div className="w-1/2">
                        <span className="font-bold text-sm sm:text-base">Nama TL</span>
                      </div>
                      <div className="w-1/2">
                        <span className="font-bold text-sm sm:text-base">Nomor Telepon</span>
                      </div>
                    </div>

                    {selectedFeedback?.crews?.map((c: any, idx: number) => (
                      <div key={idx} className="grid grid-cols-2 gap-3 sm:gap-0 mt-2">
                        {/* Kolom 1: Nama TL */}
                        <div className="flex flex-col gap-1">
                          <span className="sm:hidden text-xs font-medium text-gray-600">Nama TL</span>
                          <input value={c?.name} className="w-full border-gray-50 bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-xs sm:text-sm focus:outline-none placeholder:text-[#9A9A9A]" readOnly />
                        </div>

                        {/* Kolom 2: Nomor Telepon */}
                        <div className="flex flex-col gap-1">
                          <span className="sm:hidden text-xs font-medium text-gray-600">Nomor Telepon</span>
                          <input value={c?.phone} className="w-full border-gray-50 bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-xs sm:text-sm focus:outline-none placeholder:text-[#9A9A9A]" readOnly />
                        </div>
                      </div>
                    ))}
                  </div>

                  {/* Trip Information */}
                  <div className="mt-4">
                    {/* Desktop Header */}
                    <div className="hidden sm:flex flex-row items-center gap-0 mb-2">
                      <div className="w-1/2">
                        <span className="font-bold text-sm sm:text-base">Destinasi</span>
                      </div>
                      <div className="w-1/2">
                        <span className="font-bold text-sm sm:text-base">Tanggal Trip</span>
                      </div>
                    </div>

                    <div className="grid grid-cols-2 gap-3 sm:gap-0 mt-2">
                      {/* Kolom 1: Destinasi */}
                      <div className="flex flex-col gap-1">
                        <span className="sm:hidden text-xs font-medium text-gray-600">Destinasi</span>
                        <input value={selectedFeedback?.trip?.title} className="w-full border-gray-50 bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-xs sm:text-sm focus:outline-none placeholder:text-[#9A9A9A]" readOnly />
                      </div>

                      {/* Kolom 2: Tanggal Trip */}
                      <div className="flex flex-col gap-1">
                        <span className="sm:hidden text-xs font-medium text-gray-600">Tanggal Trip</span>
                        <input value={dayjs(selectedFeedback?.tripDate?.date).format("DD-MM-YYYY")} className="w-full border-gray-50 bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-xs sm:text-sm focus:outline-none placeholder:text-[#9A9A9A]" readOnly />
                      </div>
                    </div>
                  </div>

                  {/* PIC Information */}
                  <div className="mt-4">
                    {/* Desktop Header */}
                    <div className="hidden sm:flex flex-row items-center gap-0 mb-2">
                      <div className="w-1/2">
                        <span className="font-bold text-sm sm:text-base">Nama PIC</span>
                      </div>
                      <div className="w-1/2">
                        <span className="font-bold text-sm sm:text-base">Jumlah Partisipan</span>
                      </div>
                    </div>

                    <div className="grid grid-cols-2 gap-3 sm:gap-0 mt-2">
                      {/* Kolom 1: Nama PIC */}
                      <div className="flex flex-col gap-1">
                        <span className="sm:hidden text-xs font-medium text-gray-600">Nama PIC</span>
                        <input value={selectedFeedback?.picName} className="w-full border-gray-50 bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-xs sm:text-sm focus:outline-none placeholder:text-[#9A9A9A]" readOnly />
                      </div>

                      {/* Kolom 2: Jumlah Partisipan */}
                      <div className="flex flex-col gap-1">
                        <span className="sm:hidden text-xs font-medium text-gray-600">Jumlah Partisipan</span>
                        <input value={selectedFeedback?.participantCount} className="w-full border-gray-50 bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-xs sm:text-sm focus:outline-none placeholder:text-[#9A9A9A]" readOnly />
                      </div>
                    </div>
                  </div>

                  {/* Ratings Section */}
                  <div className="mt-4 border border-gray-300 rounded-md p-3 sm:p-4">
                    {/* Average Rating */}
                    <div className="flex flex-col items-center justify-center gap-2 border-gray-300 border-b pb-4">
                      <span className="text-sm sm:text-base">Rata-rata rating</span>
                      <span className="font-bold text-xl sm:text-2xl">{selectedFeedback?.averageRating}</span>
                    </div>

                    {/* Rating Grid */}
                    <div className="pt-4 space-y-4">
                      {/* Row 1 */}
                      <div className="flex flex-col sm:flex-row justify-between gap-4 sm:gap-0">
                        <div className="flex flex-col gap-2 w-full sm:w-1/2">
                          <span className="text-xs sm:text-sm">Skor pelayanan tour leader</span>
                          <Rating size={window.innerWidth < 640 ? 28 : 36} readonly value={selectedFeedback?.tourLeaderServiceRating} />
                        </div>
                        <div className="flex w-full sm:w-1/2 justify-start sm:justify-end">
                          <div className="flex flex-col gap-2">
                            <span className="text-xs sm:text-sm">Skor fasilitas</span>
                            <Rating size={window.innerWidth < 640 ? 28 : 36} readonly value={selectedFeedback?.facilityRating} />
                          </div>
                        </div>
                      </div>

                      {/* Row 2 */}
                      <div className="flex flex-col sm:flex-row justify-between gap-4 sm:gap-0">
                        <div className="flex flex-col gap-2 w-full sm:w-1/2">
                          <span className="text-xs sm:text-sm">Skor penampilan tour leader</span>
                          <Rating size={window.innerWidth < 640 ? 28 : 36} readonly value={selectedFeedback?.tourLeaderRating} />
                        </div>
                        <div className="flex w-full sm:w-1/2 justify-start sm:justify-end">
                          <div className="flex flex-col gap-2">
                            <span className="text-xs sm:text-sm">Skor itinerary</span>
                            <Rating size={window.innerWidth < 640 ? 28 : 36} readonly value={selectedFeedback?.itineraryRating} />
                          </div>
                        </div>
                      </div>

                      {/* Row 3 */}
                      <div className="flex justify-start">
                        <div className="flex flex-col gap-2 w-full sm:w-1/2">
                          <span className="text-xs sm:text-sm">Skor dokumentasi</span>
                          <Rating size={window.innerWidth < 640 ? 28 : 36} readonly value={selectedFeedback?.documentationRating} />
                        </div>
                      </div>
                    </div>

                    {/* Comment Section */}
                    <div className="mt-5 pt-4 border-t border-gray-300">
                      <h1 className="font-bold text-sm sm:text-base mb-2">Komentar</h1>
                      <p className="text-justify text-xs sm:text-sm leading-relaxed break-words">{selectedFeedback?.comment}</p>
                    </div>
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
