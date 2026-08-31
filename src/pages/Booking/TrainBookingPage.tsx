import React, { useState } from "react";
import { Search, Train } from "lucide-react";
import BookingFlowContainer from "./components/BookingFlowContainer";

const TrainBookingPage: React.FC = () => {
  const [originStation, setOriginStation] = useState("Gambir (GMR)");
  const [destinationStation, setDestinationStation] = useState("Bandung (BD)");
  const [departureDate, setDepartureDate] = useState("2026-08-01");
  const [passengers, setPassengers] = useState("1 Dewasa");

  return (
    <BookingFlowContainer
      productType="train"
      title="Pencarian Tiket Kereta Api"
      searchFormContent={(onSearch) => (
        <div>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Stasiun Asal</label>
              <div className="relative">
                <Train className="w-5 h-5 absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  type="text"
                  value={originStation}
                  onChange={(e) => setOriginStation(e.target.value)}
                  placeholder="Contoh: Gambir (GMR)"
                  className="w-full pl-10 pr-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-orange-500 focus:border-transparent"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Stasiun Tujuan</label>
              <div className="relative">
                <Train className="w-5 h-5 absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  type="text"
                  value={destinationStation}
                  onChange={(e) => setDestinationStation(e.target.value)}
                  placeholder="Contoh: Bandung (BD)"
                  className="w-full pl-10 pr-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-orange-500 focus:border-transparent"
                />
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Tanggal Berangkat</label>
              <input
                type="date"
                value={departureDate}
                onChange={(e) => setDepartureDate(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-orange-500 focus:border-transparent text-slate-700"
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Penumpang</label>
              <select
                value={passengers}
                onChange={(e) => setPassengers(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-orange-500 focus:border-transparent bg-white text-slate-700"
              >
                <option>1 Dewasa</option>
                <option>2 Dewasa</option>
                <option>1 Dewasa, 1 Bayi</option>
              </select>
            </div>
          </div>

          <div className="flex justify-end pt-4 border-t border-slate-200">
            <button
              type="button"
              onClick={onSearch}
              className="bg-orange-500 hover:bg-orange-600 text-white px-8 py-3 rounded-xl font-bold text-sm transition-colors shadow-sm flex items-center gap-2 cursor-pointer"
            >
              <Search className="w-5 h-5" /> Cari Kereta
            </button>
          </div>
        </div>
      )}
    />
  );
};

export default TrainBookingPage;
