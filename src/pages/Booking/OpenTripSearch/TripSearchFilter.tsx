import React from "react";
import { Calendar as CalendarIcon, RotateCcw } from "lucide-react";
import { useCategoryList } from "../../../services/trips/use-categories-list";
import dayjs from "dayjs";

interface TripSearchFilterProps {
  selectedDate: string | null;
  onDateChange: (date: string | null) => void;
  selectedDays: number | string | null;
  onDaysChange: (days: number | string | null) => void;
  selectedCategory: number | string | null;
  onCategoryChange: (category: number | string | null) => void;
  minPrice?: number | string | null;
  maxPrice?: number | string | null;
  onMinPriceChange?: (val: string | null) => void;
  onMaxPriceChange?: (val: string | null) => void;
  tripType?: "open" | "private";
  onReset: () => void;
}

export const TripSearchFilter: React.FC<TripSearchFilterProps> = ({
  selectedDate,
  onDateChange,
  selectedDays,
  onDaysChange,
  selectedCategory,
  onCategoryChange,
  minPrice,
  maxPrice,
  onMinPriceChange,
  onMaxPriceChange,
  tripType = "open",
  onReset,
}) => {
  const { data: categoryData } = useCategoryList();
  const categories = categoryData?.items || [];

  const DURATION_OPTIONS = [
    { label: "1 Hari", value: 1 },
    { label: "2 Hari", value: 2 },
    { label: "3 Hari", value: 3 },
    { label: "4 Hari", value: 4 },
    { label: "5 Hari", value: 5 },
    { label: "> 5 Hari", value: 6 },
  ];

  const formatNumber = (value: string | number | null | undefined) => {
    if (!value) return "";
    const clean = String(value).replace(/\D/g, "");
    return clean.replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  };

  const currentMin = minPrice ? Number(String(minPrice).replace(/\D/g, "")) : null;
  const currentMax = maxPrice ? Number(String(maxPrice).replace(/\D/g, "")) : null;

  const isRangeFirst = currentMin === 100000 && currentMax === 500000;
  const isRangeSecond = currentMin === 500000 && currentMax === 1000000;
  const isRangeThird = currentMin === 1000000 && !currentMax;

  const handlePresetSelect = (preset: "first" | "second" | "third") => {
    if (!onMinPriceChange || !onMaxPriceChange) return;
    if (preset === "first") {
      if (isRangeFirst) {
        onMinPriceChange(null);
        onMaxPriceChange(null);
      } else {
        onMinPriceChange("100000");
        onMaxPriceChange("500000");
      }
    } else if (preset === "second") {
      if (isRangeSecond) {
        onMinPriceChange(null);
        onMaxPriceChange(null);
      } else {
        onMinPriceChange("500000");
        onMaxPriceChange("1000000");
      }
    } else if (preset === "third") {
      if (isRangeThird) {
        onMinPriceChange(null);
        onMaxPriceChange(null);
      } else {
        onMinPriceChange("1000000");
        onMaxPriceChange(null);
      }
    }
  };

  return (
    <aside className="w-full lg:w-[280px] xl:w-[320px] flex-shrink-0 lg:sticky lg:top-[88px] z-30 lg:max-h-[calc(100vh-88px)] overflow-y-auto pb-10 pr-1">
      <div className="space-y-4">

        {/* Filter: Berdasarkan Harga (Open Trip Only) */}
        {tripType === "open" && onMinPriceChange && onMaxPriceChange && (
          <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-5">
            <h3 className="text-[15px] font-semibold text-slate-800 mb-4">
              Berdasarkan Harga
            </h3>

            {/* Inputs: Minimal & Maksimal */}
            <div className="flex gap-3 mb-4">
              <div className="w-1/2">
                <label className="text-xs text-slate-500 font-semibold mb-1 block">Minimal</label>
                <div className={`relative flex items-center border border-gray-200 rounded-lg px-2.5 py-1.5 bg-white ${
                  tripType === "private" ? "focus-within:border-[#FE5E00]" : "focus-within:border-primary"
                }`}>
                  <span className="text-xs text-slate-400 font-bold mr-1">Rp</span>
                  <input
                    type="text"
                    value={formatNumber(minPrice)}
                    onChange={(e) => {
                      const clean = e.target.value.replace(/\D/g, "");
                      onMinPriceChange(clean || null);
                    }}
                    placeholder="Minimal"
                    className="w-full text-xs outline-none text-slate-800 font-medium"
                  />
                </div>
              </div>

              <div className="w-1/2">
                <label className="text-xs text-slate-500 font-semibold mb-1 block">Maksimal</label>
                <div className={`relative flex items-center border border-gray-200 rounded-lg px-2.5 py-1.5 bg-white ${
                  tripType === "private" ? "focus-within:border-[#FE5E00]" : "focus-within:border-primary"
                }`}>
                  <span className="text-xs text-slate-400 font-bold mr-1">Rp</span>
                  <input
                    type="text"
                    value={formatNumber(maxPrice)}
                    onChange={(e) => {
                      const clean = e.target.value.replace(/\D/g, "");
                      onMaxPriceChange(clean || null);
                    }}
                    placeholder="Maksimal"
                    className="w-full text-xs outline-none text-slate-800 font-medium"
                  />
                </div>
              </div>
            </div>

            {/* Preset Ranges */}
            <div className="space-y-2.5 border-t border-gray-100 pt-3">
              <label className="flex items-center gap-2 cursor-pointer group">
                <input
                  type="radio"
                  name="priceRange"
                  checked={isRangeFirst}
                  onChange={() => handlePresetSelect("first")}
                  className={`w-4 h-4 cursor-pointer ${
                    tripType === "private"
                      ? "text-[#FE5E00] focus:ring-[#FE5E00] accent-[#FE5E00]"
                      : "text-primary focus:ring-primary accent-primary"
                  }`}
                />
                <span className="text-xs text-slate-600 group-hover:text-slate-900 font-medium">
                  Rp 100.000 - Rp 500.000
                </span>
              </label>

              <label className="flex items-center gap-2 cursor-pointer group">
                <input
                  type="radio"
                  name="priceRange"
                  checked={isRangeSecond}
                  onChange={() => handlePresetSelect("second")}
                  className={`w-4 h-4 cursor-pointer ${
                    tripType === "private"
                      ? "text-[#FE5E00] focus:ring-[#FE5E00] accent-[#FE5E00]"
                      : "text-primary focus:ring-primary accent-primary"
                  }`}
                />
                <span className="text-xs text-slate-600 group-hover:text-slate-900 font-medium">
                  Rp 500.000 - Rp 1.000.000
                </span>
              </label>

              <label className="flex items-center gap-2 cursor-pointer group">
                <input
                  type="radio"
                  name="priceRange"
                  checked={isRangeThird}
                  onChange={() => handlePresetSelect("third")}
                  className={`w-4 h-4 cursor-pointer ${
                    tripType === "private"
                      ? "text-[#FE5E00] focus:ring-[#FE5E00] accent-[#FE5E00]"
                      : "text-primary focus:ring-primary accent-primary"
                  }`}
                />
                <span className="text-xs text-slate-600 group-hover:text-slate-900 font-medium">
                  &gt; Rp 1.000.000
                </span>
              </label>
            </div>
          </div>
        )}

        {/* Filter: Berdasarkan Durasi */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-5">
          <h3 className="text-[15px] font-semibold text-slate-800 mb-4">
            Berdasarkan Durasi
          </h3>
          <div className="grid grid-cols-2 gap-y-4 gap-x-2">
            {DURATION_OPTIONS.map((opt) => {
              const isChecked = String(selectedDays) === String(opt.value);
              return (
                <label
                  key={opt.value}
                  className="flex items-center space-x-2.5 cursor-pointer group"
                >
                  <input
                    type="checkbox"
                    checked={isChecked}
                    onChange={() => {
                      onDaysChange(isChecked ? null : opt.value);
                    }}
                    className={`w-4 h-4 rounded border-gray-300 cursor-pointer ${
                      tripType === "private"
                        ? "text-[#FE5E00] focus:ring-[#FE5E00] accent-[#FE5E00]"
                        : "text-primary focus:ring-primary accent-primary"
                    }`}
                  />
                  <span className="text-[13px] text-slate-600 group-hover:text-slate-900 font-medium">
                    {opt.label}
                  </span>
                </label>
              );
            })}
          </div>
        </div>

        {/* Filter: Berdasarkan Kategori */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-5">
          <h3 className="text-[15px] font-semibold text-slate-800 mb-4">
            Berdasarkan Kategori
          </h3>
          <div className="grid grid-cols-2 gap-y-3.5 gap-x-2">
            {categories.length > 0 ? (
              categories.map((cat: any) => {
                const isChecked = String(selectedCategory) === String(cat.id);
                return (
                  <label
                    key={cat.id}
                    className="flex items-center space-x-3 cursor-pointer group"
                  >
                    <input
                      type="checkbox"
                      checked={isChecked}
                      onChange={() => {
                        onCategoryChange(isChecked ? null : cat.id);
                      }}
                      className={`w-4 h-4 rounded border-gray-300 cursor-pointer ${
                        tripType === "private"
                          ? "text-[#FE5E00] focus:ring-[#FE5E00] accent-[#FE5E00]"
                          : "text-primary focus:ring-primary accent-primary"
                      }`}
                    />
                    <span className="text-[14px] text-slate-700 group-hover:text-slate-900 font-medium line-clamp-1">
                      {cat.name || cat.title}
                    </span>
                  </label>
                );
              })
            ) : (
              <p className="text-xs text-gray-400 col-span-2">
                Memuat kategori...
              </p>
            )}
          </div>
        </div>

        {/* Reset Button */}
        <button
          type="button"
          onClick={onReset}
          className={`w-full text-white font-semibold py-3.5 rounded-xl transition-colors shadow-sm mt-2 flex items-center justify-center gap-2 cursor-pointer ${
            tripType === "private"
              ? "bg-[#FE5E00] hover:bg-[#e05300]"
              : "bg-primary hover:opacity-90"
          }`}
        >
          <RotateCcw className="w-4 h-4" />
          Reset Filter
        </button>
      </div>
    </aside>
  );
};
