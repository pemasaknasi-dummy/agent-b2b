import React, { useState } from "react";
import { MapPin, Search } from "lucide-react";
import BookingFlowContainer from "./components/BookingFlowContainer";

const HotelBookingPage: React.FC = () => {
  const [destination, setDestination] = useState("Bali, Indonesia");
  const [checkIn, setCheckIn] = useState("2026-08-01");
  const [checkOut, setCheckOut] = useState("2026-08-03");
  const [guestsAndRooms, setGuestsAndRooms] = useState("1 Kamar, 2 Dewasa, 0 Anak");

  return (
    <BookingFlowContainer
      productType="hotel"
      title="Pencarian Hotel"
      searchFormContent={(onSearch) => (
        <div>
          <div className="mb-6">
            <label className="block text-sm font-medium text-slate-700 mb-2">Kota, Tujuan, atau Nama Hotel</label>
            <div className="relative">
              <MapPin className="w-5 h-5 absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
              <input
                type="text"
                value={destination}
                onChange={(e) => setDestination(e.target.value)}
                placeholder="Contoh: Bali, Indonesia"
                className="w-full pl-10 pr-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Check-in</label>
              <input
                type="date"
                value={checkIn}
                onChange={(e) => setCheckIn(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent text-slate-700"
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Check-out</label>
              <input
                type="date"
                value={checkOut}
                onChange={(e) => setCheckOut(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent text-slate-700"
              />
            </div>
          </div>

          <div className="mb-8">
            <label className="block text-sm font-medium text-slate-700 mb-2">Tamu dan Kamar</label>
            <select
              value={guestsAndRooms}
              onChange={(e) => setGuestsAndRooms(e.target.value)}
              className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent bg-white text-slate-700"
            >
              <option>1 Kamar, 2 Dewasa, 0 Anak</option>
              <option>1 Kamar, 1 Dewasa, 0 Anak</option>
              <option>2 Kamar, 4 Dewasa, 0 Anak</option>
            </select>
          </div>

          <div className="flex justify-end pt-4 border-t border-slate-200">
            <button
              type="button"
              onClick={onSearch}
              className="bg-indigo-600 hover:bg-indigo-700 text-white px-8 py-3 rounded-xl font-bold text-sm transition-colors shadow-sm flex items-center gap-2 cursor-pointer"
            >
              <Search className="w-5 h-5" /> Cari Hotel
            </button>
          </div>
        </div>
      )}
    />
  );
};

export default HotelBookingPage;
