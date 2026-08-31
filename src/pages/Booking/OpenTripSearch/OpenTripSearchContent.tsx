import React, { useState, useEffect, useRef } from "react";
import { useNavigate, useSearchParams } from "react-router";
import { Search, ChevronLeft, ChevronRight, ArrowLeft, MapPin } from "lucide-react";
import PageMeta from "../../../components/common/PageMeta";
import { useAuth } from "../../../context/AuthContext";
import { useInfiniteTripList } from "../../../services/trips/use-infinite-trip-list";
import { TripSearchCard } from "./TripSearchCard";
import { TripSearchFilter } from "./TripSearchFilter";
import CreateBooking from "../CreateBooking";

interface OpenTripSearchContentProps {
  tripType?: "open" | "private";
}

export default function OpenTripSearchContent({ tripType }: OpenTripSearchContentProps = {}) {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const { user } = useAuth();
  const agentCommission =
    user?.agent?.commissionPercentage ?? user?.agent?.commisionPercentage ?? 0;

  const currentTripType: "open" | "private" =
    tripType || (searchParams.get("type") as "open" | "private") || "open";

  // Initialize Search & Filter state from URL Search Params for persistence
  const initialQ = searchParams.get("q") || "";
  const initialDate = searchParams.get("date") || null;
  const initialDays = searchParams.get("days") || null;
  const initialCategory = searchParams.get("category") || null;
  const initialMinPrice = searchParams.get("minPrice") || null;
  const initialMaxPrice = searchParams.get("maxPrice") || null;
  const initialTripId = searchParams.get("tripId") ? Number(searchParams.get("tripId")) : null;
  const initialStep = searchParams.get("step") ? Number(searchParams.get("step")) : 1;

  const [searchTerm, setSearchTerm] = useState(initialQ);
  const [debouncedSearch, setDebouncedSearch] = useState(initialQ);
  const [selectedDate, setSelectedDate] = useState<string | null>(initialDate);
  const [selectedDays, setSelectedDays] = useState<number | string | null>(initialDays);
  const [selectedCategory, setSelectedCategory] = useState<number | string | null>(initialCategory);
  const [minPrice, setMinPrice] = useState<string | null>(initialMinPrice);
  const [maxPrice, setMaxPrice] = useState<string | null>(initialMaxPrice);
  const [debouncedMinPrice, setDebouncedMinPrice] = useState<string | null>(initialMinPrice);
  const [debouncedMaxPrice, setDebouncedMaxPrice] = useState<string | null>(initialMaxPrice);
  const [selectedTrip, setSelectedTrip] = useState<any | null>(null);
  const [currentStep, setCurrentStep] = useState<number>(initialStep);

  // Helper to sync state changes into URL search params
  const updateUrlParams = (newParams: Record<string, string | number | null | undefined>) => {
    setSearchParams(
      (prev) => {
        const next = new URLSearchParams(prev);
        Object.entries(newParams).forEach(([key, val]) => {
          if (val !== undefined && val !== null && val !== "") {
            next.set(key, String(val));
          } else {
            next.delete(key);
          }
        });
        return next;
      },
      { replace: true }
    );
  };

  // Sync debounced search input to URL & query
  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(searchTerm);
      updateUrlParams({ q: searchTerm });
    }, 500);
    return () => clearTimeout(handler);
  }, [searchTerm]);

  // Debounce minPrice & maxPrice input to sync URL & query smoothly
  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedMinPrice(minPrice);
      setDebouncedMaxPrice(maxPrice);
      updateUrlParams({ minPrice: minPrice || null, maxPrice: maxPrice || null });
    }, 400);
    return () => clearTimeout(handler);
  }, [minPrice, maxPrice]);

  // Sync filter changes to URL
  const handleDateChange = (date: string | null) => {
    setSelectedDate(date);
    updateUrlParams({ date });
  };

  const handleDaysChange = (days: number | string | null) => {
    setSelectedDays(days);
    updateUrlParams({ days });
  };

  const handleCategoryChange = (category: number | string | null) => {
    setSelectedCategory(category);
    updateUrlParams({ category });
  };

  const handleMinPriceChange = (val: string | null) => {
    setMinPrice(val);
  };

  const handleMaxPriceChange = (val: string | null) => {
    setMaxPrice(val);
  };

  // Sync step & tripId changes from URL Search Params
  useEffect(() => {
    const qParam = searchParams.get("q") || "";
    const dateParam = searchParams.get("date") || null;
    const daysParam = searchParams.get("days") || null;
    const catParam = searchParams.get("category") || null;
    const minPParam = searchParams.get("minPrice") || null;
    const maxPParam = searchParams.get("maxPrice") || null;
    const stepParam = searchParams.get("step") ? Number(searchParams.get("step")) : 1;

    if (qParam !== debouncedSearch) setSearchTerm(qParam);
    if (dateParam !== selectedDate) setSelectedDate(dateParam);
    if (daysParam !== selectedDays) setSelectedDays(daysParam);
    if (catParam !== selectedCategory) setSelectedCategory(catParam);
    if (minPParam !== minPrice) {
      setMinPrice(minPParam);
      setDebouncedMinPrice(minPParam);
    }
    if (maxPParam !== maxPrice) {
      setMaxPrice(maxPParam);
      setDebouncedMaxPrice(maxPParam);
    }
    if (stepParam !== currentStep) setCurrentStep(stepParam);
  }, [searchParams]);

  // Fetch Infinite Trip List from API
  const {
    data,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
    isLoading,
  } = useInfiniteTripList({
    q: debouncedSearch,
    date: selectedDate,
    days: selectedDays,
    category: selectedCategory,
    minPrice: debouncedMinPrice,
    maxPrice: debouncedMaxPrice,
    tripType: currentTripType,
    pageSize: 12,
  });

  // Combine pages items into a flat array
  const rawTrips = data?.pages.flatMap((page) => page.items) ?? [];
  const trips = rawTrips.filter((trip: any) => {
    if (currentTripType === "private") {
      return Boolean(
        trip.isTripGuarantee ||
          (Array.isArray(trip.guaranteeTiers) && trip.guaranteeTiers.length > 0)
      );
    }
    return true;
  });

  // Clear draft & selectedTrip if tripType changes or if non-private trip selected on private mode
  useEffect(() => {
    try {
      const draftStr = sessionStorage.getItem("createBooking_draft");
      if (draftStr) {
        const draft = JSON.parse(draftStr);
        if (draft.selectedTripType && draft.selectedTripType !== currentTripType) {
          sessionStorage.removeItem("createBooking_draft");
          setSelectedTrip(null);
          setCurrentStep(1);
          updateUrlParams({ tripId: null, step: 1 });
        }
      }
    } catch {
      /* ignore */
    }

    if (selectedTrip && currentTripType === "private") {
      const isGuaranteeTrip = Boolean(
        selectedTrip.isTripGuarantee ||
          (Array.isArray(selectedTrip.guaranteeTiers) && selectedTrip.guaranteeTiers.length > 0)
      );
      if (!isGuaranteeTrip) {
        try {
          sessionStorage.removeItem("createBooking_draft");
        } catch {
          /* ignore */
        }
        setSelectedTrip(null);
        setCurrentStep(1);
        updateUrlParams({ tripId: null, step: 1 });
      }
    }
  }, [currentTripType, selectedTrip]);

  // Restore selectedTrip if initialTripId is in URL
  useEffect(() => {
    if (initialTripId && trips.length > 0 && !selectedTrip) {
      const found = trips.find((t: any) => t.id === initialTripId);
      if (found) {
        setSelectedTrip(found);
      }
    }
  }, [initialTripId, trips, selectedTrip]);

  // IntersectionObserver for Infinite Scroll
  const loadMoreRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    if (!hasNextPage || isFetchingNextPage) return;

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          fetchNextPage();
        }
      },
      { threshold: 0.1 }
    );

    if (loadMoreRef.current) {
      observer.observe(loadMoreRef.current);
    }

    return () => observer.disconnect();
  }, [fetchNextPage, hasNextPage, isFetchingNextPage]);

  // Reset all filters and URL params
  const handleResetFilters = () => {
    setSearchTerm("");
    setDebouncedSearch("");
    setSelectedDate(null);
    setSelectedDays(null);
    setSelectedCategory(null);
    setMinPrice(null);
    setMaxPrice(null);
    setDebouncedMinPrice(null);
    setDebouncedMaxPrice(null);
    setSelectedTrip(null);
    updateUrlParams({
      q: null,
      date: null,
      days: null,
      category: null,
      minPrice: null,
      maxPrice: null,
      tripId: null,
      step: null,
    });
  };

  // Select Trip action
  const handleSelectTrip = (trip: any) => {
    setSelectedTrip(trip);
    updateUrlParams({ tripId: trip?.id || null });
  };

  // Continue to Step 2 action
  const handleContinue = () => {
    if (!selectedTrip) return;

    try {
      const existingDraftStr = sessionStorage.getItem("createBooking_draft");
      const existingDraft = existingDraftStr ? JSON.parse(existingDraftStr) : {};
      const updatedDraft = {
        ...existingDraft,
        selectedTrip,
        selectedTripType: currentTripType,
      };
      sessionStorage.setItem("createBooking_draft", JSON.stringify(updatedDraft));
    } catch (err) {
      console.error("Failed to save draft:", err);
    }

    setCurrentStep(2);
    updateUrlParams({ step: 2, tripId: selectedTrip.id });
  };

  // If step 2 is active, render CreateBooking for Step 2 (Pilih Jadwal & Data Peserta)
  if (currentStep === 2 && (selectedTrip || initialTripId)) {
    return (
      <CreateBooking
        initialSelectedTrip={selectedTrip}
        tripType={currentTripType}
        onBackToStep1={() => {
          setCurrentStep(1);
          updateUrlParams({ step: 1 });
        }}
      />
    );
  }

  return (
    <>
      <PageMeta
        title={`${currentTripType === "private" ? "Private Trip" : "Open Trip"} - Travel Buddies Agent`}
        description="Pilih trip paket perjalanan untuk proses booking baru."
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-8 py-6 w-full flex flex-col min-h-[calc(100vh-80px)] pb-24">
        {/* Page Title */}
        <div className="mb-6">
          <h1 className="text-2xl font-bold text-gray-900 mb-1">Booking Baru</h1>
          <p className={`text-lg font-semibold ${currentTripType === "private" ? "text-[#FE5E00]" : "text-primary"}`}>{tripType === "open" ? "Open Trip" : tripType === "private" ? "Private Trip" : null}</p>
        </div>

        {/* Stepper Header */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 mb-6">
          <div className="flex items-center justify-between relative">
            <div className="absolute left-[5%] right-[5%] top-1/2 transform -translate-y-1/2 h-[2px] bg-gray-200 z-0 flex">
              <div className="w-1/3 h-full bg-gray-200" />
              <div className="w-1/3 h-full bg-gray-200" />
              <div className="w-1/3 h-full bg-gray-200" />
            </div>

            {/* Step 1 */}
            <div className="flex flex-row items-center relative z-10 bg-white px-2">
              <div className={`w-8 h-8 rounded-full flex items-center justify-center text-sm font-semibold mr-3 text-white ${
                currentTripType === "private"
                  ? "bg-[#FE5E00] shadow-[0_4px_6px_-1px_rgba(254,94,0,0.3)]"
                  : "bg-primary shadow-[0_4px_6px_-1px_rgba(37,166,221,0.3)]"
              }`}>
                1
              </div>
              <span className="text-sm font-medium whitespace-nowrap text-gray-900">
                Pilih Trip
              </span>
            </div>
            {/* Step 2 */}
            <div className="flex flex-row items-center relative z-10 bg-white px-2">
              <div className="w-8 h-8 rounded-full flex items-center justify-center text-sm font-semibold mr-3 bg-gray-100 text-gray-500">
                2
              </div>
              <span className="text-sm font-medium whitespace-nowrap text-gray-400">
                Pilih Jadwal
              </span>
            </div>
            {/* Step 3 */}
            <div className="flex flex-row items-center relative z-10 bg-white px-2">
              <div className="w-8 h-8 rounded-full flex items-center justify-center text-sm font-semibold mr-3 bg-gray-100 text-gray-500">
                3
              </div>
              <span className="text-sm font-medium whitespace-nowrap text-gray-400">
                Data Peserta
              </span>
            </div>
            {/* Step 4 */}
            <div className="flex flex-row items-center relative z-10 bg-white px-2">
              <div className="w-8 h-8 rounded-full flex items-center justify-center text-sm font-semibold mr-3 bg-gray-100 text-gray-500">
                4
              </div>
              <span className="text-sm font-medium whitespace-nowrap text-gray-400">
                Pembayaran
              </span>
            </div>
          </div>
        </div>

        {/* Highlighted Search Bar */}
        <div className="bg-white p-2.5 rounded-xl shadow-sm border border-gray-200 mb-8 relative z-20">
          <div className={`relative flex items-center w-full h-14 rounded-lg bg-gray-50 border border-gray-200 focus-within:ring-2 transition-all ${
            currentTripType === "private"
              ? "focus-within:ring-[#FE5E00]/20 focus-within:border-[#FE5E00]"
              : "focus-within:ring-primary/20 focus-within:border-primary"
          }`}>
            <div className="grid place-items-center h-full w-14 text-gray-400">
              <Search className="h-6 w-6" />
            </div>
            <input
              type="text"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              placeholder="Cari destinasi, nama trip, atau aktivitas..."
              className="peer h-full w-full outline-none text-base text-gray-700 pr-4 bg-transparent placeholder-gray-400 font-medium"
            />
            <div className="pr-2 hidden sm:block">
              <button
                type="button"
                className={`text-white px-8 py-2 rounded-md font-semibold text-sm transition-colors shadow-sm h-10 cursor-pointer ${
                  currentTripType === "private"
                    ? "bg-[#FE5E00] hover:bg-[#e05300]"
                    : "bg-primary hover:opacity-90"
                }`}
              >
                Cari
              </button>
            </div>
          </div>
        </div>

        {/* Main Content Area: Sidebar + Grid */}
        <div className="flex flex-col lg:flex-row gap-8 relative items-start">
          {/* Sidebar Filter */}
          <TripSearchFilter
            selectedDate={selectedDate}
            onDateChange={handleDateChange}
            selectedDays={selectedDays}
            onDaysChange={handleDaysChange}
            selectedCategory={selectedCategory}
            onCategoryChange={handleCategoryChange}
            minPrice={minPrice}
            maxPrice={maxPrice}
            onMinPriceChange={handleMinPriceChange}
            onMaxPriceChange={handleMaxPriceChange}
            tripType={currentTripType}
            onReset={handleResetFilters}
          />

          {/* Content Grid Area */}
          <div className="flex-1 w-full min-w-0">
            {isLoading ? (
              // Initial Skeleton Grid
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 mb-12">
                {Array.from({ length: 6 }).map((_, i) => (
                  <div
                    key={i}
                    className="bg-white rounded-2xl overflow-hidden shadow-sm border border-gray-200 flex flex-col h-[400px] animate-pulse"
                  >
                    <div className="h-48 w-full bg-slate-200" />
                    <div className="p-4 flex flex-col flex-grow gap-2">
                      <div className="h-6 bg-slate-200 rounded-md w-3/4 mb-2" />
                      <div className="h-4 bg-slate-200 rounded-md w-1/3" />
                    </div>
                    <div className="p-4 pt-0 mt-auto">
                      <div className="h-20 bg-slate-100 rounded-xl mb-4" />
                      <div className="h-10 bg-slate-200 rounded-xl" />
                    </div>
                  </div>
                ))}
              </div>
            ) : trips.length === 0 ? (
              // Empty State
              <div className="py-12 px-4 text-center text-gray-500 bg-white rounded-2xl border border-gray-200 border-dashed flex flex-col items-center justify-center">
                <img
                  src="/images/empty-state.png"
                  alt="Tidak ada trip"
                  className="w-48 h-48 object-contain mb-4"
                  onError={(e) => {
                    e.currentTarget.style.display = "none";
                  }}
                />
                <p className="text-base font-semibold text-gray-800 mb-1">
                  Tidak ada trip yang ditemukan
                </p>
                <p className="text-sm text-gray-500 max-w-sm">
                  Coba ubah kata kunci pencarian atau reset filter.
                </p>
              </div>
            ) : (
              <>
                {/* Trip Cards Grid */}
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 mb-12">
                  {trips.map((trip: any) => {
                    const isSelected = selectedTrip?.id === trip.id;
                    return (
                      <TripSearchCard
                        key={trip.id}
                        trip={trip}
                        isSelected={isSelected}
                        onSelect={handleSelectTrip}
                        commissionPercentage={agentCommission}
                        tripType={currentTripType}
                      />
                    );
                  })}
                </div>

                {/* Infinite Scroll Sentinel / Loading More */}
                <div ref={loadMoreRef} className="py-4 text-center">
                  {isFetchingNextPage && (
                    <div className={`flex items-center justify-center gap-2 text-sm font-medium ${
                      currentTripType === "private" ? "text-[#FE5E00]" : "text-primary"
                    }`}>
                      <div className={`h-5 w-5 animate-spin rounded-full border-2 border-t-transparent ${
                        currentTripType === "private" ? "border-[#FE5E00]" : "border-primary"
                      }`} />
                      Memuat trip lainnya...
                    </div>
                  )}
                  {!hasNextPage && trips.length > 0 && (
                    <p className="text-xs text-gray-400">
                      Semua trip telah ditampilkan
                    </p>
                  )}
                </div>
              </>
            )}
          </div>
        </div>
      </div>

      {/* ════════════════════ Fixed Floating Bottom Bar ════════════════════ */}
      <div className="fixed bottom-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-md border-t border-gray-200/90 shadow-[0_-10px_30px_rgba(0,0,0,0.08)] py-3 px-4 sm:px-6 transition-all duration-300">
        <div className="max-w-7xl mx-auto flex items-center justify-between gap-4">
          {/* Left Side: Back Button & Trip Preview */}
          <div className="flex items-center gap-3 sm:gap-4 min-w-0">
            <button
              type="button"
              onClick={() => navigate("/")}
              className="inline-flex items-center gap-2 px-4 sm:px-5 py-2.5 text-sm font-bold border border-gray-200 rounded-xl text-gray-600 hover:bg-gray-50 transition-all active:scale-95 bg-white shrink-0 cursor-pointer"
            >
              <ArrowLeft size={16} />
              <span>Kembali</span>
            </button>

            {selectedTrip ? (
              <div className="hidden sm:flex items-center gap-3 border-l border-gray-200 pl-4 min-w-0">
                <div className={`w-9 h-9 rounded-lg flex items-center justify-center overflow-hidden shrink-0 ${
                  currentTripType === "private"
                    ? "bg-orange-50 text-[#FE5E00]"
                    : "bg-primary-50 text-primary-500"
                }`}>
                  {selectedTrip.image ||
                  selectedTrip.coverImage ||
                  (Array.isArray(selectedTrip.images) && selectedTrip.images[0]?.url) ? (
                    <img
                      src={
                        selectedTrip.image ||
                        selectedTrip.coverImage ||
                        (Array.isArray(selectedTrip.images) && selectedTrip.images[0]?.url)
                      }
                      alt=""
                      className="w-full h-full object-cover"
                    />
                  ) : (
                    <MapPin size={16} />
                  )}
                </div>
                <div className="text-left min-w-0">
                  <p className="text-[10px] text-gray-400 font-bold uppercase tracking-wider">
                    {tripType === "open" ? "Open Trip" : tripType === "private" ? "Private Trip" : null}
                  </p>
                  <h4 className="text-xs font-extrabold text-gray-800 line-clamp-1">
                    {selectedTrip.cardTitle || selectedTrip.title || selectedTrip.name}
                  </h4>
                </div>
              </div>
            ) : (
              <div className="hidden sm:block border-l border-gray-100 pl-4 text-left">
                <p className="text-xs font-semibold text-gray-400">
                  Pilih salah satu trip untuk melanjutkan
                </p>
              </div>
            )}
          </div>

          {/* Right Side: Next / Action Button */}
          <div className="flex items-center gap-3 sm:gap-5 shrink-0">
            <button
              type="button"
              disabled={!selectedTrip}
              onClick={handleContinue}
              className={`px-6 sm:px-8 py-2.5 sm:py-3 text-sm font-bold text-white rounded-xl transition-all shadow-md active:scale-95 flex items-center justify-center gap-2 disabled:bg-gray-200 disabled:text-gray-400 disabled:shadow-none disabled:cursor-not-allowed cursor-pointer ${
                currentTripType === "private"
                  ? "bg-[#FE5E00] hover:bg-[#e05300] shadow-[#FE5E00]/20"
                  : "bg-primary-600 hover:bg-primary-700 shadow-primary-200"
              }`}
            >
              <span>Lanjutkan</span>
              <ChevronRight size={16} />
            </button>
          </div>
        </div>
      </div>
    </>
  );
}
