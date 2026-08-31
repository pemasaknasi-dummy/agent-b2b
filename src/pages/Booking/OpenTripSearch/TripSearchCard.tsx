import React from "react";
import { Clock, Star, Check } from "lucide-react";
import { formatRupiah } from "../../../utils/format-rupiah";

interface TripSearchCardProps {
  trip: any;
  isSelected: boolean;
  onSelect: (trip: any) => void;
  commissionPercentage: number;
  tripType?: "open" | "private";
}

export const TripSearchCard: React.FC<TripSearchCardProps> = ({
  trip,
  isSelected,
  onSelect,
  commissionPercentage,
  tripType = "open",
}) => {
  const basePrice = Number(trip.price || trip.publishRate || 0);
  const pct = Number(commissionPercentage || 0);

  const isPrivate = tripType === "private";

  let lowestTierPrice = basePrice;
  let maxPaxCount = 15;
  if (isPrivate && Array.isArray(trip.guaranteeTiers) && trip.guaranteeTiers.length > 0) {
    const lowestTier = trip.guaranteeTiers.reduce(
      (min: any, p: any) => (Number(p.price) < Number(min.price) ? p : min),
      trip.guaranteeTiers[0]
    );
    lowestTierPrice = Number(lowestTier.price || 0);
    maxPaxCount = lowestTier.pax;
  }

  // Pricing calculation using dynamic agent commission:
  const savings = Math.round(basePrice * (pct / 100));
  const agentRate = basePrice - savings;

  const privateAgentRate = Math.round(lowestTierPrice * (1 - pct / 100));

  const durationText =
    typeof trip.duration === "number"
      ? `${trip.duration} Hari`
      : trip.duration || `${trip.days || 1} Hari`;

  const initialCoverImage =
    trip.coverImage ||
    trip.image ||
    (Array.isArray(trip.images) && trip.images[0]?.url) ||
    (Array.isArray(trip.images) && typeof trip.images[0] === "string"
      ? trip.images[0]
      : "/images/empty-state.png");

  const [imgSrc, setImgSrc] = React.useState<string>(
    initialCoverImage || "/images/empty-state.png"
  );

  React.useEffect(() => {
    setImgSrc(initialCoverImage || "/images/empty-state.png");
  }, [initialCoverImage]);

  const rating = trip.rating || 4.8;
  const purchasesText = trip.purchases || `${trip.buyers || 100} user telah membeli`;

  return (
    <div
      onClick={() => onSelect(trip)}
      className={`bg-white rounded-2xl overflow-hidden shadow-sm border hover:shadow-md transition-all duration-300 flex flex-col h-full cursor-pointer relative group ${
        isSelected
          ? isPrivate
            ? "ring-2 ring-[#FE5E00] ring-offset-2 border-[#FE5E00]"
            : "ring-2 ring-primary ring-offset-2 border-primary"
          : "border-gray-200"
      }`}
    >
      {/* Image Section */}
      <div className="relative h-48 w-full overflow-hidden bg-gray-100">
        <img
          src={imgSrc}
          alt={trip.title || trip.name}
          loading="lazy"
          onError={() => setImgSrc("/images/empty-state.png")}
          className={`w-full h-full ${
            imgSrc === "/images/empty-state.png"
              ? "object-contain p-4 bg-gray-50"
              : "object-cover"
          } group-hover:scale-105 transition-transform duration-500`}
        />
        {/* Duration / Private Badge - Glassmorphism */}
        <div className="absolute top-3 right-3 bg-white/95 backdrop-blur-sm text-slate-800 text-[11px] font-bold px-3 py-1.5 rounded-full flex items-center shadow-lg border border-slate-100/50">
          <span className={`${isPrivate ? "text-[#FE5E00]" : "text-primary"} flex items-center mr-1`}>
            <Clock className="h-3 w-3" />
          </span>
          {durationText}
        </div>
      </div>

      {/* Content Section */}
      <div className="p-4 flex flex-col flex-grow">
        <h3 className="font-bold text-gray-900 text-lg mb-2 leading-tight line-clamp-2">
          {trip.title || trip.name}
        </h3>

        {/* Rating & Purchases */}
        <div className="flex items-center mb-1">
          <Star className="h-4 w-4 text-amber-400 fill-amber-400 mr-1" />
          <span className="text-sm font-bold text-gray-700 mr-1.5">
            {rating}
          </span>
          <span className="text-xs text-gray-500 font-medium">
            · {purchasesText}
          </span>
        </div>
      </div>

      {/* Footer: Pricing & Action */}
      <div className="p-4 pt-0 mt-auto">
        {isPrivate ? (
          /* Pricing Box - Contextual Private Trip Style */
          <div className="bg-orange-50/50 rounded-xl p-3.5 mb-4 border border-orange-100/70 flex flex-col">
            <span className="text-[11px] text-slate-500 font-medium mb-1">
              Estimasi harga agent termurah
            </span>
            <div className="flex items-baseline gap-1">
              <span className="text-xl font-black tracking-tight text-[#FE5E00] leading-none">
                {formatRupiah(privateAgentRate)}
              </span>
              <span className="text-[12px] font-bold text-slate-400">/pax</span>
            </div>

            <div className="mt-2.5 pt-2.5 border-t border-dashed border-orange-200/70 flex items-start gap-2">
              <div className="bg-orange-100/80 text-[#FE5E00] rounded-md p-1 shrink-0">
                <Clock className="h-3.5 w-3.5" />
              </div>
              <p className="text-[11px] text-slate-600 leading-tight pt-0.5">
                Berlaku pemesanan rombongan <strong className="text-slate-800">{maxPaxCount} Pax</strong>
              </p>
            </div>
          </div>
        ) : (
          /* Pricing Box - Receipt Style */
          <div className="bg-slate-50 rounded-xl p-3.5 mb-4 flex flex-col gap-2 border border-slate-100">
            {/* Normal Price */}
            <div className="flex justify-between items-center">
              <span className="text-[11px] text-slate-500 font-medium">
                Harga Normal
              </span>
              <span className="text-[11px] font-semibold text-slate-400 line-through text-right">
                {formatRupiah(basePrice)}
              </span>
            </div>

            {/* Savings */}
            <div className="flex justify-between items-center">
              <span className="text-[11px] text-slate-500 font-medium">
                Lebih Hemat
              </span>
              <span className="text-[11px] font-bold text-emerald-500 text-right">
                {formatRupiah(savings)}
              </span>
            </div>

            <div className="border-t border-dashed border-slate-200 my-0.5" />

            {/* Final Price (Harga Agent) */}
            <div className="flex flex-col items-start pt-1">
              <span className="text-xs font-bold text-slate-700">
                Harga Agent
              </span>
              <span className="text-lg font-black tracking-tight text-right text-primary">
                {formatRupiah(agentRate)}
              </span>
            </div>
          </div>
        )}

        {/* Select Button */}
        <button
          type="button"
          className={`w-full py-2.5 rounded-xl text-sm font-bold transition-all duration-200 flex items-center justify-center gap-2 cursor-pointer ${
            isSelected
              ? isPrivate
                ? "bg-[#FE5E00] text-white shadow-md shadow-[#FE5E00]/20"
                : "bg-primary text-white shadow-md"
              : isPrivate
                ? "bg-white text-[#FE5E00] border border-[#FE5E00] hover:bg-[#FE5E00] hover:text-white hover:border-transparent"
                : "bg-white text-primary border border-primary hover:bg-primary hover:text-white hover:border-transparent"
          }`}
        >
          {isSelected && <Check className="h-4 w-4" />}
          {isSelected ? "Terpilih" : "Pilih"}
        </button>
      </div>
    </div>
  );
};
