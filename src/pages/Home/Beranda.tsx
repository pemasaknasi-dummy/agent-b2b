import React, { useState, useEffect } from "react";
import { Link } from "react-router";
import {
  Plane,
  Train,
  Building2,
  Users,
  UserCircle,
  ChevronLeft,
  ChevronRight,
} from "lucide-react";

import PageMeta from "../../components/common/PageMeta";
import { useBanners, Banner } from "../../services/banners/use-banners";

const FALLBACK_BANNERS: Banner[] = [
  {
    id: 1,
    name: "Jelajahi Pesona Bali",
    imageUrl:
      "https://travelbuddies.co.id/_next/image?url=https%3A%2F%2Fapi.travelbuddies.co.id%2Fuploads%2FBannerDCF202-1782197399364-412927368.jpeg&w=3840&q=75",
    url: "/booking/create",
  },
  {
    id: 2,
    name: "Open Trip Raja Ampat",
    imageUrl:
      "https://images.unsplash.com/photo-1555400038-63f5ba517a47?auto=format&fit=crop&q=80&w=1400",
    url: "/booking/create",
  },
  {
    id: 3,
    name: "Perjalanan Nyaman Antar Kota",
    imageUrl:
      "https://images.unsplash.com/photo-1474487548417-781cb71495f3?auto=format&fit=crop&q=80&w=1400",
    url: "/booking/train",
  },
];

export default function Beranda() {
  const { data, isLoading } = useBanners();
  const [currentSlide, setCurrentSlide] = useState(0);

  const bannerItems =
    data?.items && data.items.length > 0 ? data.items : FALLBACK_BANNERS;

  useEffect(() => {
    if (bannerItems.length <= 1) return;
    const interval = setInterval(() => {
      setCurrentSlide((prev) => (prev + 1) % bannerItems.length);
    }, 5000);
    return () => clearInterval(interval);
  }, [bannerItems.length]);

  const nextSlide = () => {
    setCurrentSlide((prev) => (prev + 1) % bannerItems.length);
  };

  const prevSlide = () => {
    setCurrentSlide(
      (prev) => (prev - 1 + bannerItems.length) % bannerItems.length
    );
  };

  return (
    <>
      <PageMeta
        title="Beranda Agent - Travel Buddies"
        description="Portal Beranda Layanan Produk Agen Travel Buddies."
      />

      <div className="space-y-8">
        {/* Dynamic Hero Image Slider Banner matching HTML reference */}
        {isLoading ? (
          <div className="w-full h-[200px] sm:h-[250px] md:h-[320px] lg:h-[380px] bg-gray-200 animate-pulse rounded-2xl" />
        ) : (
          <div className="relative w-full h-[200px] sm:h-[250px] md:h-[320px] lg:h-[380px] rounded-2xl overflow-hidden shadow-md group bg-gray-900">
            {bannerItems.map((slide, index) => {
              const isExternal = slide.url?.startsWith("http");
              const isCurrent = index === currentSlide;

              const content = (
                <div
                  className={`absolute inset-0 w-full h-full transition-opacity duration-500 ease-in-out ${
                    isCurrent
                      ? "opacity-100 z-10"
                      : "opacity-0 z-0 pointer-events-none"
                  }`}
                >
                  <img
                    src={slide.imageUrl}
                    alt={slide.name}
                    className="w-full h-full object-cover object-center"
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/20 to-transparent" />
                  <div className="absolute bottom-4 sm:bottom-8 left-4 sm:left-8 text-white max-w-xl">
                    <h2 className="text-lg sm:text-3xl md:text-4xl font-extrabold mb-1 sm:mb-2 shadow-sm">
                      {slide.name}
                    </h2>
                  </div>
                </div>
              );

              if (slide.url) {
                return isExternal ? (
                  <a
                    key={slide.id || index}
                    href={slide.url}
                    target="_blank"
                    rel="noopener noreferrer"
                  >
                    {content}
                  </a>
                ) : (
                  <Link key={slide.id || index} to={slide.url}>
                    {content}
                  </Link>
                );
              }

              return <React.Fragment key={slide.id || index}>{content}</React.Fragment>;
            })}

            {/* Slider Controls (Chevron Left / Right) */}
            {bannerItems.length > 1 && (
              <>
                <button
                  type="button"
                  onClick={prevSlide}
                  className="absolute left-4 top-1/2 -translate-y-1/2 w-10 h-10 bg-white/30 hover:bg-white text-white hover:text-primary-500 rounded-full flex items-center justify-center backdrop-blur-sm transition-all opacity-0 group-hover:opacity-100 z-20 cursor-pointer"
                  aria-label="Previous slide"
                >
                  <ChevronLeft className="w-6 h-6" />
                </button>
                <button
                  type="button"
                  onClick={nextSlide}
                  className="absolute right-4 top-1/2 -translate-y-1/2 w-10 h-10 bg-white/30 hover:bg-white text-white hover:text-primary-500 rounded-full flex items-center justify-center backdrop-blur-sm transition-all opacity-0 group-hover:opacity-100 z-20 cursor-pointer"
                  aria-label="Next slide"
                >
                  <ChevronRight className="w-6 h-6" />
                </button>

                {/* Slider Dots */}
                <div className="absolute bottom-4 left-1/2 -translate-x-1/2 flex gap-2 z-20">
                  {bannerItems.map((_, index) => (
                    <button
                      key={index}
                      type="button"
                      onClick={() => setCurrentSlide(index)}
                      className={`h-2 rounded-full transition-all cursor-pointer ${
                        index === currentSlide
                          ? "w-6 bg-white"
                          : "w-2 bg-white/50 hover:bg-white/80"
                      }`}
                      aria-label={`Go to slide ${index + 1}`}
                    />
                  ))}
                </div>
              </>
            )}
          </div>
        )}

        {/* Layanan Produk Section */}
        <section className="space-y-5">
          <div>
            <h2 className="text-2xl font-bold text-gray-900 mb-1">
              Layanan Produk
            </h2>
            <p className="text-sm text-gray-500">
              Pilih produk di bawah ini untuk memulai proses booking baru.
            </p>
          </div>

          {/* Product Cards Grid */}
          <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-4">
            {/* Tiket Pesawat */}
            <Link
              to="/booking/flight"
              className="bg-white rounded-xl border border-gray-200 p-4 shadow-sm hover:shadow-md hover:border-teal-500 transition-all cursor-pointer flex items-center justify-between group relative overflow-hidden"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-lg bg-teal-50 text-teal-600 flex items-center justify-center shrink-0 group-hover:scale-110 transition-transform">
                  <Plane className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-sm font-bold text-gray-900 group-hover:text-teal-500 transition-colors">
                    Tiket Pesawat
                  </h3>
                  <p className="text-[11px] text-gray-500">Pesan Instan</p>
                </div>
              </div>
              <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200 shrink-0">
                Soon
              </span>
            </Link>

            {/* Tiket Kereta Api */}
            <Link
              to="/booking/train"
              className="bg-white rounded-xl border border-gray-200 p-4 shadow-sm hover:shadow-md hover:border-orange-500 transition-all cursor-pointer flex items-center justify-between group relative overflow-hidden"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-lg bg-orange-50 text-orange-500 flex items-center justify-center shrink-0 group-hover:scale-110 transition-transform">
                  <Train className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-sm font-bold text-gray-900 group-hover:text-orange-500 transition-colors">
                    Tiket Kereta Api
                  </h3>
                  <p className="text-[11px] text-gray-500">Cari Rute</p>
                </div>
              </div>
              <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200 shrink-0">
                Soon
              </span>
            </Link>

            {/* Hotel */}
            <Link
              to="/booking/hotel"
              className="bg-white rounded-xl border border-gray-200 p-4 shadow-sm hover:shadow-md hover:border-indigo-500 transition-all cursor-pointer flex items-center justify-between group relative overflow-hidden"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-lg bg-indigo-50 text-indigo-600 flex items-center justify-center shrink-0 group-hover:scale-110 transition-transform">
                  <Building2 className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-sm font-bold text-gray-900 group-hover:text-indigo-600 transition-colors">
                    Hotel
                  </h3>
                  <p className="text-[11px] text-gray-500">Reservasi Kamar</p>
                </div>
              </div>
              <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200 shrink-0">
                Soon
              </span>
            </Link>

            {/* Open Trip */}
            <Link
              to="/booking/open-trip/create"
              className="bg-white rounded-xl border border-gray-200 p-4 shadow-sm hover:shadow-md hover:border-primary-500 transition-all cursor-pointer flex items-center gap-3 group"
            >
              <div className="w-10 h-10 rounded-lg bg-primary-50 text-primary-500 flex items-center justify-center shrink-0 group-hover:scale-110 transition-transform">
                <Users className="w-5 h-5" />
              </div>
              <div>
                <h3 className="text-sm font-bold text-gray-900 group-hover:text-primary-600 transition-colors">
                  Open Trip
                </h3>
                <p className="text-[11px] text-gray-500">Gabung Grup</p>
              </div>
            </Link>

            {/* Private Trip */}
            <Link
              to="/booking/private-trip/create"
              className="bg-white rounded-xl border border-gray-200 p-4 shadow-sm hover:shadow-md hover:border-[#FE5E00] transition-all cursor-pointer flex items-center gap-3 group"
            >
              <div className="w-10 h-10 rounded-lg bg-[#FE5E00]  text-white flex items-center justify-center shrink-0 group-hover:scale-110 transition-transform">
                <UserCircle className="w-5 h-5" />
              </div>
              <div>
                <h3 className="text-sm font-bold text-gray-900 group-hover:text-[#FE5E00]  transition-colors">
                  Private Trip
                </h3>
                <p className="text-[11px] text-gray-500">Trip Eksklusif</p>
              </div>
            </Link>
          </div>
        </section>
      </div>
    </>
  );
}
