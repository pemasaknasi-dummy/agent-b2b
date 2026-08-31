import { DollarSign, Plus, Trash2 } from "lucide-react";

export const OprationalCost = () => {
  // Sample data - bisa diganti dengan state atau props
  const costData = [
    {
      id: 1,
      category: "Tour Leader",
      qty: 2,
      unit: "Unit",
      price: 48000,
      total: "Rp. 50.000",
    },
  ];

  return (
    <div className="ring-2 ring-gray-300 rounded-md mt-6 sm:mt-10 overflow-hidden">
      {/* Header */}
      <div className="bg-green-100 p-4 sm:p-5">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-x-3">
          <div className="flex items-center gap-x-3">
            <div className="bg-green-200 p-2 rounded-lg flex-shrink-0">
              <DollarSign color="green" className="w-6 h-6 sm:w-[30px] sm:h-[30px]" />
            </div>
            <div className="-space-y-1">
              <h1 className="font-bold text-base sm:text-lg">Biaya Operasional</h1>
              <p className="text-gray-500 text-xs sm:text-sm">Standart cost items</p>
            </div>
          </div>

          <button
            className="px-3 py-2 sm:py-1.5 ring-1 ring-gray-300 bg-gray-200 rounded-md 
                           hover:bg-gray-400 transition-colors duration-300 
                           flex items-center gap-2 cursor-pointer w-full sm:w-auto justify-center
                           text-sm sm:text-base"
          >
            <Plus className="w-4 h-4 sm:w-5 sm:h-5" />
            <span>Add Cost</span>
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
                <th className="px-4 py-3 text-center text-sm font-semibold">CATEGORY</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">QTY</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">UNIT</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">HARGA SATUAN</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">TOTAL</th>
                <th className="px-4 py-3 text-center text-sm font-semibold">ACTIONS</th>
              </tr>
            </thead>

            <tbody>
              {costData.length === 0 ? (
                <td className="bg-gray-100 text-center py-5" colSpan={6}>
                  Tidak ada Oprasional cost yang ditambahkan, click "Add Cost" untuk menambahkan
                </td>
              ) : (
                costData.map((item) => (
                  <tr key={item.id} className="border-b hover:bg-gray-50 transition-colors">
                    <td className="px-4 py-3 text-center">
                      <select
                        defaultValue={item.category}
                        className="px-3 py-2 ring-1 ring-gray-400 rounded-md h-10 bg-white
                               focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm
                               cursor-pointer min-w-[140px]"
                      >
                        <option>Tour Leader</option>
                        <option>Tiket Masuk</option>
                        <option>Parkir</option>
                      </select>
                    </td>

                    <td className="px-4 py-3 text-center">
                      <input
                        type="number"
                        defaultValue={item.qty}
                        className="ring-1 ring-gray-400 w-20 h-10 text-center rounded-md
                               focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm"
                      />
                    </td>

                    <td className="px-4 py-3 text-center">
                      <select
                        defaultValue={item.unit}
                        className="px-3 py-2 ring-1 ring-gray-400 rounded-md h-10 bg-white
                               focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm
                               cursor-pointer min-w-[100px]"
                      >
                        <option>Unit</option>
                        <option>Pax</option>
                        <option>Day</option>
                      </select>
                    </td>

                    <td className="px-4 py-3 text-center">
                      <input
                        type="number"
                        defaultValue={item.price}
                        className="ring-1 ring-gray-400 w-28 h-10 text-center rounded-md
                               focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm"
                      />
                    </td>

                    <td className="px-4 py-3 text-center text-sm font-medium text-gray-700">{item.total}</td>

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
          {costData.length === 0 ? (
            <td className="flex items-center justify-center py-5">Tidak ada Oprasional cost yang ditambahkan, click "Add Cost" untuk menambahkan</td>
          ) : (
            costData.map((item) => (
              <div key={item.id} className="border border-gray-300 rounded-lg p-4 space-y-3 bg-white shadow-sm">
                {/* Category */}
                <div className="space-y-2">
                  <label className="text-xs font-semibold text-gray-600 uppercase">Category</label>
                  <select
                    defaultValue={item.category}
                    className="w-full px-3 py-2 ring-1 ring-gray-400 rounded-md h-10 bg-white
                           focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm"
                  >
                    <option>Tour Leader</option>
                    <option>Tiket Masuk</option>
                    <option>Parkir</option>
                  </select>
                </div>

                {/* QTY & Unit Grid */}
                <div className="grid grid-cols-2 gap-3">
                  <div className="space-y-2">
                    <label className="text-xs font-semibold text-gray-600 uppercase">Qty</label>
                    <input
                      type="number"
                      defaultValue={item.qty}
                      className="w-full ring-1 ring-gray-400 h-10 text-center rounded-md
                             focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm"
                    />
                  </div>

                  <div className="space-y-2">
                    <label className="text-xs font-semibold text-gray-600 uppercase">Unit</label>
                    <select
                      defaultValue={item.unit}
                      className="w-full px-3 py-2 ring-1 ring-gray-400 rounded-md h-10 bg-white
                             focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm"
                    >
                      <option>Unit</option>
                      <option>Pax</option>
                      <option>Day</option>
                    </select>
                  </div>
                </div>

                {/* Harga Satuan */}
                <div className="space-y-2">
                  <label className="text-xs font-semibold text-gray-600 uppercase">Harga Satuan</label>
                  <input
                    type="number"
                    defaultValue={item.price}
                    className="w-full ring-1 ring-gray-400 h-10 text-center rounded-md
                           focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm px-2"
                  />
                </div>

                {/* Total & Actions */}
                <div className="flex items-center justify-between pt-2 border-t border-gray-200">
                  <div className="space-y-1">
                    <label className="text-xs font-semibold text-gray-600 uppercase block">Total</label>
                    <span className="text-sm font-semibold text-gray-700">{item.total}</span>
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
