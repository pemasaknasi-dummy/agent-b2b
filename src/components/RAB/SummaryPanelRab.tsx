import { Calculator, Receipt, Send, Truck } from "lucide-react";

export const SummaryPanelRab = () => {
  return (
    <div className="ring-2 ring-gray-300 rounded-lg shadow-lg overflow-hidden">
      {/* Header */}
      <div className="bg-white p-4 sm:p-5 rounded-t-lg">
        <div className="flex items-center gap-x-3">
          <div className="bg-blue-200 p-2 rounded-lg flex-shrink-0">
            <Calculator color="blue" className="w-6 h-6 sm:w-[30px] sm:h-[30px]" />
          </div>
          <div className="-space-y-1">
            <h1 className="font-bold text-base sm:text-lg">Summary</h1>
            <p className="text-gray-500 text-xs sm:text-sm">Cost Breakdown</p>
          </div>
        </div>
      </div>

      {/* Cost Items */}
      <div className="p-4 sm:p-5 bg-white space-y-5 sm:space-y-7">
        {/* Transport Cost */}
        <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-3 sm:gap-0">
          <div className="flex items-start gap-x-3 text-gray-500">
            <Truck className="w-5 h-5 sm:w-6 sm:h-6 flex-shrink-0 mt-0.5" />
            <div className="space-y-1 min-w-0">
              <p className="text-sm sm:text-base">Total biaya transport</p>
              <p className="text-xs sm:text-sm text-gray-400">Medium Bus (1 unit)</p>
            </div>
          </div>
          <p className="font-bold text-sm sm:text-base sm:text-right ml-8 sm:ml-0">Rp. 450.000</p>
        </div>

        {/* Operational Cost */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 sm:gap-0">
          <div className="flex items-center gap-x-3 text-gray-500">
            <Receipt className="w-5 h-5 sm:w-6 sm:h-6 flex-shrink-0" />
            <p className="text-sm sm:text-base">Total biaya operasional</p>
          </div>
          <p className="font-bold text-sm sm:text-base sm:text-right ml-8 sm:ml-0">Rp. 2.500.000</p>
        </div>
      </div>

      {/* Total Section */}
      <div className="bg-white px-4 sm:px-5 pb-4 sm:pb-5">
        <div className="border-t-2 border-gray-300 mb-3 sm:mb-4"></div>

        {/* Total RAB Cost */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 sm:gap-0 mb-4 sm:mb-5">
          <h1 className="text-base sm:text-lg font-medium">Total RAB Cost</h1>
          <p className="font-bold text-lg sm:text-xl text-blue-500">Rp. 2.950.000</p>
        </div>

        {/* HPP per Pax Card */}
        <div className="flex flex-col items-center justify-center gap-2 bg-blue-100/50 ring-2 ring-blue-500 rounded-lg py-4 sm:py-5 px-4">
          <p className="text-gray-500 text-xs sm:text-sm">HPP per pax</p>
          <p className="text-xl sm:text-2xl font-bold text-blue-500">Rp. 187.098</p>
          <p className="text-gray-500 text-xs sm:text-sm text-center">Rp. 2.823.000 / 15 pax</p>
        </div>

        <div className="mt-4 sm:mt-5 border-b-2 border-gray-300"></div>
      </div>

      {/* Submit Button */}
      <div className="bg-white px-4 sm:px-5 pb-4 sm:pb-5">
        <button
          className="flex items-center justify-center py-2.5 sm:py-3 rounded-lg gap-x-2 sm:gap-x-3 
                         bg-blue-500 text-white w-full shadow-lg hover:bg-blue-700 
                         transition-colors duration-300 text-sm sm:text-base font-medium
                         active:scale-[0.98] transform"
        >
          <Send className="w-4 h-4 sm:w-5 sm:h-5" />
          <span>Submit for Review</span>
        </button>
      </div>
    </div>
  );
};
