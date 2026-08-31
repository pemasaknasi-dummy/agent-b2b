import { useForm } from "react-hook-form";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageTitle from "../../components/common/PageTitle";
import { Calendar, Search, Users, Trash2 } from "lucide-react";
import "react-day-picker/dist/style.css";
import { DayPicker, DateRange } from "react-day-picker";
import { TextInput } from "../../components/form-input/text-input";
import React, { useEffect, useState } from "react";
import { Combobox, Tab } from "@headlessui/react";
import { getSession } from "../../utils/session";
import { API_URL } from "../../constants/constants";
import toast from "react-hot-toast";
import { useNavigate, useParams } from "react-router";
import { useCategoryList } from "../../services/trips/use-categories-list";
import { Select } from "../../components/form-input/dropdown";
import { FacilityModal } from "./components/FacilityModal";
import { ItineraryModal } from "./components/ItineraryModal";
import dayjs from "dayjs";
import { AvailableDateModal } from "./components/AvailableDateModal";
import { ExcludeModal } from "./components/ExcludeModal";
import { useAuth } from "../../context/AuthContext";
import Button from "../../components/ui/button/Button";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Itinerary, TripAdditionals, TripDetail } from "./type";
import { DestinationDetail } from "../Destination/type";
import { formatRupiah } from "../../utils/format-rupiah";
import PriceChangeReasonModal from "../../components/modals/PriceChangeReasonModal";

interface SelectProps {
  id: string;
  label: string;
}

function classNames(...classes: any[]) {
  return classes.filter(Boolean).join(" ");
}

interface DateEntry {
  date: string;
  quota: string;
  minimum: string;
  price?: number | null;
}

interface MonthDates {
  month: string;
  dates: DateEntry[];
}

export default function TripForm() {
  const { permissions } = useStoredPermissions();
  const { id } = useParams();
  const { logout } = useAuth();
  // Trip states
  const [isSubmitting, setIsSubmitting] = useState(false);

  const [selectedDays, setSelectedDays] = useState<SelectProps | null>(null);
  const [includes, setIncludes] = useState<string[]>([""]);
  const [savedIncludes, setSavedIncludes] = useState<string[]>([]);
  const [excludes, setExcludes] = useState<string[]>([""]);
  const [savedExcludes, setSavedExcludes] = useState<string[]>([]);
  const [sections, setSections] = useState<string[]>([]);
  const [itineraries, setItineraries] = useState<Itinerary[]>([
    {
      activities: [],
    },
  ]);
  const [savedItineraries, setSavedItineraries] = useState<Itinerary[]>([
    {
      activities: [],
    },
  ]);

  const [availableDates, setAvailableDates] = useState([
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
  ]);
  const [savedAvailableDates, setSavedAvailableDates] = useState([
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
    {
      dates: [
        {
          date: "",
          quota: "",
          minimum: "",
        },
      ],
    },
  ]);

  // Itinerary
  const [selectedDay, setSelectedDay] = useState(0);

  // AvailableDates
  // const [selectedYear, setSelectedYear] = useState(dayjs().format("YYYY"));
  const [selectedYear, setSelectedYear] = useState<SelectProps | null>({
    id: (2026).toString(),
    label: `${2026}`,
  });
  const [selectedMonth, setSelectedMonth] = useState(selectedYear?.id === "2025" ? 11 : 0);

  const isAllAvailableDateEmpty = availableDates.every((item) =>
    item.dates
      // Only consider dates that match the selected year (or all if no year selected)
      .filter((d) => {
        if (!d?.date) return true;
        if (!selectedYear?.id) return true;
        return dayjs(d.date).format("YYYY") === selectedYear.id;
      })
      .every((d) => d?.date?.trim() === "" && d?.quota?.trim() === "" && d?.minimum?.trim() === ""),
  );

  const [isShowExcludeModal, setIsShowExcludeModal] = useState(false);
  const [isShowFacilityModal, setIsShowFacilityModal] = useState(false);
  const [isShowItineraryModal, setIsShowItineraryModal] = useState(false);
  const [isShowAvailableDatesModal, setIsShowAvailableDatesModal] = useState(false);

  // STATE Choose Destination
  const [results, setResults] = useState<any[]>([]);
  const [selected, setSelected] = useState<any | null>(null);
  const [isSelectedDestination, setIsSelectedDestination] = useState<boolean>(false);
  const [selectedDestination, setSelectedDestination] = useState<Partial<DestinationDetail>>({});
  const [destinationInputTerm, setDestinationInputTerm] = useState<string>("");
  const [destinationInputFinal, setDestinationInputFinal] = useState<string>("");
  const [lastValidSelectedDestination, setLastValidSelectedDestination] = useState<Partial<DestinationDetail>>({});
  const [isFocus, setIsFocus] = useState<boolean>(false);

  // Trip Additionals
  const [tripAdditionals, setTripAdditionals] = useState<TripAdditionals[]>([]);

  // Date Range Prices
  interface DateRangePrice {
    id: string;
    range: DateRange | undefined;
    price: string;
  }
  const [dateRangePrices, setDateRangePrices] = useState<DateRangePrice[]>([]);

  const navigate = useNavigate();

  const [albums, setAlbums] = useState<{ name: string; images: (File | string | null)[] }[]>([{ name: "", images: [null, null, null, null, null] }]);
  const { data: categoryList } = useCategoryList();

  const categoriesData = categoryList?.items?.map((cat) => {
    return {
      id: cat.id,
      title: cat.name,
      selected: false,
    };
  });

  const {
    register,
    unregister,
    handleSubmit,
    formState: { errors, isSubmitted },
    watch,
    setValue,
    control,
  } = useForm<any>({
    mode: "onChange",
  });
  const [isDraft, setIsDraft] = useState<boolean>(false);
  const [categories, setCategories] = useState<number[]>([]);
  const [displayPrices, setDisplayPrices] = useState({
    price: "",
    basePrice: "",
    promoPrice: "",
    otaPrice: "",
    agentPrice: "",
    marketplacePrice: "",
  });

  // Price change tracking states
  const [originalPrices, setOriginalPrices] = useState<any>(null);
  const [priceChangeReason, setPriceChangeReason] = useState<string>("");
  const [showPriceReasonModal, setShowPriceReasonModal] = useState(false);
  const [pendingPriceChanges, setPendingPriceChanges] = useState<any[]>([]);
  const [pendingSubmitData, setPendingSubmitData] = useState<any>(null);

  const handleChangeCategories = (catId: number) => {
    if (!categories?.includes(catId)) {
      setCategories((prev) => [...prev, catId]);
    } else {
      const newArr = categories?.filter((cat) => cat !== catId);
      setCategories(newArr);
    }
  };

  useEffect(() => {
    const fetchTripById = async () => {
      const res = await fetch(`${API_URL}/trips/${id}?source=cms`, {
        method: "GET",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
      });

      const tripData: TripDetail = await res.json();
      if (res.ok) {
        await fetch(`${API_URL}/destinations/${tripData?.destinations[0]?.id}`)
          .then((res) => res.json())
          .then((data) => {
            setSelectedDestination(data);
            setValue("destination", data.id);
          })
          .catch((err) => console.error(err));
        setValue("title", tripData?.title);
        setValue("subtitle", tripData?.subtitle);
        setValue("location", tripData?.location);
        setValue("description", tripData?.description);
        setValue("price", tripData?.price);
        setValue("basePrice", tripData?.basePrice);
        setValue("promoPrice", tripData?.promoPrice);
        setValue("otaPrice", tripData?.otaPrice);
        setValue("agentPrice", tripData?.agentPrice);
        setValue("marketplacePrice", tripData?.marketplacePrice);
        setSavedIncludes(tripData?.inclusions);
        setIncludes(tripData?.inclusions);
        setSavedExcludes(tripData?.exclusions);
        setExcludes(tripData?.exclusions);
        // setSavedItineraries(tripData?.itineraries);
        // setItineraries(tripData?.itineraries);

        setDisplayPrices({
          price: Number(tripData?.price)?.toLocaleString("id-ID") || "",
          basePrice: Number(tripData?.basePrice)?.toLocaleString("id-ID") || "",
          promoPrice: Number(tripData?.promoPrice)?.toLocaleString("id-ID") || "",
          otaPrice: Number(tripData?.otaPrice)?.toLocaleString("id-ID") || "",
          agentPrice: Number(tripData?.agentPrice)?.toLocaleString("id-ID") || "",
          marketplacePrice: Number(tripData?.marketplacePrice)?.toLocaleString("id-ID") || "",
        });

        // Store original prices for comparison
        setOriginalPrices({
          price: tripData?.price,
          basePrice: tripData?.basePrice,
          promoPrice: tripData?.promoPrice,
          otaPrice: tripData?.otaPrice,
          agentPrice: tripData?.agentPrice,
          marketplacePrice: tripData?.marketplacePrice,
        });

        setItineraries(() => {
          // Clone previous itineraries
          const updated = [...tripData?.itineraries];

          // If selectedDays > current length → add new empty itineraries
          if (tripData?.days > updated.length) {
            const newItins = Array.from({ length: tripData?.days - updated.length }, () => ({ activities: [] }));
            return [...updated, ...newItins];
          }

          // If selectedDays < current length → slice down
          if (tripData?.days < updated.length) {
            return updated.slice(0, tripData?.days);
          }

          // If same length, do nothing
          return updated;
        });
        setSavedItineraries((_prev) => {
          // Clone previous itineraries
          const updated = [...tripData?.itineraries];

          // If selectedDays > current length → add new empty itineraries
          if (tripData?.days > updated.length) {
            const newItins = Array.from({ length: tripData?.days - updated.length }, () => ({ activities: [] }));
            return [...updated, ...newItins];
          }

          // If selectedDays < current length → slice down
          if (tripData?.days < updated.length) {
            return updated.slice(0, tripData?.days);
          }

          // If same length, do nothing
          return updated;
        });

        setSections(tripData?.sections);
        setSelectedDays({
          id: tripData?.days?.toString(),
          label: tripData?.days?.toString(),
        });
        setValue("selectedDay", {
          id: tripData?.days?.toString(),
          label: tripData?.days?.toString(),
        });
        setDestinationInputTerm(tripData?.destinations[0]?.title);
        // Set album
        if (tripData?.images?.length) {
          const updatedAlbums = tripData.images.map((album: any) => ({
            name: album.name || "",
            images: [...(album.images || []).slice(0, 5), ...Array(5 - (album.images?.length || 0)).fill(null)],
          }));

          setAlbums(updatedAlbums);
        } else {
          // fallback: 1 empty album
          setAlbums([{ name: "", images: Array(5).fill(null) }]);
        }

        // Set categories
        if (categoriesData && tripData?.categories) {
          setCategories(tripData?.categories?.map((c) => c.id));
        } else if (categoriesData) {
          // fallback if destinationData.categories is empty
          setCategories([]);
        }

        // Set available dates
        // ✅ Available Dates (12 months, mapped by actual month)
        const formattedAvailableDates: MonthDates[] = Array.from({ length: 12 }, (_, i) => ({
          month: new Date(2000, i).toLocaleString("id-ID", { month: "long" }),
          dates: [],
        }));

        if (tripData?.availableDates?.length) {
          tripData.availableDates.forEach((item) => {
            if (item.date) {
              const monthIndex = new Date(item.date).getMonth(); // 0 = Jan, 11 = Dec
              const dateEntry: DateEntry = {
                date: item.date,
                quota: item.quota?.toString() || "",
                minimum: item.minimum?.toString() || "",
                price: item.price,
              };

              // ✅ Append instead of overwrite
              formattedAvailableDates[monthIndex].dates.push(dateEntry);
            }
          });
        }

        if (tripData?.additionals?.length) {
          setTripAdditionals(
            tripData.additionals.map((ta) => ({
              id: ta.id,
              tripId: ta.tripId,
              additionalId: ta.additionalId,
              isRequired: ta.isRequired,
            })),
          );
        } else {
          setTripAdditionals([]);
        }

        // Load date range prices from backend
        if (tripData?.dateRangePrices?.length) {
          setDateRangePrices(
            tripData.dateRangePrices.map((drp: any, index: number) => ({
              id: `${Date.now()}-${index}`,
              range:
                drp.from && drp.to
                  ? {
                      from: new Date(drp.from),
                      to: new Date(drp.to),
                    }
                  : undefined,
              price: drp.price ? drp.price.toLocaleString("id-ID") : "",
            })),
          );
        } else {
          setDateRangePrices([]);
        }

        // Fill empty months with a single empty date input
        for (let i = 0; i < 12; i++) {
          if (formattedAvailableDates[i].dates.length === 0) {
            formattedAvailableDates[i].dates = [{ date: "", quota: "", minimum: "", price: null }];
          }
        }

        setSavedAvailableDates(formattedAvailableDates);
        setAvailableDates(formattedAvailableDates);
      }
    };
    if (!!id) {
      fetchTripById();
    }
  }, [id]);

  const onSubmit = async (status: string, values: any, providedReason?: string) => {
    setIsSubmitting(true);
    try {
      // Check for price changes (only for existing trips)
      // TODO: Enable it after testing
      if (id && originalPrices) {
        const normalizeForComparison = (value: string | number | null | undefined) => {
          if (!value) return null;
          const num = typeof value === "string" ? parseFloat(value.replace(/\D/g, "")) : parseFloat(String(value));
          return isNaN(num) || num === 0 ? null : num;
        };

        const priceChanges = [];
        const priceFields = ["price", "basePrice", "promoPrice", "otaPrice", "agentPrice", "marketplacePrice"];

        for (const field of priceFields) {
          const oldValue = normalizeForComparison(originalPrices[field as keyof typeof displayPrices]);
          const newValue = normalizeForComparison(displayPrices[field as keyof typeof displayPrices]);

          if (oldValue !== newValue) {
            priceChanges.push({
              field,
              oldPrice: oldValue,
              newPrice: newValue,
            });
          }
        }

        // If prices changed and no reason provided (and not re-submission with reason), show modal
        const reasonToUse = providedReason || priceChangeReason;
        if (priceChanges.length > 0 && !reasonToUse.trim()) {
          setPendingPriceChanges(priceChanges);
          setShowPriceReasonModal(true);
          setIsSubmitting(false);
          console.log("returned");
          return; // Wait for reason from modal
        }
      }

      // Upload all images per album
      const uploadedAlbums = await Promise.all(
        albums.map(async (album) => {
          const uploadedImages = await Promise.all(
            album.images.map(async (img) => {
              if (!img) return null; // skip empty slots
              if (typeof img === "string") return img; // already a URL

              const formData = new FormData();
              formData.append("file", img);

              const res = await fetch(`${API_URL}/upload`, {
                method: "POST",
                body: formData,
              });

              const data = await res.json();

              if (!res.ok) {
                throw new Error(data?.message || "Upload failed");
              }
              return data.url; // the uploaded image URL
            }),
          );

          return {
            name: album.name,
            images: uploadedImages.filter(Boolean), // remove nulls
          };
        }),
      );

      // Transform Itineraries
      const sortedItineraries = itineraries.map((day) => ({
        ...day,
        activities: [...day.activities].sort((a, b) => {
          // Ubah time "HH:mm" jadi menit total agar mudah dibandingkan
          const [aHour, aMin] = a.time.split(":").map(Number);
          const [bHour, bMin] = b.time.split(":").map(Number);
          const aTotal = aHour * 60 + aMin;
          const bTotal = bHour * 60 + bMin;
          return aTotal - bTotal;
        }),
      }));

      const normalizePrice = (value: string | number | null) => {
        // remove all non-digit character
        const num = Number(String(value).replace(/\D/g, ""));

        // if result 0, NaN, or "" → return null
        return !num ? null : num;
      };

      // Prepare payload
      const payload = {
        title: values.title,
        subtitle: values.subtitle,
        location: values.location,
        description: values.description,
        days: selectedDays?.id,
        destinationId: selectedDestination?.id,
        inclusions: includes,
        exclusions: excludes,
        itineraries: sortedItineraries,
        price: normalizePrice(displayPrices.price),
        promoPrice: normalizePrice(displayPrices.promoPrice),
        basePrice: normalizePrice(displayPrices.basePrice),
        otaPrice: normalizePrice(displayPrices.otaPrice),
        agentPrice: normalizePrice(displayPrices.agentPrice),
        marketplacePrice: normalizePrice(displayPrices.marketplacePrice),
        albums: uploadedAlbums,
        categories: categories,
        availableDates: availableDates,
        dateRangePrices: dateRangePrices.map((drp) => ({
          from: drp.range?.from ? drp.range.from.toISOString() : null,
          to: drp.range?.to ? drp.range.to.toISOString() : null,
          price: normalizePrice(drp.price),
        })),
        sections,
        tripAdditionals,
        statusPublish: status,
        priceChangeReason: providedReason || priceChangeReason || null, // Include price change reason (prioritize provided reason)
      };

      if (watch("promoPrice") && watch("promoPrice") < watch("basePrice")) {
        toast.error("Harga promo tidak boleh lebih rendah dari harga dasar", {
          position: "top-center",
        });
        return;
      }
      // POST or PUT depending on `id`
      const url = id ? `${API_URL}/trips/${id}` : `${API_URL}/trips`;
      const method = id ? "PUT" : "POST";

      const res = await fetch(url, {
        method,
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
        body: JSON.stringify(payload),
      });

      const data = await res.json();

      if (res.ok) {
        toast.success(`Berhasil menyimpan data trip`, {
          position: "top-center",
        });
        setTimeout(() => navigate("/trip"), 1000);
      } else {
        if (res.status === 403) {
          logout();
        }
        toast.error(data?.error ?? `Gagal ${id ? "mengupdate" : "membuat"} data trip`, {
          position: "top-center",
        });
      }
      setIsSubmitting(false);
    } catch (err: any) {
      setIsSubmitting(false);
      console.error("Failed to submit destination:", err);
      toast.error(err.message || "Upload failed", { position: "top-center" });
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleChangeSection = (type: string) => {
    if (sections?.includes(type)) {
      const newArr = sections?.filter((s) => s !== type);
      setSections(newArr);
    } else {
      setSections([...sections, type]);
    }
  };

  // Function to handle image upload
  const handleImageUpload = (albumIndex: number, imageIndex: number) => {
    if (seeOnly) return;
    const input = document.createElement("input");
    input.type = "file";
    input.accept = "image/*";

    input.onchange = (e: any) => {
      const file = e.target.files[0];
      if (file) {
        setAlbums((prev) =>
          prev.map((album, i) =>
            i === albumIndex
              ? {
                  ...album,
                  images: album.images.map((img, j) => (j === imageIndex ? file : img)),
                }
              : album,
          ),
        );
      }
    };

    input.click();
  };

  const handleRemoveImage = (albumIndex: number, imageIndex: number) => {
    setAlbums((prev) =>
      prev.map((album, i) =>
        i === albumIndex
          ? {
              ...album,
              images: album.images.map((img, j) => (j === imageIndex ? null : img)),
            }
          : album,
      ),
    );
  };

  const handlePriceChange = (e: React.ChangeEvent<HTMLInputElement>, type: string) => {
    const rawValue = e.target.value;
    const onlyNumbers = rawValue.replace(/\D/g, "");
    const numericValue = Number(onlyNumbers) || null;

    setValue(type, numericValue);
    setDisplayPrices((prev) => ({
      ...prev,
      [type]: onlyNumbers === "" ? "" : numericValue?.toLocaleString("id-ID"),
    }));
  };

  const updateAlbumName = (albumIndex: number, value: string) => {
    setAlbums((prev) => prev.map((album, i) => (i === albumIndex ? { ...album, name: value } : album)));
  };

  const addAlbum = () => {
    setAlbums([...albums, { name: "", images: [null, null, null, null, null] }]);
  };

  const addFacility = () => {
    setIncludes([...includes, ""]);
  };

  const addExclude = () => {
    setExcludes([...excludes, ""]);
  };

  const addDay = () => {
    setItineraries([
      ...itineraries,
      {
        activities: [
          {
            time: "",
            activity: "",
          },
        ],
      },
    ]);
  };

  const addActivity = (dayIndex: number) => {
    const updated = itineraries.map((day, idx) => {
      if (idx === dayIndex) {
        return {
          ...day,
          activities: [
            ...day.activities,
            {
              time: "",
              activity: "",
            },
          ],
        };
      }
      return day;
    });
    setItineraries(updated);
  };

  const addAvailableDate = (monthIndex: number) => {
    const updated = availableDates.map((availableDate, idx) => {
      if (idx === monthIndex) {
        return {
          ...availableDate,
          dates: [
            ...availableDate.dates,
            {
              date: "",
              quota: "",
              minimum: "",
            },
          ],
        };
      }
      return availableDate;
    });
    setAvailableDates(updated);
  };

  const onDeleteFacility = (index: number) => {
    const newArr = includes?.filter((_, facilityIdx) => facilityIdx !== index);
    if (includes?.length > 1) {
      setIncludes(newArr);
    }
  };

  const onDeleteExclude = (index: number) => {
    const newArr = excludes?.filter((_, excludeIdx) => excludeIdx !== index);
    if (excludes?.length > 1) {
      setExcludes(newArr);
    }
  };

  const onDeleteActivity = (dayIndex: number, activityIndex: number) => {
    const updated = itineraries.map((day, dIdx) => {
      if (dIdx === dayIndex) {
        return {
          ...day,
          activities: day.activities.filter((_, aIdx) => aIdx !== activityIndex),
        };
      }
      return day;
    });
    if (itineraries[selectedDay].activities.length > 1) {
      setItineraries(updated);
    }
  };

  const onDeleteAvailableDate = (monthIndex: number, availableDateIndex: number) => {
    const updated = availableDates.map((availableDate, aIdx) => {
      if (aIdx === monthIndex) {
        if (availableDates[selectedMonth].dates.length > 1) {
          return {
            ...availableDate,
            dates: availableDate.dates.filter((_, avIdx) => avIdx !== availableDateIndex),
          };
        } else {
          return {
            ...availableDate,
            dates: [
              {
                date: "",
                quota: "",
                minimum: "",
              },
            ],
          };
        }
      }
      return availableDate;
    });
    setAvailableDates(updated);
  };

  const handleChangeFacility = (e: React.ChangeEvent<HTMLInputElement>, index: number) => {
    const updated = includes?.map((a, aIdx) => {
      if (aIdx === index) {
        return e.target.value;
      }
      return a;
    });
    setIncludes(updated);
  };

  const handleChangeExclude = (e: React.ChangeEvent<HTMLInputElement>, index: number) => {
    const updated = excludes?.map((a, aIdx) => {
      if (aIdx === index) {
        return e.target.value;
      }
      return a;
    });
    setExcludes(updated);
  };

  const handleChangeActivity = (e: React.ChangeEvent<HTMLInputElement>, dayIndex: number, activityIndex: number, field: "time" | "activity") => {
    const updated = itineraries.map((day, dIdx) => {
      if (dIdx === dayIndex) {
        const updatedActivities = day.activities.map((act, aIdx) => {
          if (aIdx === activityIndex) {
            return {
              ...act,
              [field]: e.target.value,
            };
          }
          return act;
        });
        return { ...day, activities: updatedActivities };
      }
      return day;
    });
    setItineraries(updated);
  };

  const handleChangeAvailableDate = (e: Date | undefined | React.ChangeEvent<HTMLInputElement>, monthIndex: number, availableDateIndex: number, field: "date" | "quota" | "minimum" | "price") => {
    const updated = availableDates.map((availableDate, mIdx) => {
      if (mIdx === monthIndex) {
        const updatedAvailableDates = availableDate.dates.map((date, aIdx) => {
          if (aIdx === availableDateIndex) {
            let value;
            if (field === "date") {
              // Handle Date object from DayPicker
              if (e instanceof Date) {
                // Format as local date string (YYYY-MM-DD) to avoid timezone conversion
                const year = e.getFullYear();
                const month = String(e.getMonth() + 1).padStart(2, "0");
                const day = String(e.getDate()).padStart(2, "0");
                value = `${year}-${month}-${day}`;
              } else {
                // value = e;
                if (!e) return date;
              }
            } else if (field === "price") {
              if (field === "price") {
                const priceValue = (e as React.ChangeEvent<HTMLInputElement>).target.value;
                const rawValue = priceValue;
                const onlyNumbers = rawValue.replace(/\D/g, "");
                const numericValue = Number(onlyNumbers) || null;
                value = numericValue;
              }
            } else {
              // Handle input field changes
              value = (e as React.ChangeEvent<HTMLInputElement>).target.value;
            }

            return {
              ...date,
              [field]: value,
            };
          }
          return date;
        });
        return { ...availableDate, dates: updatedAvailableDates };
      }
      return availableDate;
    });

    setAvailableDates(updated);
  };

  const onSaveIncludes = () => {
    setSavedIncludes(includes);
    setIsShowFacilityModal(false);
  };

  const onSaveExcludes = () => {
    setSavedExcludes(excludes);
    setIsShowExcludeModal(false);
  };

  const onSaveItineraries = () => {
    setSavedItineraries(itineraries);
    setIsShowItineraryModal(false);
  };

  const onSaveAvailableDates = () => {
    setSavedAvailableDates(availableDates);
    setIsShowAvailableDatesModal(false);
  };

  const month = (index: number) => {
    switch (index) {
      case 0:
        return "Januari";
      case 1:
        return "Februari";
      case 2:
        return "Maret";
      case 3:
        return "April";
      case 4:
        return "Mei";
      case 5:
        return "Juni";
      case 6:
        return "Juli";
      case 7:
        return "Agustus";
      case 8:
        return "September";
      case 9:
        return "Oktober";
      case 10:
        return "November";
      case 11:
        return "Desember";

      default:
        break;
    }
  };

  const handleChangeDestination = (e: React.ChangeEvent<HTMLInputElement>) => {
    const value = e.target.value;
    setDestinationInputTerm(value);

    if (value === "") {
      setSelectedDestination({});
      setLastValidSelectedDestination({});
      setValue("location", "");
      setValue("description", "");
    }
  };

  const handleSelectDestination = async (destination: any) => {
    setDestinationInputTerm(destination.title);
    await fetch(`${API_URL}/destinations/${destination.id}`)
      .then((res) => res.json())
      .then((data) => {
        setSelectedDestination(data);
        setLastValidSelectedDestination(data);
        setValue("location", data?.location);
        setValue("description", data?.description);
        unregister("destination");
      })
      .catch((err) => console.error(err));
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      if (destinationInputTerm.trim() && destinationInputTerm !== selectedDestination.title) {
        fetch(`${API_URL}/destinations?q=${destinationInputTerm}`)
          .then((res) => res.json())
          .then((data) => {
            setDestinationInputFinal(destinationInputTerm);
            setResults(data.items);
          })
          .catch((err) => console.error(err));
      }
    }, 1000); // 1000ms debounce

    return () => clearTimeout(delayDebounce);
  }, [destinationInputTerm, selectedDestination]);

  const handleBlur = () => {
    setTimeout(() => {
      if (isSelectedDestination) {
        setIsSelectedDestination(false);
        return;
      }

      if (destinationInputTerm.trim() === "") {
        setDestinationInputTerm("");
        setSelectedDestination({});
        setLastValidSelectedDestination({});
        setValue("location", "");
        setValue("description", "");
        setIsFocus(false);
        return;
      }

      const isMatchingSelected = destinationInputTerm === selectedDestination.title;

      if (isMatchingSelected) {
        setIsFocus(false);
        return;
      }

      const isInputValid = results.some((destination) => destination.title === destinationInputTerm);

      if (!isInputValid && lastValidSelectedDestination.title) {
        setDestinationInputTerm(lastValidSelectedDestination.title);
        setSelectedDestination(lastValidSelectedDestination);
      } else if (!isInputValid) {
        setDestinationInputTerm("");
        setSelectedDestination({});
        setLastValidSelectedDestination({});
        setValue("location", "");
        setValue("description", "");
      }

      setIsFocus(false);
    }, 0);
  };

  const handleSave = (status: string) => {
    setIsDraft(status === "draft");
    Promise.resolve().then(() => {
      handleSubmit((values) => onSubmit(status, values))();
    });
  };

  // Handle price change reason modal
  const handlePriceReasonSubmit = (reason: string) => {
    setPriceChangeReason(reason);
    setShowPriceReasonModal(false);
    // Re-trigger form submission with the reason passed directly
    Promise.resolve().then(() => {
      console.log("logged ", reason);
      handleSubmit((values) => onSubmit(isDraft ? "draft" : "published", values, reason))();
    });
  };

  const handlePriceReasonClose = () => {
    setShowPriceReasonModal(false);
    setPendingPriceChanges([]);
    setPriceChangeReason("");
    setIsSubmitting(false);
  };

  const seeOnly = !permissions?.includes("trip.create");

  const handleToggleAdditional = (additionalId: number) => {
    setTripAdditionals((prev) => {
      const exists = prev.find((a) => a.additionalId === additionalId);

      if (exists) {
        // uncheck → remove
        return prev.filter((a) => a.additionalId !== additionalId);
      }

      // check → add (default optional)
      return [...prev, { additionalId, isRequired: false }];
    });
  };

  const handleToggleRequired = (additionalId: number) => {
    setTripAdditionals((prev) => prev.map((a) => (a.additionalId === additionalId ? { ...a, isRequired: !a.isRequired } : a)));
  };

  const getAdditionalPrice = (additionalId: number) => {
    const priceData = selectedDestination?.additional_prices?.find((p) => p.additionalId === additionalId);

    if (!priceData) return null;

    return priceData.promoPrice ?? priceData.price;
  };

  // Date Range Price Functions
  const addDateRangePrice = () => {
    setDateRangePrices((prev) => [
      ...prev,
      {
        id: Date.now().toString(),
        range: undefined,
        price: "",
      },
    ]);
  };

  const removeDateRangePrice = (id: string) => {
    setDateRangePrices((prev) => prev.filter((item) => item.id !== id));
  };

  const updateDateRangePrice = (id: string, field: "range" | "price", value: any) => {
    setDateRangePrices((prev) =>
      prev.map((item) => {
        if (item.id === id) {
          return { ...item, [field]: value };
        }
        return item;
      }),
    );
  };

  const applyDateRangePrices = () => {
    const updatedAvailableDates = availableDates.map((monthData) => {
      const updatedDates = monthData.dates.map((dateEntry) => {
        if (!dateEntry.date) return dateEntry;

        const entryDate = new Date(dateEntry.date);

        // Check if this date falls within any of the date ranges
        for (const rangePrice of dateRangePrices) {
          if (rangePrice.range?.from && rangePrice.range?.to && rangePrice.price) {
            const fromDate = new Date(rangePrice.range.from);
            const toDate = new Date(rangePrice.range.to);

            // Set time to midnight for accurate comparison
            fromDate.setHours(0, 0, 0, 0);
            toDate.setHours(23, 59, 59, 999);
            entryDate.setHours(12, 0, 0, 0);

            if (entryDate >= fromDate && entryDate <= toDate) {
              // Convert price string to number
              const numericPrice = Number(rangePrice.price.replace(/\D/g, ""));
              return {
                ...dateEntry,
                price: numericPrice || null,
              };
            }
          }
        }

        return dateEntry;
      });

      return {
        ...monthData,
        dates: updatedDates,
      };
    });

    setAvailableDates(updatedAvailableDates);
    setSavedAvailableDates(updatedAvailableDates);
    toast.success("Harga periode berhasil diterapkan", { position: "top-center" });
  };

  const handleDateRangePriceChange = (id: string, value: string) => {
    const onlyNumbers = value.replace(/\D/g, "");
    const formatted = onlyNumbers === "" ? "" : Number(onlyNumbers).toLocaleString("id-ID");
    updateDateRangePrice(id, "price", formatted);
  };

  return (
    <>
      <PageBreadcrumb pageTitle={`${id ? "Ubah Trip" : "Tambah Trip"}`} showTitle={false} />

      {/* Main Container */}
      <div className="bg-white p-4 sm:p-4 rounded-lg mt-4">
        <PageTitle hasBack pageTitle={`${id ? "Ubah Trip" : "Tambah Trip"}`} />

        {/* Informasi Dasar Trip */}
        <div className="mt-4 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Informasi dasar trip</h2>
          </div>

          {/* Destination & Location - Stack on mobile */}
          <div className="flex flex-col sm:flex-row items-start sm:items-center gap-4 sm:gap-8 mt-4">
            {/* Nama Destinasi */}
            <div className="flex flex-col gap-2 w-full sm:w-1/2">
              <label className="text-[14px] font-medium" htmlFor="destination">
                Nama Destinasi <span className="text-red-500">*</span>
              </label>

              {/* Input hidden for validation Destionation required */}
              <input
                type="hidden"
                value={selected || null}
                {...register("destination", {
                  // required: !isDraft && "Nama destinatiasi harus diisi",
                })}
              />

              <Combobox disabled={seeOnly} value={selected} onChange={setSelected}>
                <div className="relative">
                  {/* Input */}
                  <div className={`relative w-full cursor-default rounded-lg border bg-gray-50 text-left focus:outline-none ${errors.destination ? "border-red-500" : "border-gray-200"}`}>
                    <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                    <Combobox.Input id="destination" className="w-full border-none bg-transparent p-2.5 sm:p-[10px] ml-7 pr-3 leading-5 text-gray-900 focus:ring-0 focus:outline-none text-sm" displayValue={(item: any) => item?.title ?? ""} onChange={handleChangeDestination} placeholder="Pilih Destinasi" autoComplete="off" value={destinationInputTerm} onFocus={() => setIsFocus(true)} onBlur={handleBlur} />

                    {/* IF destination not found */}
                    {destinationInputFinal?.length > 0 && results.length === 0 && isFocus && destinationInputTerm !== selectedDestination.title && (
                      <div className="absolute w-full z-50 top-12 sm:top-14 left-0 bg-white rounded-lg px-3 py-3 ring-1 ring-slate-300">
                        <h1 className="italic text-slate-500 text-sm">Hasil tidak ditemukan</h1>
                        <hr className="my-2 border-t border-slate-300" />
                        <button className="w-full text-sm flex-none flex justify-center items-center gap-2 py-2.5 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg hover:bg-blue-50 transition-colors" onClick={() => navigate("/destination/new")}>
                          <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                          Buat daftar destinasi baru
                        </button>
                      </div>
                    )}
                  </div>

                  {/* validation input required */}
                  {errors.destination && <span className="absolute -bottom-5 text-xs sm:text-sm text-red-500">{errors.destination.message as string}</span>}

                  {/* Options Dropdown */}
                  {results.length > 0 && (
                    <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                      {results.map((item, idx) => (
                        <Combobox.Option onClick={() => handleSelectDestination(item)} onPointerDown={() => setIsSelectedDestination(true)} key={idx} value={item} className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                          {({ selected, active }) => <span className={`block truncate ${selected ? "font-medium" : "font-normal"}`}>{item.title}</span>}
                        </Combobox.Option>
                      ))}
                    </Combobox.Options>
                  )}
                </div>
              </Combobox>
            </div>

            {/* Lokasi */}
            <div className="w-full sm:w-1/2">
              <TextInput name="location" control={control} label="Lokasi" placeholder="Pilih destinasi terlebih dahulu" value={watch("location")} readOnly />
            </div>
          </div>

          {/* Deskripsi */}
          <div className="flex flex-col mt-4 sm:mt-7">
            <TextInput name="description" type="textarea" control={control} label="Deskripsi" disabled={Object.keys(selectedDestination).length === 0 || seeOnly} placeholder="Masukkan deskripsi trip" value={watch("description")} />
          </div>

          {/* Nama Trip & Hari */}
          <div className="flex flex-col sm:flex-row items-start gap-4 sm:gap-8 mt-4">
            <div className="flex flex-col gap-2 w-full sm:w-1/2">
              <TextInput
                name="title"
                control={control}
                label="Nama Trip"
                placeholder="Masukkan nama trip"
                value={watch("title")}
                // required
                // rules={{
                //   validate: (values: any) => {
                //     if (!values) return "Nama harus diisi";
                //     return true;
                //   },
                // }}
                disabled={seeOnly}
              />
            </div>

            <div className="flex flex-col sm:flex-row items-start gap-4 w-full sm:w-1/2">
              <div className="flex flex-col gap-2 w-full sm:w-1/2">
                <Select
                  value={selectedDays}
                  name="selectedDay"
                  control={control}
                  label="Hari"
                  placeholder="Masukkan durasi"
                  options={Array.from({ length: 10 }, (_, i) => ({
                    id: (i + 1).toString(),
                    label: `${i + 1}`, // optional if your Select needs a label
                  }))}
                  onChangeExtra={(val) => {
                    const numDays = Number(val?.id);
                    setSelectedDays(val);
                    setValue("selectedDay", val);

                    setItineraries((prev) => {
                      // Clone previous itineraries
                      const updated = [...prev];

                      // If selectedDays > current length → add new empty itineraries
                      if (numDays > updated.length) {
                        const newItins = Array.from({ length: numDays - updated.length }, () => ({ activities: [] }));
                        return [...updated, ...newItins];
                      }

                      // If selectedDays < current length → slice down
                      if (numDays < updated.length) {
                        return updated.slice(0, numDays);
                      }

                      // If same length, do nothing
                      return updated;
                    });
                    setSavedItineraries((prev) => {
                      // Clone previous itineraries
                      const updated = [...prev];

                      // If selectedDays > current length → add new empty itineraries
                      if (numDays > updated.length) {
                        const newItins = Array.from({ length: numDays - updated.length }, () => ({ activities: [] }));
                        return [...updated, ...newItins];
                      }

                      // If selectedDays < current length → slice down
                      if (numDays < updated.length) {
                        return updated.slice(0, numDays);
                      }

                      // If same length, do nothing
                      return updated;
                    });
                  }}
                  // required
                  disabled={seeOnly}
                  // rules={{
                  //   validate: (values: any) => {
                  //     if (!values && !isDraft) return "Hari harus diisi";
                  //     return true;
                  //   },
                  // }}
                />
              </div>
            </div>
          </div>

          {/* Subtitle & Kategori */}
          <div className="flex flex-col sm:flex-row items-start gap-4 sm:gap-8 mt-4">
            <div className="w-full sm:w-1/2">
              <TextInput
                name="subtitle"
                control={control}
                label="Subtitle"
                placeholder="Masukkan subtitle"
                value={watch("subtitle")}
                // required
                // rules={{
                //   validate: (values: any) => {
                //     if (!values && !isDraft) return "Subtitle harus diisi";
                //     return true;
                //   },
                // }}
                disabled={seeOnly}
              />
            </div>

            <div className="w-full sm:w-1/2">
              <div className="flex flex-col gap-2">
                <label className="text-[14px] font-medium">Kategori</label>
                <div className="flex flex-wrap sm:flex-row items-start sm:items-center gap-3 sm:gap-8">
                  {categoryList?.items?.map((cat: any) => (
                    <div className="flex items-center gap-2" key={cat?.id}>
                      <input checked={categories?.includes(cat.id)} id={cat?.id} type="checkbox" className="w-5 h-5 sm:w-6 sm:h-6 cursor-pointer" onChange={() => handleChangeCategories(cat.id)} disabled={seeOnly} />
                      <label htmlFor={cat?.id} className="cursor-pointer text-sm sm:text-base">
                        {cat.name}
                      </label>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Gambar Trip */}
        <div className="mt-6 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Gambar Trip</h2>
          </div>

          <div className="space-y-6 sm:space-y-8 mt-4">
            <div className="w-full flex flex-col gap-4">
              {albums.map((album, albumIndex) => (
                <div key={albumIndex} className="flex flex-col gap-4 p-4 bg-gray-50 rounded-lg border border-gray-100">
                  <TextInput
                    name={`album_name_${albumIndex}`}
                    control={control} // if using react-hook-form
                    label="Nama Album"
                    placeholder="Masukkan nama album"
                    value={album.name}
                    onChangeExtra={(val) => updateAlbumName(albumIndex, val)}
                    disabled={seeOnly}
                  />

                  <div className="grid grid-cols-3 sm:grid-cols-4 lg:flex items-center gap-3 sm:gap-4">
                    {album.images.map((image, imageIndex) => (
                      <div className="flex flex-col items-center" key={imageIndex}>
                        <div className="cursor-pointer bg-[#F4FCFF] rounded-lg border border-[#0097D8] flex justify-center items-center relative w-full aspect-square max-w-[80px] sm:w-20 sm:h-20" onClick={() => handleImageUpload(albumIndex, imageIndex)}>
                          {image ? (
                            <>
                              <img src={typeof image === "string" ? image : URL.createObjectURL(image)} className="w-full h-full object-cover rounded-lg" alt={`Uploaded ${imageIndex + 1}`} />
                              {!seeOnly && (
                                <button
                                  type="button"
                                  className="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-5 h-5 sm:w-6 sm:h-6 flex items-center justify-center text-xs hover:bg-red-600 transition-colors"
                                  onClick={(e) => {
                                    e.stopPropagation();
                                    handleRemoveImage(albumIndex, imageIndex);
                                  }}
                                >
                                  ×
                                </button>
                              )}
                            </>
                          ) : (
                            <img src="/images/icons/plus.svg" className="w-5 h-5 sm:w-[30px] sm:h-[30px]" alt="plus" />
                          )}
                        </div>
                        <div className="mt-2 text-xs sm:text-sm text-center">Gambar {imageIndex + 1}</div>
                      </div>
                    ))}
                  </div>
                </div>
              ))}
            </div>

            {!seeOnly && (
              <div className="flex justify-center sm:justify-end mt-4">
                <button onClick={addAlbum} className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-4 sm:px-4 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors">
                  <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                  Tambah Album
                </button>
              </div>
            )}
          </div>
        </div>

        {/* Daftar item include trip */}
        <div className="mt-6 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">
              Daftar item include trip <span className="text-red-500">*</span>
            </h2>
          </div>

          <div className="mt-4">
            {savedIncludes?.length === 0 ? (
              <div className="relative flex flex-col sm:flex-row items-start">
                <div className={`w-full sm:w-1/2 bg-gray-50 border rounded-[8px] p-3 sm:p-[10px] text-[14px] text-[#9A9A9A] ${isSubmitted && savedIncludes.length === 0 && !isDraft ? "border-red-500" : ""}`}>Masukkan daftar yang didapatkan selama trip</div>
                <div className="hidden sm:block sm:w-1/2"></div>
                {isSubmitted && savedIncludes.length === 0 && !isDraft && <span className="mt-2 sm:absolute sm:-bottom-8 sm:left-2 text-xs sm:text-sm text-red-500">Daftar include item trip harus diisi</span>}
              </div>
            ) : (
              <div className="flex flex-col sm:flex-row items-start">
                <div className="w-full sm:w-[80%] bg-gray-50 border rounded-[8px] p-3 sm:p-[10px] text-[14px]">
                  <ul className="list-disc list-inside space-y-1">
                    {savedIncludes?.map((f, idx) => (
                      <li key={idx} className="pl-2 sm:pl-4 text-sm break-words">
                        {f}
                      </li>
                    ))}
                  </ul>
                </div>
                <div className="hidden sm:block sm:w-[20%]"></div>
              </div>
            )}
          </div>

          {!seeOnly && (
            <div className="flex justify-center sm:justify-end mt-4">
              <button onClick={() => setIsShowFacilityModal(true)} className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-4 sm:px-4 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors">
                <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                Tambah daftar
              </button>
            </div>
          )}
        </div>

        {/* Daftar item exclude trip */}
        <div className="mt-6 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">
              Daftar item exclude trip <span className="text-red-500">*</span>
            </h2>
          </div>

          <div className="mt-4">
            {savedExcludes?.length === 0 ? (
              <div className="relative flex flex-col sm:flex-row items-start">
                <div className={`w-full sm:w-1/2 bg-gray-50 border rounded-[8px] p-3 sm:p-[10px] text-[14px] text-[#9A9A9A] ${isSubmitted && savedIncludes.length === 0 && !isDraft ? "border-red-500" : ""}`}>Masukkan daftar yang tidak didapatkan selama trip</div>
                <div className="hidden sm:block sm:w-1/2"></div>
                {isSubmitted && savedIncludes.length === 0 && !isDraft && <span className="mt-2 sm:absolute sm:-bottom-8 sm:left-2 text-xs sm:text-sm text-red-500">Daftar exclude item trip harus diisi</span>}
              </div>
            ) : (
              <div className="flex flex-col sm:flex-row items-start">
                <div className="w-full sm:w-[80%] bg-gray-50 border rounded-[8px] p-3 sm:p-[10px] text-[14px]">
                  <ul className="list-disc list-inside space-y-1">
                    {savedExcludes?.map((f, idx) => (
                      <li key={idx} className="pl-2 sm:pl-4 text-sm break-words">
                        {f}
                      </li>
                    ))}
                  </ul>
                </div>
                <div className="hidden sm:block sm:w-[20%]"></div>
              </div>
            )}
          </div>

          {!seeOnly && (
            <div className="flex justify-center sm:justify-end mt-4">
              <button onClick={() => setIsShowExcludeModal(true)} className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-4 sm:px-4 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors">
                <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                Tambah daftar
              </button>
            </div>
          )}
        </div>

        {/* Itinerary */}
        <div className="mt-6 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">
              Itinerary <span className="text-red-500">*</span>
            </h2>
          </div>

          <div className="mt-4">
            {savedItineraries[0]?.activities?.length === 0 ? (
              <div className="relative flex flex-col sm:flex-row items-start">
                <div className={`w-full sm:w-1/2 bg-gray-50 border rounded-[8px] p-3 sm:p-[10px] text-[14px] text-[#9A9A9A] ${isSubmitted && savedItineraries[0]?.activities?.length === 0 && !isDraft ? "border-red-500" : ""}`}>Daftar itinerary masih kosong</div>
                <div className="hidden sm:block sm:w-1/2"></div>
                {isSubmitted && savedItineraries[0]?.activities?.length === 0 && !isDraft && <span className="mt-2 sm:absolute sm:-bottom-8 sm:left-2 text-xs sm:text-sm text-red-500">Daftar itinerary harus diisi</span>}
              </div>
            ) : (
              <div className="flex flex-col sm:flex-row items-start">
                <Tab.Group>
                  <div className="flex flex-col gap-2 w-full sm:w-[80%]">
                    {/* Tab Header (Hari 1, Hari 2, ...) - Horizontal scroll on mobile */}
                    <Tab.List className="flex overflow-x-auto pb-2 space-x-1 scrollbar-hide">
                      {savedItineraries.map((_, index) => (
                        <Tab key={index} className={({ selected }) => classNames("whitespace-nowrap px-4 sm:px-8 py-2 sm:py-2.5 text-xs sm:text-sm font-medium leading-5", "focus:outline-none flex-shrink-0 rounded-t-lg", selected ? "bg-white text-blue-700 border-b-2 border-blue-700" : "text-black hover:text-blue-600")}>
                          Hari - {index + 1}
                        </Tab>
                      ))}
                    </Tab.List>

                    {/* Tab Panels */}
                    <Tab.Panels>
                      {savedItineraries.map((day, idx) => (
                        <Tab.Panel key={idx} className={classNames("ring-white/60 ring-offset-2 ring-offset-blue-400 focus:outline-none focus:ring-2")}>
                          <div className="bg-gray-50 border rounded-[8px] p-3 sm:p-[10px] text-[14px]">
                            <ul className="list-disc list-inside space-y-2">
                              {day?.activities
                                ?.slice() // buat salinan agar data asli tidak berubah
                                .sort((a, b) => {
                                  // ubah format "HH.MM" jadi angka untuk perbandingan
                                  const timeA = parseInt(a.time.replace(".", ""), 10);
                                  const timeB = parseInt(b.time.replace(".", ""), 10);
                                  return timeA - timeB; // ascending
                                })
                                .map((it: { time: string; activity: string }, actIdx) => (
                                  <li key={actIdx} className="text-sm break-words">
                                    <span className="font-bold">{it.time}</span>
                                    <br className="sm:hidden" />
                                    <span className="sm:pl-4 block sm:inline mt-1 sm:mt-0">{it.activity}</span>
                                  </li>
                                ))}
                            </ul>
                          </div>
                        </Tab.Panel>
                      ))}
                    </Tab.Panels>
                  </div>
                </Tab.Group>
                <div className="hidden sm:block sm:w-[20%]"></div>
              </div>
            )}
          </div>

          {!seeOnly && (
            <div className="flex justify-center sm:justify-end mt-4">
              <button onClick={() => setIsShowItineraryModal(true)} className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-4 sm:px-4 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors">
                <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                Tambah Itinerary
              </button>
            </div>
          )}
        </div>

        {/* Ketersediaan Jadwal */}
        <div className="relative mt-6 sm:mt-6 mb-20 sm:mb-36">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">
              Ketersediaan Jadwal <span className="text-red-500">*</span>
            </h2>
          </div>

          <div className="mt-4">
            <div className="w-full sm:w-64">
              <Select
                value={selectedYear}
                // value={selectedYear?.toString()}
                name="selectedYear"
                control={control}
                label="Pilih Tahun"
                options={[
                  {
                    id: (2025).toString(),
                    label: `${2025}`,
                  },
                  {
                    id: (2026).toString(),
                    label: `${2026}`,
                  },
                ]}
                onChangeExtra={(val) => {
                  setSelectedYear(val);
                  if (val?.id === "2026") {
                    setSelectedMonth(0);
                  } else {
                    setSelectedMonth(11);
                  }
                }}
                // onChangeExtra={(val) => {
                //   setSelectedYear(Number(val?.id));
                // }}
                disabled={seeOnly}
              />
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mt-4">
              {savedAvailableDates?.map((availableDate, index) => {
                return (
                  <div key={index} className="flex flex-col gap-2 p-3 bg-gray-50 rounded-lg border border-gray-100">
                    <span className="font-bold text-sm sm:text-base">{month(index)}</span>
                    {availableDate?.dates?.map((d, idx) => {
                      const isSameYear = !d?.date || !selectedYear?.id || dayjs(d.date).format("YYYY") === selectedYear.id;
                      const start = d?.date ? dayjs(d.date) : null;
                      const end = start ? start.add(parseInt(selectedDays?.id ?? "0") - 1, "day") : null;

                      if (!isSameYear) return null;

                      return (
                        <div key={idx} className="flex flex-col sm:flex-row items-start sm:items-center gap-2">
                          <div className="w-full bg-[#F7F7F7] p-2 flex items-center gap-1 text-sm rounded">
                            <Calendar className="w-4 h-4 flex-shrink-0" />
                            {!d?.date ? (
                              <span>-</span>
                            ) : (
                              <span className="truncate">
                                {start ? start.format("DD") : "-"} - {end ? end.format("DD") : "-"}
                              </span>
                            )}
                          </div>

                          <span className="hidden sm:block">-</span>

                          <div className="w-full bg-[#F7F7F7] p-2 flex items-center gap-1 text-sm rounded">
                            <Users className="w-4 h-4 flex-shrink-0" />
                            {!d?.quota ? <span>-</span> : <span>{d?.quota}</span>}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                );
              })}
            </div>

            {!seeOnly && (
              <div className="flex justify-center sm:justify-end mt-6 sm:mt-8">
                <button
                  onClick={() => {
                    if (Number(selectedDays?.id)) {
                      setIsShowAvailableDatesModal(true);
                    }
                  }}
                  className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-8 sm:px-12 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors"
                >
                  <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                  Atur Jadwal
                </button>
              </div>
            )}
          </div>

          {isSubmitted && isAllAvailableDateEmpty && !isDraft && <span className="absolute -bottom-10 left-0 sm:bottom-10 text-sm sm:text-lg text-red-500">Ketersediaan jadwal harus diisi</span>}
        </div>

        {/* Harga Travel Buddies */}
        <div className="mt-6 sm:mt-6">
          <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Harga Travel Buddies</h2>

          <div className="mt-2 space-y-6 sm:space-y-8">
            {/* Harga Dasar / Base Price */}
            <div className="flex flex-col gap-4">
              <div className="flex-1 w-full flex flex-col gap-2">
                <label className="text-sm font-medium">
                  Harga Dasar <span className="text-red-500">*</span>
                </label>
                <div className="relative flex flex-col sm:flex-row gap-4 sm:gap-6">
                  <div className="flex items-center w-full sm:w-1/2">
                    <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                    <input
                      // key={isDraft ? "draft" : "published"}
                      type="text"
                      value={watch("basePrice")?.toLocaleString("de-DE") || ""}
                      className={`focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border text-sm ${errors.basePrice ? "border-red-500" : "border-gray-200"}`}
                      // value={displayPrices.basePrice}
                      {...register("basePrice", {
                        // required: !isDraft && "Harga dasar harus diisi",
                      })}
                      onChange={(e) => handlePriceChange(e, "basePrice")}
                      disabled={seeOnly}
                    />
                  </div>
                  <div className="w-full sm:w-1/2 bg-[#FFF8DD] border border-[#FF3D00] px-3 sm:px-2 py-2 rounded-lg text-[#FF3D00] text-xs sm:text-sm">Harga dasar adalah harga awal yang ditetapkan untuk satu peserta dalam sebuah perjalanan sebelum adanya tambahan biaya lain.</div>
                  {/* Validation input error */}
                  {errors.basePrice && <span className="absolute -bottom-5 text-xs sm:text-sm text-red-500">{errors.basePrice.message as string}</span>}
                </div>
              </div>
            </div>

            {/* Harga Publish / Price */}
            <div className="flex flex-col gap-4">
              <div className="flex-1 w-full flex flex-col gap-2">
                <label className="text-sm font-medium">
                  Harga Publish <span className="text-red-500">*</span>
                </label>
                <div className="relative flex flex-col sm:flex-row gap-4 sm:gap-6">
                  <div className="flex items-center w-full sm:w-1/2">
                    <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                    <input
                      type="text"
                      value={watch("price")?.toLocaleString("de-DE") || ""}
                      // value={displayPrices.price}
                      className={`focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border text-sm ${errors.price ? "border-red-500" : "border-gray-200"}`}
                      {...register("price", {
                        // required: !isDraft && "Harga publish harus diisi",
                      })}
                      onChange={(e) => handlePriceChange(e, "price")}
                      disabled={seeOnly}
                    />
                  </div>
                  <div className="w-full sm:w-1/2 bg-[#FFF8DD] border border-[#FF3D00] px-3 sm:px-2 py-2 rounded-lg text-[#FF3D00] text-xs sm:text-sm">Harga publish adalah harga resmi yang ditetapkan dan ditampilkan kepada publik sebagai acuan utama biaya perjalanan per peserta.</div>
                  {/* Validation input error */}
                  {errors.price && <span className="absolute -bottom-5 text-xs sm:text-sm text-red-500">{errors.price.message as string}</span>}
                </div>
              </div>
            </div>

            {/* Price Change Reason Modal */}
            <PriceChangeReasonModal isOpen={showPriceReasonModal} onClose={handlePriceReasonClose} onSubmit={handlePriceReasonSubmit} priceChanges={pendingPriceChanges} />

            {/* Harga Promo */}
            <div className="flex flex-col gap-4">
              <div className="flex-1 w-full flex flex-col gap-2">
                <label className="text-sm font-medium">Harga Promo</label>
                <div className="flex flex-col sm:flex-row gap-4 sm:gap-6">
                  <div className="flex items-center w-full sm:w-1/2">
                    <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                    <input type="text" value={watch("promoPrice")?.toLocaleString("de-DE") || ""} className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border border-gray-200 text-sm" onChange={(e) => handlePriceChange(e, "promoPrice")} disabled={seeOnly} />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Harga Mitra */}
        <div className="mt-6 sm:mt-6">
          <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Harga Mitra</h2>

          <div className="mt-4 flex flex-col lg:flex-row items-start gap-4 sm:gap-8">
            {/* Harga OTA */}
            <div className="flex-1 w-full flex flex-col gap-2">
              <label className="text-sm font-medium">
                Harga OTA <span className="text-red-500">*</span>
              </label>
              <div className="relative flex flex-col sm:flex-row gap-4">
                <div className="flex items-center w-full">
                  <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                  <input
                    type="text"
                    value={watch("otaPrice")?.toLocaleString("de-DE") || ""}
                    // value={displayPrices.otaPrice}
                    className={`focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border text-sm ${errors.otaPrice ? "border-red-500" : "border-gray-200"}`}
                    {...register("otaPrice", {
                      // required: !isDraft && "Harga OTA harus diisi",
                    })}
                    onChange={(e) => handlePriceChange(e, "otaPrice")}
                    disabled={seeOnly}
                  />
                </div>
                {/* Validation input error */}
                {errors.otaPrice && <span className="absolute -bottom-5 text-xs sm:text-sm text-red-500">{errors.otaPrice.message as string}</span>}
              </div>
            </div>

            {/* Harga Offline Agent */}
            <div className="flex-1 w-full flex flex-col gap-2">
              <label className="text-sm font-medium">Harga Offline Agent</label>
              <div className="flex flex-col sm:flex-row gap-4">
                <div className="flex items-center w-full">
                  <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                  <input type="text" value={watch("agentPrice")?.toLocaleString("de-DE") || ""} className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border border-gray-200 text-sm" onChange={(e) => handlePriceChange(e, "agentPrice")} disabled={seeOnly} />
                </div>
              </div>
            </div>

            {/* Harga Marketplace */}
            <div className="flex-1 w-full flex flex-col gap-2">
              <label className="text-sm font-medium">Harga Marketplace</label>
              <div className="flex flex-col sm:flex-row gap-4">
                <div className="flex items-center w-full">
                  <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                  <input type="text" value={watch("marketplacePrice")?.toLocaleString("de-DE") || ""} className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border border-gray-200 text-sm" onChange={(e) => handlePriceChange(e, "marketplacePrice")} disabled={seeOnly} />
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Date Range Prices */}
        {/* TODO: Implement it */}
        {/* <div className="mt-6">
      <h2 className="text-xl font-semibold text-gray-800 dark:text-white/90">Harga Berdasarkan Periode</h2>
      <p className="text-sm text-gray-600 mt-1">Atur harga khusus untuk periode tanggal tertentu</p>
      
      <div className="mt-4 space-y-4">
        {dateRangePrices.map((rangePrice) => (
          <div key={rangePrice.id} className="flex items-start gap-4 p-4 border border-gray-200 rounded-lg">
            <div className="flex-1 flex flex-col gap-2">
              <label className="text-sm font-medium">Pilih Periode Tanggal</label>
              <div className="border border-gray-200 rounded-lg p-3 bg-gray-50">
                <DayPicker
                  mode="range"
                  selected={rangePrice.range}
                  onSelect={(range) => updateDateRangePrice(rangePrice.id, "range", range)}
                  numberOfMonths={2}
                  disabled={seeOnly}
                />
              </div>
              {rangePrice.range?.from && rangePrice.range?.to && (
                <div className="text-sm text-gray-600 mt-2">
                  Periode: {dayjs(rangePrice.range.from).format("DD MMM YYYY")} - {dayjs(rangePrice.range.to).format("DD MMM YYYY")}
                </div>
              )}
            </div>

            <div className="flex-1 flex flex-col gap-2">
              <label className="text-sm font-medium">Harga untuk Periode Ini</label>
              <div className="flex items-center">
                <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-4 py-2">Rp</div>
                <input
                  type="text"
                  value={rangePrice.price}
                  className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-4 py-2 bg-gray-50 border border-gray-200"
                  onChange={(e) => handleDateRangePriceChange(rangePrice.id, e.target.value)}
                  placeholder="Masukkan harga"
                  disabled={seeOnly}
                />
              </div>
              
              {!seeOnly && (
                <button
                  onClick={() => removeDateRangePrice(rangePrice.id)}
                  className="mt-4 flex items-center gap-2 text-red-500 hover:text-red-700"
                >
                  <Trash2 size={18} />
                  Hapus Periode
                </button>
              )}
            </div>
          </div>
        ))}

        {dateRangePrices.length === 0 && (
          <div className="text-center py-8 text-gray-500">
            Belum ada periode harga yang diatur
          </div>
        )}
      </div>

      {!seeOnly && (
        <div className="flex justify-between mt-4">
          <button
            onClick={addDateRangePrice}
            className="flex items-center gap-2 py-3 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg"
          >
            <img src="/images/icons/plus.svg" alt="plus" />
            Tambah Periode Harga
          </button>

          {dateRangePrices.length > 0 && (
            <button
              onClick={applyDateRangePrices}
              className="flex items-center gap-2 py-3 px-6 bg-[#F98500] text-white rounded-lg hover:bg-[#E07700]"
            >
              Terapkan Harga ke Jadwal
            </button>
          )}
        </div>
      )}
    </div> */}

        {/* Additional */}
        {Object.keys(selectedDestination).length > 0 && (
          <div className="mt-8 sm:mt-12">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Additional</h2>

            {selectedDestination.additionals?.length !== 0 ? (
              <div className="mt-4 space-y-3">
                {(selectedDestination?.additionals ?? [])?.map((additional) => {
                  const selected = tripAdditionals.find((a) => a.additionalId === additional.id);
                  const pricing = getAdditionalPrice(additional.id);

                  return (
                    <div key={additional.id} className="mt-2">
                      <div className={`flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 w-full sm:w-2/3 lg:w-1/3 ring-2 p-3 sm:p-3 rounded-lg ${selected ? "ring-blue-500" : "ring-slate-300"}`}>
                        <div className="flex items-center gap-2 w-full sm:w-auto">
                          <input type="checkbox" checked={!!selected} onChange={() => handleToggleAdditional(additional.id)} className="size-5 cursor-pointer flex-shrink-0" />
                          {/* Price disini */}
                          <label className="font-medium text-base sm:text-lg">{additional.name}</label>
                        </div>

                        <div className="flex items-center justify-between sm:justify-end gap-2 w-full sm:w-auto">
                          <p className="font-medium text-sm sm:text-base">{formatRupiah(pricing || 0)}</p>
                          <button
                            disabled={!selected}
                            onClick={() => handleToggleRequired(additional.id)}
                            className={`px-2 sm:px-3 py-1 font-medium rounded-lg text-xs sm:text-sm transition-colors duration-300
                          ${selected?.isRequired ? "bg-red-500 text-white hover:bg-red-600" : "bg-slate-300 hover:bg-slate-400"}
                          ${!selected && "opacity-50 cursor-not-allowed"}
                        `}
                          >
                            {selected?.isRequired ? "Required" : "Optional"}
                          </button>
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            ) : (
              <h3 className="text-sm sm:text-base mt-2">Destinasi tidak memiliki additionals</h3>
            )}
          </div>
        )}

        {/* Set Kategori Section (Mobile Apps) */}
        <div className="mt-8 sm:mt-12">
          <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Set Kategori Section (Mobile Apps)</h2>
          <div className="mt-4 flex flex-col gap-2">
            <label className="text-sm sm:text-base">Pilih untuk masuk ke kategori</label>
            <div className="flex flex-col sm:flex-row items-start sm:items-center gap-4 sm:gap-8">
              <div className="flex items-center gap-2">
                <input checked={sections?.includes("popular")} id="trip_popular" type="checkbox" className="w-5 h-5 sm:w-6 sm:h-6 cursor-pointer" onChange={() => handleChangeSection("popular")} disabled={seeOnly} />
                <label htmlFor="trip_popular" className="cursor-pointer text-sm sm:text-base">
                  Perjalanan Terpopuler
                </label>
              </div>

              <div className="flex items-center gap-2">
                <input checked={sections?.includes("recommended")} id="trip_recommended" type="checkbox" className="w-5 h-5 sm:w-6 sm:h-6 cursor-pointer" onChange={() => handleChangeSection("recommended")} disabled={seeOnly} />
                <label htmlFor="trip_recommended" className="cursor-pointer text-sm sm:text-base">
                  Trip rekomendasi terbaru
                </label>
              </div>
            </div>
          </div>
        </div>

        {/* Save button */}
        {!seeOnly && (
          <div className="flex flex-col-reverse sm:flex-row mt-6 w-full justify-center sm:justify-end gap-3 sm:gap-4">
            <Button variant="outline" onClick={() => handleSave("draft")} loading={isSubmitting} loadingText="Menyimpan..." className="w-full sm:w-auto justify-center">
              Simpan Draft
            </Button>

            <Button variant="primary" onClick={() => handleSave("published")} loading={isSubmitting} loadingText="Mem-publish..." className="w-full sm:w-auto justify-center">
              Publish
            </Button>
          </div>
        )}
      </div>

      {/* Facility Modal */}
      <FacilityModal isShowFacilityModal={isShowFacilityModal} setIsShowFacilityModal={setIsShowFacilityModal} includes={includes} handleChangeFacility={handleChangeFacility} onDeleteFacility={onDeleteFacility} addFacility={addFacility} onSaveIncludes={onSaveIncludes} />

      {/* Exclude Modal */}
      <ExcludeModal isShowExcludeModal={isShowExcludeModal} setIsShowExcludeModal={setIsShowExcludeModal} excludes={excludes} handleChangeExclude={handleChangeExclude} onDeleteExclude={onDeleteExclude} addExclude={addExclude} onSaveExcludes={onSaveExcludes} />

      {/* Itinerary Modal */}
      <ItineraryModal isShowItineraryModal={isShowItineraryModal} setIsShowItineraryModal={setIsShowItineraryModal} control={control} selectedDay={selectedDay} setSelectedDay={setSelectedDay} itineraries={itineraries} addDay={addDay} handleChangeActivity={handleChangeActivity} addActivity={addActivity} onSaveItineraries={onSaveItineraries} onDeleteActivity={onDeleteActivity} days={Number(selectedDays?.id)} />

      {/* Available Dates Modal */}
      <AvailableDateModal isShowAvailableDatesModal={isShowAvailableDatesModal} setIsShowAvailableDatesModal={setIsShowAvailableDatesModal} control={control} selectedYear={selectedYear} selectedMonth={selectedMonth} month={month} setSelectedMonth={setSelectedMonth} availableDates={availableDates} handleChangeAvailableDate={handleChangeAvailableDate} onDeleteAvailableDate={onDeleteAvailableDate} addAvailableDate={addAvailableDate} onSaveAvailableDates={onSaveAvailableDates} parsedDayDuration={parseInt(selectedDays?.id ?? "0")} />
    </>
  );
}
