import { Calendar, FileText, MapPin, SlidersVertical, Users } from "lucide-react";

export const TripDetailSection = () => {
  return (
    <div className="ring-2 ring-gray-300 rounded-md overflow-hidden">
      {/* Card RAB TRIP DETAIL */}
      <div className="bg-blue-50 p-4 sm:p-5">
        <div className="flex items-center gap-x-3">
          <div className="bg-blue-200 p-2 rounded-lg flex-shrink-0">
            <FileText color="blue" size={30} className="w-6 h-6 sm:w-[30px] sm:h-[30px]" />
          </div>
          <div className="-space-y-1">
            <h1 className="font-bold text-base sm:text-lg">RAB Trip Details</h1>
            <p className="text-gray-500 text-sm sm:text-base">Rencana Anggaran Biaya</p>
          </div>
        </div>
      </div>

      {/* Field */}
      <div className="bg-white p-4 sm:p-5">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-5">
          {/* TRIP NAME */}
          <div className="flex flex-col gap-y-2 w-full">
            <div className="flex items-center gap-x-2">
              <MapPin size={16} className="text-gray-600 flex-shrink-0" />
              <label htmlFor="trip-name" className="text-sm font-medium text-gray-700">
                Trip Name
              </label>
            </div>

            <input
              type="text"
              id="trip-name"
              value="Snorkeling Di Peucang"
              className="px-3 py-2 ring-1 ring-gray-400 rounded-sm h-10 
                         focus:outline-none focus:ring-2 focus:ring-blue-500 
                         transition-all duration-200 text-sm"
            />
          </div>

          {/* TRIP TYPE */}
          <div className="flex flex-col gap-y-2 w-full">
            <div className="flex items-center gap-x-2">
              <SlidersVertical size={16} className="text-gray-600 flex-shrink-0" />
              <label htmlFor="trip-type" className="text-sm font-medium text-gray-700">
                Trip Type
              </label>
            </div>

            <select
              id="trip-type"
              className="px-3 py-2 ring-1 ring-gray-400 rounded-sm h-10
                         focus:outline-none focus:ring-2 focus:ring-blue-500 
                         transition-all duration-200 text-sm bg-white cursor-pointer"
            >
              <option value="">Open Trip</option>
              <option value="">Private Trip</option>
            </select>
          </div>

          {/* SEASON */}
          <div className="flex flex-col gap-y-2 w-full">
            <div className="flex items-center gap-x-2">
              <Calendar size={16} className="text-gray-600 flex-shrink-0" />
              <label htmlFor="season" className="text-sm font-medium text-gray-700">
                Season
              </label>
            </div>

            <select
              id="season"
              className="px-3 py-2 ring-1 ring-gray-400 rounded-sm h-10
                         focus:outline-none focus:ring-2 focus:ring-blue-500 
                         transition-all duration-200 text-sm bg-white cursor-pointer"
            >
              <option value="">Normal Season</option>
              <option value="">High Season</option>
            </select>
          </div>

          {/* ESTIMASI PAX */}
          <div className="flex flex-col gap-y-2 w-full">
            <div className="flex items-center gap-x-2">
              <Users size={16} className="text-gray-600 flex-shrink-0" />
              <label htmlFor="estimasi-pax" className="text-sm font-medium text-gray-700">
                Estimasi Pax
              </label>
            </div>

            <input
              type="number"
              id="estimasi-pax"
              value="15"
              className="px-3 py-2 ring-1 ring-gray-400 rounded-sm h-10
                         focus:outline-none focus:ring-2 focus:ring-blue-500 
                         transition-all duration-200 text-sm"
            />
          </div>
        </div>
      </div>
    </div>
  );
};
