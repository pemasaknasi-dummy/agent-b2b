import { Plus, Trash2, Truck } from "lucide-react";

export const TransportasiSection = () => {
  const transportData = [
    {
      id: 1,
      paxMin: 1,
      paxMax: 4,
      type: "Ancer",
      capacity: "1 Pax",
      price: 48000,
      status: "Active",
    },
  ];

  return (
    <div className="ring-2 ring-gray-300 rounded-md mt-6 sm:mt-10 overflow-hidden">
      {/* Header */}
      <div className="bg-blue-50 p-4 sm:p-5">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-x-3">
          <div className="flex items-center gap-x-3">
            <div className="bg-blue-200 p-2 rounded-lg flex-shrink-0">
              <Truck color="blue" className="w-6 h-6 sm:w-[30px] sm:h-[30px]" />
            </div>
            <div className="-space-y-1">
              <h1 className="font-bold text-base sm:text-lg">Transportasi</h1>
              <p className="text-gray-500 text-xs sm:text-sm">Auto select by pax range</p>
            </div>
          </div>

          <button className="px-3 py-2 sm:py-1.5 ring-1 ring-gray-300 bg-gray-200 rounded-md  hover:bg-gray-400 transition-colors duration-300  flex items-center gap-2 cursor-pointer w-full sm:w-auto justify-center text-sm sm:text-base">
            <Plus className="w-4 h-4 sm:w-5 sm:h-5" />
            <span>Add Rule</span>
          </button>
        </div>
      </div>

      {/* Main Content */}
      <div className="bg-white p-4 sm:p-5">
        {/* Desktop Table View - Hidden on mobile */}
        <div className="hidden lg:block overflow-x-auto">
          <table className="w-full border-collapse">
            <thead>
              <tr className="bg-gray-200">
                <th className="px-4 py-3 text-center text-sm font-semibold">PAX RANGE</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">TRANSPORT TYPE</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">KAPASITAS</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">HARGA</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">STATUS</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">ACTIONS</th>
              </tr>
            </thead>

            <tbody>
              {transportData.length === 0 ? (
                <td className="bg-gray-100 text-center py-5" colSpan={6}>
                  Tidak ada transportasi yang ditambahkan, click "Add Rule" untuk menambahkan
                </td>
              ) : (
                transportData.map((item) => (
                  <tr key={item.id} className="border-b hover:bg-gray-50 transition-colors">
                    <td className="px-4 py-3 text-center">
                      <div className="flex items-center justify-center gap-x-2">
                        <input type="number" defaultValue={item.paxMin} className="ring-1 ring-gray-400 w-16 h-10 text-center rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm" />
                        <span className="text-gray-500">-</span>
                        <input type="number" defaultValue={item.paxMax} className="ring-1 ring-gray-400 w-16 h-10 text-center rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm" />
                      </div>
                    </td>

                    <td className="px-4 py-3 text-center">
                      <select defaultValue={item.type} className="px-3 py-2 ring-1 ring-gray-400 rounded-md h-10 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm cursor-pointer">
                        <option>Ancer</option>
                        <option>Bus</option>
                        <option>Elf</option>
                      </select>
                    </td>

                    <td className="px-4 py-3 text-center text-sm font-medium">{item.capacity}</td>

                    <td className="px-4 py-3 text-center">
                      <input type="number" defaultValue={item.price} className="ring-1 ring-gray-400 w-28 h-10 text-center rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm" />
                    </td>

                    <td className="px-4 py-3 text-center">
                      <span className="bg-green-200 rounded-full text-green-600 px-3 py-1 text-xs font-medium inline-block">{item.status}</span>
                    </td>

                    <td className="px-4 py-3 text-center">
                      <button className="p-2 hover:bg-red-200/50 rounded-lg transition-colors inline-flex">
                        <Trash2 size={20} className="text-red-600" />
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Mobile/Tablet Card View - Hidden on desktop */}
        <div className="lg:hidden space-y-4">
          {transportData.length === 0 ? (
            <td className="flex items-center justify-center py-5">Tidak ada transportasi yang ditambahkan, click "Add Rule" untuk menambahkan</td>
          ) : (
            transportData.map((item) => (
              <div key={item.id} className="border border-gray-300 rounded-lg p-4 space-y-3 bg-white shadow-sm">
                {/* PAX Range */}
                <div className="space-y-2">
                  <label className="text-xs font-semibold text-gray-600 uppercase">Pax Range</label>
                  <div className="flex items-center gap-x-2">
                    <input type="number" defaultValue={item.paxMin} className="ring-1 ring-gray-400 w-20 h-10 text-center rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm flex-1" />
                    <span className="text-gray-500">-</span>
                    <input type="number" defaultValue={item.paxMax} className="ring-1 ring-gray-400 w-20 h-10 text-center rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm flex-1" />
                  </div>
                </div>

                {/* Transport Type */}
                <div className="space-y-2">
                  <label className="text-xs font-semibold text-gray-600 uppercase">Transport Type</label>
                  <select defaultValue={item.type} className="w-full px-3 py-2 ring-1 ring-gray-400 rounded-md h-10 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm">
                    <option>Ancer</option>
                    <option>Bus</option>
                    <option>Elf</option>
                  </select>
                </div>

                {/* Capacity & Price Grid */}
                <div className="grid grid-cols-2 gap-3">
                  <div className="space-y-2">
                    <label className="text-xs font-semibold text-gray-600 uppercase">Kapasitas</label>
                    <div className="px-3 py-2 bg-gray-50 rounded-md h-10 flex items-center justify-center">
                      <span className="text-sm font-medium">{item.capacity}</span>
                    </div>
                  </div>

                  <div className="space-y-2">
                    <label className="text-xs font-semibold text-gray-600 uppercase">Harga</label>
                    <input type="number" defaultValue={item.price} className="w-full ring-1 ring-gray-400 h-10 text-center rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm px-2" />
                  </div>
                </div>

                {/* Status & Actions */}
                <div className="flex items-center justify-between pt-2 border-t border-gray-200">
                  <div className="space-y-1">
                    <label className="text-xs font-semibold text-gray-600 uppercase block">Status</label>
                    <span className="bg-green-200 rounded-full text-green-600 px-3 py-1 text-xs font-medium inline-block">{item.status}</span>
                  </div>

                  <button className="p-3 hover:bg-red-200/50 rounded-lg transition-colors">
                    <Trash2 size={20} className="text-red-600" />
                  </button>
                </div>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  );
};
