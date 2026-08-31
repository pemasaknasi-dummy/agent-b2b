import React, { useState } from "react";
import { MapPin, Search } from "lucide-react";
import BookingFlowContainer from "./components/BookingFlowContainer";

const FlightBookingPage: React.FC = () => {
  const [origin, setOrigin] = useState("Jakarta (JKT)");
  const [destination, setDestination] = useState("Denpasar (DPS)");
  const [departureDate, setDepartureDate] = useState("2026-08-01");
  const [returnDate, setReturnDate] = useState("");
  const [passengers, setPassengers] = useState("1 Dewasa, 0 Anak, 0 Bayi");
  const [flightClass, setFlightClass] = useState("Ekonomi");

  return (
    <BookingFlowContainer
      productType="flight"
      title="Pencarian Tiket Pesawat"
      searchFormContent={(onSearch) => (
        <div>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Kota Asal / Bandara</label>
              <div className="relative">
                <MapPin className="w-5 h-5 absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  type="text"
                  value={origin}
                  onChange={(e) => setOrigin(e.target.value)}
                  placeholder="Contoh: Jakarta (JKT)"
                  className="w-full pl-10 pr-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Kota Tujuan / Bandara</label>
              <div className="relative">
                <MapPin className="w-5 h-5 absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  type="text"
                  value={destination}
                  onChange={(e) => setDestination(e.target.value)}
                  placeholder="Contoh: Denpasar (DPS)"
                  className="w-full pl-10 pr-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                />
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Tanggal Berangkat</label>
              <input
                type="date"
                value={departureDate}
                onChange={(e) => setDepartureDate(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent text-slate-700"
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Tanggal Pulang (Opsional)</label>
              <input
                type="date"
                value={returnDate}
                onChange={(e) => setReturnDate(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent text-slate-700"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Penumpang</label>
              <select
                value={passengers}
                onChange={(e) => setPassengers(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-white text-slate-700"
              >
                <option>1 Dewasa, 0 Anak, 0 Bayi</option>
                <option>2 Dewasa, 0 Anak, 0 Bayi</option>
                <option>1 Dewasa, 1 Anak, 0 Bayi</option>
              </select>
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">Kelas Penerbangan</label>
              <select
                value={flightClass}
                onChange={(e) => setFlightClass(e.target.value)}
                className="w-full px-4 py-3 text-sm border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-white text-slate-700"
              >
                <option>Ekonomi</option>
                <option>Bisnis</option>
                <option>First Class</option>
              </select>
            </div>
          </div>

          <div className="flex justify-end pt-4 border-t border-slate-200">
            <button
              type="button"
              onClick={onSearch}
              className="bg-blue-600 hover:bg-blue-700 text-white px-8 py-3 rounded-xl font-bold text-sm transition-colors shadow-sm flex items-center gap-2 cursor-pointer"
            >
              <Search className="w-5 h-5" /> Cari Penerbangan
            </button>
          </div>
        </div>
      )}
    />
  );
};

export default FlightBookingPage;
