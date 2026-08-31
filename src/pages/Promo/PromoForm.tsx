import PageMeta from "../../components/common/PageMeta";
import PageTitle from "../../components/common/PageTitle";
import { TextInput } from "../../components/form-input/text-input";
import { API_URL } from "../../constants/constants";
import { useEffect, useMemo, useState } from "react";
import { getSession } from "../../utils/session";
import toast from "react-hot-toast";
import { useNavigate, useParams } from "react-router";
import { useForm } from "react-hook-form";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { CalendarIcon, MapPin, Users } from "lucide-react";
import { DayPicker, DateRange } from "react-day-picker";
import "react-day-picker/dist/style.css";
import dayjs from "dayjs";
import Button from "../../components/ui/button/Button";
import { Select } from "../../components/form-input/dropdown";
import { usePromoById } from "../../services/promos/use-promo-detail";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { FormPromo, Promo } from "./type";
import ReactQuill from "react-quill-new";
import "react-quill-new/dist/quill.snow.css";
import { useTripList, fetchTripList } from "../../services/trips/use-trip-list";
import { useQuery } from "@tanstack/react-query";
import { TripList } from "../Trip/type";
import utc from "dayjs/plugin/utc";
dayjs.extend(utc);

interface SelectProps {
  id: string;
  label: string;
}

export const tripTypeOptions = [
  {
    id: "open",
    label: "Open Trip",
  },
  {
    id: "private",
    label: "Private Trip",
  },
];

export const typeOptions = [
  {
    id: "new-client",
    label: "New Client",
  },
  {
    id: "partnership",
    label: "Partnership",
  },
  {
    id: "early-bird",
    label: "Early Bird",
  },
  {
    id: "seasonal-event",
    label: "Seasonal Event",
  },
  {
    id: "flash-sale",
    label: "Flash Sale",
  },
  {
    id: "student-discount",
    label: "Student Discount",
  },
  {
    id: "corporate-trip",
    label: "Corporate Trip",
  },
  {
    id: "anniversary-promo",
    label: "Anniversary Promo",
  },
  {
    id: "social-media-promo",
    label: "Social Media Promo",
  },
  {
    id: "social-media-challenge",
    label: "Social Media Challenge",
  },
  {
    id: "soft-launching-promo",
    label: "Soft Launching Promo",
  },
  {
    id: "festival-event-promo",
    label: "Festival Event Promo",
  },
  {
    id: "last-minute-deal",
    label: "Last Minute Deal",
  },
];

export default function PromoForm() {
  const { id } = useParams();
  const { data } = id ? usePromoById(Number(id)) : { data: undefined };
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();

  const { getValues, handleSubmit, control, watch, register, setValue, formState } = useForm<Promo>({
    mode: "onChange",
    defaultValues: {
      name: data?.name || "",
      description: data?.description || "",
      image: data?.image || "",
      code: data?.code || "",
      type: tripTypeOptions?.find((t) => t.id === String(data?.type)) ?? undefined,
      discount: data?.discount || null,
      quota: data?.quota || null,
      startDate: data?.startDate || "",
      expiry: data?.expiry || "",
      statusPublish: data?.statusPublish,
      tripType: (data?.tripType as "all" | "specific") || "",
    },
  });

  const [description, setDescription] = useState("");
  const [termsContent, setTermsContent] = useState("");
  const [step, setStep] = useState(1); // TODO: Change back to 1
  const [selectedTrips, setSelectedTrips] = useState<number[]>([]);

  const [searchQuery, setSearchQuery] = useState("");
  const [debouncedSearchQuery, setDebouncedSearchQuery] = useState("");
  const steps = [
    { number: 1, label: "Informasi Dasar" },
    { number: 2, label: "Pilih Paket Trip" },
    { number: 3, label: "Global Promo Rules" },
    { number: 4, label: "Konfigurasi per Destinasi" },
    { number: 5, label: "Review" },
  ];

  // Global States
  const [isGlobalPromo, setIsGlobalPromo] = useState<boolean>(false);
  const [globalDiscountMode, setGlobalDiscountMode] = useState<"percentage" | "fix-amount">("percentage");
  const [globalDiscountValue, setGlobalDiscountValue] = useState<number>(0);
  const [globalMaximumDiscount, setGlobalMaximumDiscount] = useState<number | null>(null);
  const [globalQuotaType, setGlobalQuotaType] = useState<"booking" | "participant">("booking");

  // Cashback States
  const [rewardType, setRewardType] = useState<"direct_discount" | "cashback_voucher">("direct_discount");
  const [cashbackPercentage, setCashbackPercentage] = useState<number | null>(null);
  const [cashbackExpiryDays, setCashbackExpiryDays] = useState<number | null>(null);
  const [quotaPerUser, setQuotaPerUser] = useState<number | null>(null);

  // Step 4: Per-trip configuration
  type DateRuleType = "apply-period" | "apply-with-exception"; // Simplified: removed deprecated types
  type DiscountMode = "percentage" | "fix-amount";

  interface TripConfig {
    tripId: number;
    // Date rules removed - now global
    discountMode: DiscountMode;
    discountValue?: number;
    price: number;
    maximumDiscount?: number;
    quotaMinimum?: number;
    quotaMaximum?: number;
    // Cashback config
    cashbackType?: "percentage" | "fixed";
    cashbackPercentage?: number;
    cashbackFixedAmount?: number;
    cashbackMaximumCap?: number;
    cashbackDistribution?: "single_voucher" | "splitted_voucher";
  }

  const [tripConfigs, setTripConfigs] = useState<Record<number, TripConfig>>({});
  const [activeTab, setActiveTab] = useState<number | null>(null);

  // Store trip data loaded from promo detail API (for edit mode)
  const [loadedTripsData, setLoadedTripsData] = useState<any[]>([]);

  const { data: allTripsData } = useQuery({
    queryKey: ["all-trips-for-promo"],
    queryFn: () => fetchTripList({ pageSize: 1000 }), // Fetch enough to cover all
    enabled: step === 4 && watch("tripType") === "all",
  });

  const allTrips = allTripsData?.items || [];

  console.log(selectedTrips, "selectedTrips");

  const modules = useMemo(
    () => ({
      toolbar: [[{ header: [1, 2, 3, 4, 5, 6, false] }], ["bold", "italic", "underline", "strike"], [{ list: "ordered" }, { list: "bullet" }], [{ indent: "-1" }, { indent: "+1" }], [{ align: [] }], ["link", "image"], ["clean"]],
    }),
    [],
  );

  const formats = ["header", "bold", "italic", "underline", "strike", "list", "bullet", "indent", "align", "link", "image"];

  useEffect(() => {
    // Periode (legacy)
    if (data?.startDate && data?.expiry) {
      setSelectedDate({
        from: new Date(data?.startDate),
        to: new Date(data?.expiry),
      });
    }

    // Image
    if (data?.image) {
      setImagePromo(data.image);
    }

    // Code
    if (data?.code && data?.code.includes("draft")) {
      setValue("code", "");
    } else {
      setValue("code", data?.code);
    }

    // Load global promo fields
    if (data?.isGlobalPromo) {
      setIsGlobalPromo(true);
      if (data?.globalDiscountMode) setGlobalDiscountMode(data?.globalDiscountMode);
      if (data?.globalDiscountValue) setGlobalDiscountValue(Number(data?.globalDiscountValue));
      if (data?.globalDiscountValue) setGlobalDiscountValue(Number(data?.globalDiscountValue));
      if (data?.globalMaximumDiscount) setGlobalMaximumDiscount(Number(data?.globalMaximumDiscount));
      if (data?.globalQuotaType) setGlobalQuotaType(data?.globalQuotaType);
    }

    // Load cashback fields
    if (data?.rewardType) {
      setRewardType(data.rewardType);
    }
    if (data?.cashbackPercentage !== null && data?.cashbackPercentage !== undefined) {
      setCashbackPercentage(Number(data.cashbackPercentage));
    }
    if (data?.cashbackExpiryDays !== null && data?.cashbackExpiryDays !== undefined) {
      setCashbackExpiryDays(data.cashbackExpiryDays);
    }

    // Load new fields for edit mode
    if (id && data) {
      // Description and Terms
      if (data.description) {
        setDescription(data.description);
      }
      if (data.terms) {
        setTermsContent(data.terms);
      }

      // Purchase Period
      if (data.purchasePeriodFrom && data.purchasePeriodTo) {
        setPurchasePeriod({
          from: new Date(data.purchasePeriodFrom),
          to: new Date(data.purchasePeriodTo),
        });
      }

      // Usage Period
      if (data.usagePeriodFrom && data.usagePeriodTo) {
        setUsagePeriod({
          from: new Date(data.usagePeriodFrom),
          to: new Date(data.usagePeriodTo),
        });
      }

      // Quotas
      if (data.quotaMinimum !== null && data.quotaMinimum !== undefined) {
        setQuotaMinimum(data.quotaMinimum);
      }
      if (data.quotaMaximum !== null && data.quotaMaximum !== undefined) {
        setQuotaMaximum(data.quotaMaximum);
      }
      if (data.quotaPerUser !== null && data.quotaPerUser !== undefined) {
        setQuotaPerUser(data.quotaPerUser);
      }

      // Load trip configurations from PromoTrip array
      if (data.trips && Array.isArray(data.trips)) {
        // Extract trip IDs
        const tripIds = data.trips.map((pt: any) => pt.tripId);
        setSelectedTrips(tripIds);
        setValue("tripType", tripIds.length > 0 ? "specific" : "all");

        // Extract trip data for display (so we don't depend on useTripList)
        const tripsFromApi = data.trips.map((pt: any) => pt.trip).filter(Boolean);
        setLoadedTripsData(tripsFromApi);

        // Build tripConfigs object from API response (date rules removed)
        const configs: Record<number, TripConfig> = {};
        data.trips.forEach((pt: any) => {
          configs[pt.tripId] = {
            tripId: pt.tripId,
            // Date rules removed - now global
            discountMode: pt.discountMode,
            discountValue: parseFloat(pt.discountValue) || 0,
            price: pt.trip.promoPrice ?? pt.trip.price,
            maximumDiscount: pt.maximumDiscount,
            quotaMinimum: pt.quotaMinimum,
            quotaMaximum: pt.quotaMaximum,
            // Cashback config
            cashbackType: pt.cashbackType,
            cashbackPercentage: pt.cashbackPercentage ? Number(pt.cashbackPercentage) : undefined,
            cashbackFixedAmount: pt.cashbackFixedAmount ? Number(pt.cashbackFixedAmount) : undefined,
            cashbackMaximumCap: pt.cashbackMaximumCap ? Number(pt.cashbackMaximumCap) : undefined,
            cashbackDistribution: pt.cashbackDistribution,
          };
        });
        console.log(configs, "configs");
        setTripConfigs(configs);
        setActiveTab(tripIds[0]);
      }

      // Load global date rules from Promo (not PromoTrip)
      if (data.dateRuleType) {
        setDateRuleType(data.dateRuleType as DateRuleType);
      }
      // Load exception dates for apply-with-exception mode
      if (data.exceptionDates && Array.isArray(data.exceptionDates)) {
        setExceptionDates(data.exceptionDates.map((d: string) => new Date(d)));
      }
      // DEPRECATED: Legacy date rule fields
      if (data.specificDates && Array.isArray(data.specificDates)) {
        setSelectedSpecificDates(data.specificDates.map((d: string) => new Date(d)));
      }
      if (data.weeklyDays && Array.isArray(data.weeklyDays)) {
        setWeeklyDays(data.weeklyDays);
      }
      if (data.monthlyMonths && Array.isArray(data.monthlyMonths)) {
        setMonthlyMonths(data.monthlyMonths);
      }
    }
  }, [data, id, setValue]);

  // Debounce search query
  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedSearchQuery(searchQuery);
    }, 500);

    return () => clearTimeout(timer);
  }, [searchQuery]);

  // STATE type
  const [selectedType, setSelectedType] = useState<SelectProps | null>(null);

  // STATE isLoadingOnSubmit
  const [isLoadingOnSubmit, setIsLoadingOnSubmit] = useState<boolean>(false);

  // STATE Image Promo
  const [imagePromo, setImagePromo] = useState<string | File>("");

  // STATE startDate & Expiry
  const [selectedDate, setSelectedDate] = useState<DateRange | undefined>();
  const startDate = selectedDate?.from ? selectedDate?.from.toLocaleDateString("id-ID") : ""; // dd/mm/yyyy
  const expiry = selectedDate?.to ? selectedDate?.to.toLocaleDateString("id-ID") : "";

  // STATE Step 3: Periode Pembelian (Purchase Period)
  const [purchasePeriod, setPurchasePeriod] = useState<DateRange | undefined>();

  // STATE Step 3: Periode Penggunaan (Usage Period)
  const [usagePeriod, setUsagePeriod] = useState<DateRange | undefined>();

  // STATE Step 3: Quota
  const [quotaMinimum, setQuotaMinimum] = useState<number | null>(null);
  const [quotaMaximum, setQuotaMaximum] = useState<number | null>(null);

  // STATE Step 3: Global Date Rules (moved from per-trip config)
  const [dateRuleType, setDateRuleType] = useState<DateRuleType>("apply-period");
  const [exceptionDates, setExceptionDates] = useState<Date[]>([]); // NEW: For apply-with-exception mode
  const [selectedSpecificDates, setSelectedSpecificDates] = useState<Date[]>([]); // DEPRECATED
  const [weeklyDays, setWeeklyDays] = useState<number[]>([]); // DEPRECATED
  const [monthlyMonths, setMonthlyMonths] = useState<number[]>([]); // DEPRECATED
  const [calendarMonth, setCalendarMonth] = useState<Date>(new Date()); // DEPRECATED

  // STATE isDraft
  const [isDraft, setIsDraft] = useState<boolean>(false);

  const seeOnly = !permissions?.includes("promo.create");

  // Fetch trips for Step 2
  const { data: tripsData } = useTripList({
    q: debouncedSearchQuery,
    pageSize: 8,
  });

  const handleTripSelection = (tripId: number) => {
    setSelectedTrips((prev) => {
      const newSelectedTrips = prev.includes(tripId) ? prev.filter((id) => id !== tripId) : [...prev, tripId];

      // Initialize config for newly selected trip
      if (!prev.includes(tripId)) {
        setTripConfigs((prevConfigs) => ({
          ...prevConfigs,
          [tripId]: {
            tripId,
            discountMode: "percentage",
            discountValue: 0,
            price: 0,
            maximumDiscount: 0,
            quotaMinimum: 0,
            quotaMaximum: 0,
          },
        }));

        // Set active tab to first selected trip if none is active
        if (activeTab === null) {
          setActiveTab(tripId);
        }
      } else {
        // Remove config for deselected trip
        setTripConfigs((prevConfigs) => {
          const newConfigs = { ...prevConfigs };
          delete newConfigs[tripId];
          return newConfigs;
        });

        // If active tab was removed, switch to first remaining trip
        if (activeTab === tripId) {
          setActiveTab(newSelectedTrips[0] || null);
        }
      }

      return newSelectedTrips;
    });
  };

  const updateTripConfig = (tripId: number, updates: Partial<TripConfig>) => {
    setTripConfigs((prev) => {
      const currentConfig = prev[tripId];
      let finalUpdates = { ...updates };

      // If changing dateRuleType, clear the related fields for the old type
      if (updates.dateRuleType && currentConfig && updates.dateRuleType !== currentConfig.dateRuleType) {
        // Clear all date rule related fields when switching types
        finalUpdates = {
          ...updates,
          selectedSpecificDates: [],
          weeklyDays: [],
          monthlyMonths: [],
        };
      }

      return {
        ...prev,
        [tripId]: {
          ...currentConfig,
          ...finalUpdates,
        },
      };
    });
  };

  const toggleSpecificDate = (tripId: number, date: Date) => {
    const config = tripConfigs[tripId];
    if (!config) return;

    const dateStr = date.toISOString().split("T")[0];
    const isSelected = config.selectedSpecificDates.some((d) => d.toISOString().split("T")[0] === dateStr);

    updateTripConfig(tripId, {
      selectedSpecificDates: isSelected ? config.selectedSpecificDates.filter((d) => d.toISOString().split("T")[0] !== dateStr) : [...config.selectedSpecificDates, date],
    });
  };

  const toggleWeeklyDay = (tripId: number, day: number) => {
    const config = tripConfigs[tripId];
    if (!config) return;

    updateTripConfig(tripId, {
      weeklyDays: config.weeklyDays.includes(day) ? config.weeklyDays.filter((d) => d !== day) : [...config.weeklyDays, day],
    });
  };

  const toggleMonthlyMonth = (tripId: number, month: number) => {
    const config = tripConfigs[tripId];
    if (!config) return;

    updateTripConfig(tripId, {
      monthlyMonths: config.monthlyMonths.includes(month) ? config.monthlyMonths.filter((m) => m !== month) : [...config.monthlyMonths, month],
    });
  };

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setImagePromo(file);
    }
  };

  const uploadImage = async (img: string | File): Promise<string> => {
    if (typeof img === "string") return img; // already a URL

    const formData = new FormData();
    formData.append("file", img);

    const res = await fetch(`${API_URL}/upload`, {
      method: "POST",
      body: formData,
    });

    if (!res.ok) throw new Error("Upload failed");

    const data = await res.json();
    return data.url; // uploaded image URL
  };

  // Helper function to get trip by ID from either useTripList or loadedTripsData
  const getTripById = (tripId: number) => {
    // First try from useTripList (for create mode or when trip is in the list)
    const fromList = tripsData?.items?.find((t: TripList) => t.id === tripId);
    if (fromList) return fromList;

    // If not found, try from loadedTripsData (for edit mode)
    const fromLoaded = loadedTripsData?.find((t: any) => t.id === tripId);
    if (fromLoaded) return fromLoaded;

    // Finally try from allTrips (for "all" mode)
    const fromAll = allTrips.find((t: TripList) => t.id === tripId);
    return fromAll;
  };

  const onSubmit = async (values: FormPromo, customStatus?: string) => {
    setIsLoadingOnSubmit(true);

    try {
      const isEditMode = !!id;
      const url = isEditMode ? `${API_URL}/promos/${id}` : `${API_URL}/promos`;
      const method = isEditMode ? "PUT" : "POST";

      // Only upload if imagePromo exists and is valid
      let uploadImagePromoUrl = "";
      if (imagePromo) {
        uploadImagePromoUrl = await uploadImage(imagePromo);
      }

      // Build tripConfigs array from state (date rules removed - now global)
      const tripsToConfig = selectedTrips.length > 0 ? selectedTrips : allTrips.length > 0 ? allTrips.map((t) => t.id) : [];

      const tripConfigsArray = tripsToConfig
        .filter((tripId) => tripConfigs[tripId]) // Filter out trips without config
        .map((tripId) => {
          const config = tripConfigs[tripId];

          // For cashback vouchers:
          // quotaMinimum -> Global (from Step 3)
          // quotaMaximum -> Per-Trip (from Step 4, as 'Max Pax per Transaksi')
          const qMin = rewardType === "cashback_voucher" ? quotaMinimum : config.quotaMinimum;
          const qMax = rewardType === "cashback_voucher" ? config.quotaMaximum : config.quotaMaximum;

          return {
            tripId,
            // Date rules removed - now global at Promo level
            discountMode: config.discountMode,
            discountValue: config.discountValue?.toString() || "0",
            maximumDiscount: config.maximumDiscount?.toString(),
            quotaMinimum: qMin?.toString(),
            quotaMaximum: qMax?.toString(),
            // Cashback config
            cashbackType: rewardType === "cashback_voucher" ? config.cashbackType || "percentage" : null,
            cashbackPercentage: config.cashbackPercentage?.toString(),
            cashbackFixedAmount: config.cashbackFixedAmount?.toString(),
            cashbackMaximumCap: config.cashbackMaximumCap?.toString(),
            cashbackDistribution: config.cashbackDistribution || "single_voucher",
          };
        });

      const payload = {
        // Basic info
        name: values.name,
        description: description, // Use state variable
        terms: termsContent, // Add terms field
        image: uploadImagePromoUrl,
        code: values.code ? values.code : `draft-${Date.now()}`,
        statusPublish: customStatus,

        // New fields
        purchasePeriodFrom: purchasePeriod?.from ? dayjs(purchasePeriod.from).toISOString() : undefined,
        purchasePeriodTo: purchasePeriod?.to ? dayjs(purchasePeriod.to).toISOString() : undefined,
        usagePeriodFrom: usagePeriod?.from ? dayjs(usagePeriod.from).toISOString() : undefined,
        usagePeriodTo: usagePeriod?.to ? dayjs(usagePeriod.to).toISOString() : undefined,
        quotaMinimum: quotaMinimum || null,
        quotaMaximum: quotaMaximum || null,
        quotaPerUser: quotaPerUser || null,

        // Global date rules (moved from per-trip)
        dateRuleType: dateRuleType || undefined,
        exceptionDates:
          dateRuleType === "apply-with-exception"
            ? exceptionDates?.map((d) => {
                // Preserve the calendar date when converting to UTC
                const localDate = dayjs(d);
                return dayjs.utc(`${localDate.format("YYYY-MM-DD")}T00:00:00.000Z`).toISOString();
              })
            : [],
        // DEPRECATED: Legacy fields
        specificDates: selectedSpecificDates?.map((d) => dayjs(d).toISOString()) || [],
        weeklyDays: weeklyDays || [],
        monthlyMonths: monthlyMonths || [],

        // Global promo fields
        isGlobalPromo: isGlobalPromo,
        globalDiscountMode: isGlobalPromo ? globalDiscountMode : undefined,
        globalDiscountValue: isGlobalPromo ? globalDiscountValue?.toString() : undefined,
        globalMaximumDiscount: isGlobalPromo && globalMaximumDiscount ? globalMaximumDiscount.toString() : null,
        globalQuotaType: isGlobalPromo ? globalQuotaType : undefined,

        tripConfigs: isGlobalPromo ? [] : tripConfigsArray, // Empty array for global promos

        // Cashback fields
        rewardType,
        cashbackPercentage: rewardType === "cashback_voucher" ? cashbackPercentage : null,
        cashbackExpiryDays: rewardType === "cashback_voucher" ? cashbackExpiryDays : null,

        // Legacy fields for backward compatibility
        type: selectedType?.id || undefined,
        discount: values.discount || undefined,
        quota: values.quota || undefined,
        startDate: selectedDate?.from ? dayjs(selectedDate?.from).format("YYYY-MM-DD") : undefined,
        expiry: selectedDate?.to ? dayjs(selectedDate?.to).format("YYYY-MM-DD") : undefined,
      };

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
        toast.success(`Berhasil menyimpan promo`, {
          position: "top-center",
        });

        setTimeout(() => {
          navigate("/promo");
        }, 1000);
      } else {
        toast.error(data?.error ?? "Gagal membuat promo", {
          position: "top-center",
        });
      }
    } catch (error) {
      console.error("onSubmit Promo error: ", error);
      toast.error("Gagal mengupload foto atau menyimpan data", {
        position: "top-center",
      });
    } finally {
      setIsLoadingOnSubmit(false);
    }
  };

  // Handle save (draft or published)
  const handleSave = async (status: string) => {
    const values = getValues();
    await onSubmit(values, status);
  };

  console.log(tripConfigs, "tripConfigs");

  const handleTripTypeChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setValue("tripType", e.target.value as "all" | "specific");
  };

  const handleNext = () => {
    if (step < steps.length) {
      // Skip step 2 (trip selection) and step 4 (per-trip config) for global promos
      if (isGlobalPromo) {
        if (step === 1)
          setStep(3); // Skip to step 3 (global rules)
        else if (step === 3)
          setStep(5); // Skip to review
        else setStep(step + 1);
      } else {
        setStep(step + 1);
      }
    }
  };

  const handlePrevious = () => {
    if (step > 1) {
      // Skip step 2 and 4 when going back for global promos
      if (isGlobalPromo) {
        if (step === 3)
          setStep(1); // Skip back to step 1
        else if (step === 5)
          setStep(3); // Skip back to step 3
        else setStep(step - 1);
      } else {
        setStep(step - 1);
      }
    }
  };

  // Validation for Step 1
  const isStep1Valid = useMemo(() => {
    const hasName = watch("name")?.trim() !== "";
    const hasType = selectedType !== null;
    const hasDescription = description.trim() !== "" && description !== "<p></p>";
    const hasTermsContent = termsContent.trim() !== "" && termsContent !== "<p></p>";

    return hasName && hasType && hasDescription && hasTermsContent;
  }, [watch("name"), selectedType, description, termsContent]);

  return (
    <>
      <PageMeta title="Promo Form" description="Promo Form" />

      <form className="bg-white p-3 sm:p-4 w-full">
        {/* Header */}
        <PageTitle hasBack pageTitle={id ? "Detail Promo" : "Tambah Promo Baru"} />

        {/* Step Indicator - Responsive */}
        <div className="my-6 sm:my-8 overflow-x-auto pb-2">
          <div className="flex items-center justify-between min-w-[640px] sm:min-w-0">
            {steps.map((s, index) => (
              <div key={s.number} className="flex items-center flex-1">
                <div className="flex flex-row gap-2 sm:gap-4 items-center">
                  {/* Step Circle */}
                  <div className={`w-8 h-8 sm:w-10 sm:h-10 rounded-full flex items-center justify-center font-semibold text-xs sm:text-sm transition-all ${step === s.number ? "bg-blue-600 text-white" : step > s.number ? "bg-blue-600 text-white" : "bg-gray-200 text-gray-500"}`}>
                    {step > s.number ? (
                      <svg className="w-4 h-4 sm:w-6 sm:h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
                      </svg>
                    ) : (
                      s.number
                    )}
                  </div>
                  {/* Step Label - Hide on mobile, show on sm */}
                  <p className={`hidden sm:block text-xs font-medium whitespace-nowrap ${step === s.number ? "text-blue-600" : step > s.number ? "text-blue-600" : "text-gray-500"}`}>{s.label}</p>
                </div>
                {/* Connector Line */}
                {index < steps.length - 1 && <div className={`flex-1 h-0.5 sm:h-1 mx-1 sm:mx-2 transition-all ${step > s.number ? "bg-blue-600" : "bg-gray-200"}`} />}
              </div>
            ))}
          </div>
        </div>

        <div className="my-4">
          <h2 className="text-base sm:text-lg font-medium">{steps[step - 1].label}</h2>
          <p className="text-xs sm:text-sm text-gray-600">
            {step === 1 && "Lengkapi informasi dasar promo untuk detail penggunaan dan lain lain."}
            {step === 2 && "Pilih paket trip yang akan dibuat."}
            {step === 3 && "These rules apply to all selected destinations"}
            {step === 4 && "Atur aturan tanggal dan diskon untuk setiap destinasi yang dipilih."}
            {step === 5 && "Review semua informasi sebelum menyimpan promo."}
          </p>
        </div>

        {/* Step 1: Form Create Promo */}
        {step === 1 && (
          <div className="w-full space-y-4 sm:space-y-5">
            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4">
              <div className="w-full sm:w-3/4 space-y-4 sm:space-y-5">
                {/* Name */}
                <TextInput
                  name="name"
                  required
                  type="text"
                  control={control}
                  label="Nama Promo"
                  placeholder="Masukkan nama Promo"
                  value={watch("name")}
                  rules={{
                    validate: (values: any) => {
                      if (!values) return "Nama promo harus diisi";
                      return true;
                    },
                  }}
                  disabled={seeOnly}
                />
              </div>
              <div className="w-full sm:w-full space-y-4 sm:space-y-5">
                {/* Type */}
                <Select
                  value={selectedType}
                  name="type"
                  control={control}
                  label="Jenis Trip"
                  placeholder="Pilih Jenis Trip"
                  options={tripTypeOptions}
                  onChangeExtra={(val) => setSelectedType(val)}
                  required
                  rules={{
                    validate: (values: any) => {
                      if (!values && !isDraft) return "Tipe Trip harus diisi";
                      return true;
                    },
                  }}
                  disabled={seeOnly}
                />
              </div>
            </div>

            {/* Promo Type: Global vs Trip-Specific */}
            <div className="space-y-2 sm:space-y-3">
              <label className="text-sm sm:text-[14px] font-medium">Tipe Promo</label>
              <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                <label className="flex items-center gap-2 text-sm sm:text-base">
                  <input type="radio" checked={!isGlobalPromo} onChange={() => setIsGlobalPromo(false)} disabled={seeOnly} className="w-4 h-4" />
                  <span>Trip-Specific (dengan PromoTrip)</span>
                </label>
                <label className="flex items-center gap-2 text-sm sm:text-base">
                  <input type="radio" checked={isGlobalPromo} onChange={() => setIsGlobalPromo(true)} disabled={seeOnly} className="w-4 h-4" />
                  <span>Global (berlaku untuk semua trip)</span>
                </label>
              </div>
            </div>

            {/* Reward Type: Direct Discount vs Cashback */}
            <div className="space-y-2 sm:space-y-3">
              <label className="text-sm sm:text-[14px] font-medium">Tipe Reward</label>
              <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                <label className="flex items-center gap-2 text-sm sm:text-base">
                  <input type="radio" checked={rewardType === "direct_discount"} onChange={() => setRewardType("direct_discount")} disabled={seeOnly} className="w-4 h-4" />
                  <span>Diskon Langsung</span>
                </label>
                <label className="flex items-center gap-2 text-sm sm:text-base">
                  <input type="radio" checked={rewardType === "cashback_voucher"} onChange={() => setRewardType("cashback_voucher")} disabled={seeOnly} className="w-4 h-4" />
                  <span>Cashback Voucher</span>
                </label>
              </div>
            </div>

            {/* Cashback Configuration - Commented out */}
            {/* {rewardType === "cashback_voucher" && ( ... )} */}

            <div className="w-full space-y-4 sm:space-y-5">
              {/* Description */}
              <div className="space-y-2">
                <label className="text-sm sm:text-[14px] font-medium">
                  Deskripsi Promo <span className="text-red-500">*</span>
                </label>
                <ReactQuill theme="snow" value={description} onChange={setDescription} modules={modules} formats={formats} placeholder="Masukkan deskripsi promo" readOnly={seeOnly} className="bg-white text-sm" />
                {!description && <span className="text-xs sm:text-sm text-red-500">Deksripsi promo harus diisi</span>}
              </div>

              {/* Terms & Conditions */}
              <div className="space-y-2">
                <label className="text-sm sm:text-[14px] font-medium">
                  Syarat & Ketentuan <span className="text-red-500">*</span>
                </label>
                <ReactQuill theme="snow" value={termsContent} onChange={setTermsContent} modules={modules} formats={formats} placeholder="Masukkan syarat & ketentuan promo" readOnly={seeOnly} className="bg-white text-sm" />
                {!termsContent && <span className="text-xs sm:text-sm text-red-500">Syarat & ketentuan promo harus diisi</span>}
              </div>
            </div>

            <div className="space-y-4 sm:space-y-5">
              <div className="w-full sm:w-1/2 md:w-1/4">
                {/* Code Promo */}
                <TextInput
                  name="code"
                  type="text"
                  control={control}
                  label="Kode Promo"
                  placeholder="Masukkan Kode Promo"
                  value={watch("code")}
                  rules={{
                    validate: (values: any) => {
                      if (!values && !isDraft) return "Kode Promo harus diisi";
                      return true;
                    },
                  }}
                  disabled={seeOnly}
                />
              </div>

              {/* Upload Image Promo */}
              <div className="space-y-2 sm:space-y-3">
                <p className="text-sm sm:text-base">Upload gambar promo</p>

                {imagePromo ? (
                  <div className="relative w-[140px] sm:w-[172px] h-[54px] sm:h-[66px]">
                    <img src={typeof imagePromo === "string" ? imagePromo : URL.createObjectURL(imagePromo)} alt="plus" className="w-full h-full rounded-lg object-cover" />
                    {!seeOnly && (
                      <button
                        type="button"
                        onClick={(e) => {
                          (e.stopPropagation(), setImagePromo(""));
                        }}
                        className="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-5 h-5 sm:w-6 sm:h-6 flex items-center justify-center text-xs"
                      >
                        x
                      </button>
                    )}
                  </div>
                ) : (
                  <div
                    onClick={() => {
                      document.getElementById("imagePromo")?.click();
                    }}
                    className={`relative w-[140px] sm:w-[172px] h-[54px] sm:h-[66px] ring-2 ring-blue-300 bg-blue-100/50 rounded-lg ${seeOnly ? "cursor-not-allowed" : "cursor-pointer"}`}
                  >
                    <img src="/images/icons/plus.svg" alt="plus" className="absolute top-1/2 left-1/2 -translate-y-1/2 -translate-x-1/2 w-5 h-5 sm:w-6 sm:h-6" />
                  </div>
                )}
                <input type="file" name="image" id="imagePromo" accept="image/*" hidden disabled={seeOnly} onChange={handleFileChange} />
                <p className="text-xs italic text-slate-500">Upload gambar maksimal 1Mb</p>
              </div>
            </div>
          </div>
        )}

        {/* Step 2: Trip Selection */}
        {step === 2 && !isGlobalPromo && (
          <div className="w-full space-y-4 sm:space-y-5">
            <div className="grid grid-cols-1 gap-4 sm:gap-6">
              {/* Right Column: Available Trips */}
              <div className="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4">
                <div onClick={() => setValue("tripType", "specific")} className={`flex items-center gap-2 px-3 sm:px-4 py-2 sm:py-3 rounded-lg border cursor-pointer transition-all w-full sm:w-auto ${watch("tripType") === "specific" ? "border-blue-600 bg-blue-50" : "border-gray-200 hover:border-blue-300"}`}>
                  <div className={`w-4 h-4 sm:w-5 sm:h-5 rounded-full border flex items-center justify-center ${watch("tripType") === "specific" ? "border-blue-600" : "border-gray-300"}`}>{watch("tripType") === "specific" && <div className="w-2 h-2 sm:w-2.5 sm:h-2.5 rounded-full bg-blue-600" />}</div>
                  <span className={`text-xs sm:text-sm font-medium ${watch("tripType") === "specific" ? "text-blue-900" : "text-gray-700"}`}>Trip Tertentu</span>
                </div>

                <div
                  onClick={() => {
                    setValue("tripType", "all");
                    setSelectedTrips([]);
                  }}
                  className={`flex items-center gap-2 px-3 sm:px-4 py-2 sm:py-3 rounded-lg border cursor-pointer transition-all w-full sm:w-auto ${watch("tripType") === "all" ? "border-blue-600 bg-blue-50" : "border-gray-200 hover:border-blue-300"}`}
                >
                  <div className={`w-4 h-4 sm:w-5 sm:h-5 rounded-full border flex items-center justify-center ${watch("tripType") === "all" ? "border-blue-600" : "border-gray-300"}`}>{watch("tripType") === "all" && <div className="w-2 h-2 sm:w-2.5 sm:h-2.5 rounded-full bg-blue-600" />}</div>
                  <span className={`text-xs sm:text-sm font-medium ${watch("tripType") === "all" ? "text-blue-900" : "text-gray-700"}`}>Semua Trip</span>
                </div>
              </div>

              {watch("tripType") === "specific" && (
                <div className="col-span-6 space-y-4">
                  <div className="space-y-4">
                    {/* Search Input */}
                    <div className="relative w-full max-w-full sm:max-w-md">
                      <div className="absolute inset-y-0 left-0 flex items-center pl-3 pointer-events-none">
                        <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
                        </svg>
                      </div>
                      <input type="text" placeholder="Cari destinasi..." value={searchQuery} onChange={(e) => setSearchQuery(e.target.value)} className="w-full pl-10 pr-4 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent" />
                    </div>
                  </div>

                  {/* Trip Cards Grid */}
                  <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-3 sm:gap-4">
                    {tripsData?.items?.map((trip: TripList) => {
                      const isSelected = selectedTrips.includes(trip.id);
                      return (
                        <div key={trip.id} onClick={() => !seeOnly && handleTripSelection(trip.id)} className={`relative border rounded-lg p-3 sm:p-4 cursor-pointer transition-all ${isSelected ? "border-blue-500 bg-blue-50 ring-1 sm:ring-2 ring-blue-500" : "border-gray-200 hover:border-blue-300 hover:bg-gray-50"}`}>
                          {/* Trip Badge */}
                          <div className="flex flex-wrap gap-1 sm:gap-2 mb-2 sm:mb-3">
                            <span className="inline-flex items-center px-2 sm:px-2.5 py-0.5 sm:py-1 rounded text-xs font-medium bg-orange-500 text-white">{trip.days} hari</span>
                            {trip.location && <span className="inline-flex items-center px-2 sm:px-2.5 py-0.5 sm:py-1 rounded text-xs font-medium bg-gray-100">{trip.location}</span>}
                          </div>

                          {/* Checkbox */}
                          <div className="flex items-start gap-2 sm:gap-3">
                            <div className={`flex-shrink-0 w-6 h-6 sm:w-8 sm:h-8 rounded border-2 flex items-center justify-center transition-all ${isSelected ? "bg-blue-500 border-blue-500" : "bg-gray-100 border-gray-100"}`}>
                              {isSelected ? (
                                <svg className="w-4 h-4 sm:w-5 sm:h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={3} d="M5 13l4 4L19 7" />
                                </svg>
                              ) : (
                                <MapPin className="w-4 h-4 sm:w-5 sm:h-5" />
                              )}
                            </div>

                            <div className="flex-1 min-w-0">
                              <h4 className="text-xs sm:text-sm font-semibold text-gray-900 mb-1 line-clamp-2">{trip.title}</h4>
                              <p className="text-xs text-gray-600 line-clamp-1">{trip.subtitle || trip.location || ""}</p>
                            </div>
                          </div>
                        </div>
                      );
                    })}
                  </div>

                  {/* Warning Message */}
                  <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-3 sm:p-4 flex gap-2 sm:gap-3">
                    <svg className="w-4 h-4 sm:w-5 sm:h-5 text-yellow-600 flex-shrink-0 mt-0.5" fill="currentColor" viewBox="0 0 20 20">
                      <path fillRule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clipRule="evenodd" />
                    </svg>
                    <p className="text-xs sm:text-sm text-yellow-800">Aturan promo akan diterapkan ke semua destinasi yang dipilih. Kamu dapat mengatur aturan tanggal dan diskon khusus untuk setiap destinasi di langkah berikutnya.</p>
                  </div>
                </div>
              )}
            </div>
          </div>
        )}

        {/* Step 3: Rules */}
        {step === 3 && (
          <div className="w-full space-y-5 sm:space-y-6">
            <div className="space-y-5 sm:space-y-6">
              {/* Global Discount Configuration */}
              {isGlobalPromo && rewardType !== "cashback_voucher" && (
                <div className="space-y-3 sm:space-y-4">
                  <h3 className="text-sm sm:text-base font-medium">Pengaturan Diskon</h3>

                  {/* Discount Type Radio Buttons */}
                  <div className="space-y-2">
                    <label className="text-xs sm:text-sm text-gray-600">Discount Type</label>
                    <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                      <label className="flex items-center gap-2 text-sm">
                        <input type="radio" checked={globalDiscountMode === "percentage"} onChange={() => setGlobalDiscountMode("percentage")} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                        <span>Percentage</span>
                      </label>
                      <label className="flex items-center gap-2 text-sm">
                        <input
                          type="radio"
                          checked={globalDiscountMode === "fix-amount"}
                          onChange={() => {
                            setGlobalDiscountMode("fix-amount");
                            setGlobalMaximumDiscount(null);
                          }}
                          className="w-4 h-4 text-blue-600"
                          disabled={seeOnly}
                        />
                        <span>Fix Amount</span>
                      </label>
                    </div>
                  </div>

                  {/* Discount Value */}
                  <div className="space-y-2">
                    <label className="text-xs sm:text-sm text-gray-600">Discount Value ({globalDiscountMode === "percentage" ? "%" : "Rp"})*</label>
                    <input
                      type="number"
                      value={globalDiscountValue}
                      onChange={(e) => {
                        const value = e.target.value;
                        if (value === "") {
                          setGlobalDiscountValue(0);
                        } else {
                          setGlobalDiscountValue(globalDiscountMode === "fix-amount" ? parseInt(value, 10) || 0 : parseFloat(value) || 0);
                        }
                      }}
                      step={globalDiscountMode === "fix-amount" ? "1" : "0.01"}
                      className="w-full p-2 sm:p-2.5 text-sm border rounded"
                      placeholder={globalDiscountMode === "percentage" ? "e.g., 10" : "e.g., 50000"}
                      disabled={seeOnly}
                    />
                  </div>

                  {/* Maximum Discount (only for percentage mode) */}
                  {globalDiscountMode === "percentage" && (
                    <div className="space-y-2">
                      <label className="text-xs sm:text-sm text-gray-600">Batas Maksimal Diskon (Rp)</label>
                      <div className="relative">
                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-500 text-sm">Rp</span>
                        <input type="number" value={globalMaximumDiscount || ""} onChange={(e) => setGlobalMaximumDiscount(e.target.value ? Number(e.target.value) : null)} className="w-full p-2 sm:p-2.5 pl-8 sm:pl-10 text-sm border rounded" placeholder="88000" disabled={seeOnly} />
                      </div>
                      <p className="text-xs text-gray-500">Kosongkan jika tidak ada batas maksimal diskon.</p>
                    </div>
                  )}
                </div>
              )}

              {/* Periode Pembelian (Purchase Period) */}
              <div className="space-y-2 sm:space-y-3">
                <label className="text-sm sm:text-base font-medium">Periode Pembelian</label>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                  {/* Tanggal Mulai */}
                  <div className="space-y-2">
                    <label className="text-xs sm:text-sm text-gray-600">
                      Tanggal Mulai<span className="text-red-500">*</span>
                    </label>
                    <Popover>
                      <PopoverTrigger asChild>
                        <button type="button" className="w-full px-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg flex items-center gap-2 hover:border-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500" disabled={seeOnly}>
                          <CalendarIcon className="w-4 h-4 text-gray-400 flex-shrink-0" />
                          <span className={`truncate ${purchasePeriod?.from ? "text-gray-900" : "text-gray-400"}`}>{purchasePeriod?.from ? dayjs(purchasePeriod.from).format("DD/MM/YYYY") : "dd/mm/yyyy"}</span>
                        </button>
                      </PopoverTrigger>
                      <PopoverContent className="w-auto p-0 bg-white rounded-lg shadow-lg border z-50">
                        <DayPicker mode="single" selected={purchasePeriod?.from} onSelect={(date) => setPurchasePeriod({ ...purchasePeriod, from: date })} className="p-2 sm:p-3" />
                      </PopoverContent>
                    </Popover>
                  </div>

                  {/* Tanggal Berakhir */}
                  <div className="space-y-2">
                    <label className="text-xs sm:text-sm text-gray-600">
                      Tanggal Berakhir<span className="text-red-500">*</span>
                    </label>
                    <Popover>
                      <PopoverTrigger asChild>
                        <button type="button" className="w-full px-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg flex items-center gap-2 hover:border-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500" disabled={seeOnly}>
                          <CalendarIcon className="w-4 h-4 text-gray-400 flex-shrink-0" />
                          <span className={`truncate ${purchasePeriod?.to ? "text-gray-900" : "text-gray-400"}`}>{purchasePeriod?.to ? dayjs(purchasePeriod.to).format("DD/MM/YYYY") : "dd/mm/yyyy"}</span>
                        </button>
                      </PopoverTrigger>
                      <PopoverContent className="w-auto p-0 bg-white rounded-lg shadow-lg border z-50">
                        <DayPicker mode="single" selected={purchasePeriod?.to} onSelect={(date) => setPurchasePeriod({ from: purchasePeriod?.from, to: date })} className="p-2 sm:p-3" disabled={(date) => (purchasePeriod?.from ? date < purchasePeriod.from : false)} />
                      </PopoverContent>
                    </Popover>
                  </div>
                </div>
              </div>

              {/* Periode Penggunaan (Usage Period) */}
              <div className="space-y-2 sm:space-y-3">
                <label className="text-sm sm:text-base font-medium">Periode Penggunaan</label>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                  {/* Tanggal Mulai */}
                  <div className="space-y-2">
                    <label className="text-xs sm:text-sm text-gray-600">
                      Tanggal Mulai<span className="text-red-500">*</span>
                    </label>
                    <Popover>
                      <PopoverTrigger asChild>
                        <button type="button" className="w-full px-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg flex items-center gap-2 hover:border-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500" disabled={seeOnly}>
                          <CalendarIcon className="w-4 h-4 text-gray-400 flex-shrink-0" />
                          <span className={`truncate ${usagePeriod?.from ? "text-gray-900" : "text-gray-400"}`}>{usagePeriod?.from ? dayjs(usagePeriod.from).format("DD/MM/YYYY") : "dd/mm/yyyy"}</span>
                        </button>
                      </PopoverTrigger>
                      <PopoverContent className="w-auto p-0 bg-white rounded-lg shadow-lg border z-50">
                        <DayPicker mode="single" selected={usagePeriod?.from} onSelect={(date) => setUsagePeriod({ ...usagePeriod, from: date })} className="p-2 sm:p-3" />
                      </PopoverContent>
                    </Popover>
                  </div>

                  {/* Tanggal Berakhir */}
                  <div className="space-y-2">
                    <label className="text-xs sm:text-sm text-gray-600">
                      Tanggal Berakhir<span className="text-red-500">*</span>
                    </label>
                    <Popover>
                      <PopoverTrigger asChild>
                        <button type="button" className="w-full px-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg flex items-center gap-2 hover:border-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500" disabled={seeOnly}>
                          <CalendarIcon className="w-4 h-4 text-gray-400 flex-shrink-0" />
                          <span className={`truncate ${usagePeriod?.to ? "text-gray-900" : "text-gray-400"}`}>{usagePeriod?.to ? dayjs(usagePeriod.to).format("DD/MM/YYYY") : "dd/mm/yyyy"}</span>
                        </button>
                      </PopoverTrigger>
                      <PopoverContent className="w-auto p-0 bg-white rounded-lg shadow-lg border z-50">
                        <DayPicker mode="single" selected={usagePeriod?.to} onSelect={(date) => setUsagePeriod({ from: usagePeriod?.from, to: date })} className="p-2 sm:p-3" disabled={(date) => (usagePeriod?.from ? date < usagePeriod.from : false)} />
                      </PopoverContent>
                    </Popover>
                  </div>
                </div>
              </div>

              {/* Quota Configuration */}
              {(isGlobalPromo || rewardType === "cashback_voucher") && (
                <div className="space-y-3 sm:space-y-3 mt-4 sm:mt-6">
                  <h3 className="text-sm sm:text-base font-medium">Pengaturan Kuota</h3>

                  {/* Quota Type Selection */}
                  <div className="space-y-2 sm:space-y-3 mb-3 sm:mb-4">
                    <label className="text-xs sm:text-sm text-gray-600">Tipe Pengurangan Kuota</label>
                    <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                      <label className="flex items-center gap-2 cursor-pointer text-sm">
                        <input type="radio" name="globalQuotaType" value="booking" checked={globalQuotaType === "booking"} onChange={() => setGlobalQuotaType("booking")} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                        <span>Per Booking (1x per transaksi)</span>
                      </label>
                      <label className="flex items-center gap-2 cursor-pointer text-sm">
                        <input type="radio" name="globalQuotaType" value="participant" checked={globalQuotaType === "participant"} onChange={() => setGlobalQuotaType("participant")} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                        <span>Per Peserta (Sesuai jumlah pax)</span>
                      </label>
                    </div>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
                    {/* Quota Minimum */}
                    <div className="space-y-2">
                      <label className="text-xs sm:text-sm text-gray-600">Kuota Minimum</label>
                      <div className="relative">
                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                          <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"></path>
                            <circle cx="9" cy="7" r="4"></circle>
                            <path d="M22 21v-2a4 4 0 0 0-3-3.87"></path>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                          </svg>
                        </span>
                        <input type="number" value={quotaMinimum || ""} onChange={(e) => setQuotaMinimum(e.target.value ? Number(e.target.value) : null)} className="w-full p-2 sm:p-2.5 pl-8 sm:pl-10 text-sm border rounded" placeholder="2" disabled={seeOnly} />
                      </div>
                    </div>

                    {/* Quota Maximum */}
                    <div className="space-y-2">
                      <label className="text-xs sm:text-sm text-gray-600">Kuota Maksimum</label>
                      <div className="relative">
                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                          <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"></path>
                            <circle cx="9" cy="7" r="4"></circle>
                            <path d="M22 21v-2a4 4 0 0 0-3-3.87"></path>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                          </svg>
                        </span>
                        <input type="number" value={quotaMaximum || ""} onChange={(e) => setQuotaMaximum(e.target.value ? Number(e.target.value) : null)} className="w-full p-2 sm:p-2.5 pl-8 sm:pl-10 text-sm border rounded" placeholder="6" disabled={seeOnly} />
                      </div>
                    </div>

                    {/* Quota Per User */}
                    <div className="space-y-2">
                      <label className="text-xs sm:text-sm text-gray-600">Batas Penggunaan Per User</label>
                      <div className="relative">
                        <span className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400">
                          <Users className="w-4 h-4" />
                        </span>
                        <input type="number" value={quotaPerUser || ""} onChange={(e) => setQuotaPerUser(e.target.value ? Number(e.target.value) : null)} className="w-full p-2 sm:p-2.5 pl-8 sm:pl-10 text-sm border rounded" placeholder="Unlimited" disabled={seeOnly} />
                      </div>
                      <p className="text-[10px] sm:text-xs text-gray-500">Kosongkan jika tidak terbatas</p>
                    </div>
                  </div>
                </div>
              )}

              {/* Global Date Rules */}
              <div className="space-y-3 sm:space-y-4 mt-4 sm:mt-6">
                <div className="flex items-center gap-2">
                  <CalendarIcon className="w-4 h-4 sm:w-5 sm:h-5 text-gray-600 flex-shrink-0" />
                  <h3 className="text-sm sm:text-base font-medium">Aturan Tanggal Promo (Global)</h3>
                </div>

                {/* Radio Options */}
                <div className="space-y-3">
                  {/* Apply Period */}
                  <label className={`flex items-start gap-2 sm:gap-3 p-3 sm:p-4 border rounded-lg cursor-pointer transition-all ${dateRuleType === "apply-period" ? "border-blue-500 bg-blue-50" : "border-gray-200 hover:border-gray-300"}`}>
                    <input type="radio" name="globalDateRule" checked={dateRuleType === "apply-period"} onChange={() => setDateRuleType("apply-period")} className="mt-1 w-4 h-4 text-blue-600 flex-shrink-0" disabled={seeOnly} />
                    <div className="flex-1">
                      <div className="font-medium text-xs sm:text-sm">Aplikasikan sesuai periode</div>
                      <div className="text-xs text-gray-600 mt-1">Promo berlaku sesuai periode yang telah ditetapkan.</div>
                    </div>
                  </label>

                  {/* Exception Dates */}
                  <label className={`flex items-start gap-2 sm:gap-3 p-3 sm:p-4 border rounded-lg cursor-pointer transition-all ${dateRuleType === "apply-with-exception" ? "border-blue-500 bg-blue-50" : "border-gray-200 hover:border-gray-300"}`}>
                    <input type="radio" name="globalDateRule" checked={dateRuleType === "apply-with-exception"} onChange={() => setDateRuleType("apply-with-exception")} className="mt-1 w-4 h-4 text-blue-600 flex-shrink-0" disabled={seeOnly} />
                    <div className="flex-1">
                      <div className="font-medium text-xs sm:text-sm">Pengecualian Tanggal</div>
                      <div className="text-xs text-gray-600 mt-1">Promo berlaku kecuali pada tanggal tertentu.</div>

                      {dateRuleType === "apply-with-exception" && (
                        <div className="mt-3 sm:mt-4 space-y-3">
                          {/* Selected dates as chips */}
                          {exceptionDates.length > 0 && (
                            <div className="flex flex-wrap gap-2">
                              {exceptionDates.map((date, index) => (
                                <div key={index} className="bg-gray-100 px-2 sm:px-3 py-1 sm:py-1.5 rounded-md flex items-center gap-1 sm:gap-2 text-xs sm:text-sm">
                                  <span>{dayjs(date).format("DD MMM YYYY")}</span>
                                  {!seeOnly && (
                                    <button
                                      type="button"
                                      onClick={(e) => {
                                        e.preventDefault();
                                        e.stopPropagation();
                                        setExceptionDates((prev) => prev.filter((_, i) => i !== index));
                                      }}
                                      className="text-gray-500 hover:text-red-600 font-bold text-base sm:text-lg leading-none"
                                    >
                                      ×
                                    </button>
                                  )}
                                </div>
                              ))}
                            </div>
                          )}

                          {/* Add date button */}
                          {!seeOnly && (
                            <Popover>
                              <PopoverTrigger asChild>
                                <button type="button" className="text-xs sm:text-sm text-gray-700 hover:text-gray-900 font-medium flex items-center gap-1 px-3 sm:px-4 py-1.5 sm:py-2 border border-gray-300 rounded-md hover:bg-gray-50 transition-colors">
                                  <span className="text-base sm:text-lg leading-none">+</span> Tambah Tanggal
                                </button>
                              </PopoverTrigger>
                              <PopoverContent className="w-auto bg-white rounded-lg shadow-xl border border-gray-200 z-50 mt-2" align="start" sideOffset={5}>
                                <DayPicker
                                  mode="multiple"
                                  selected={exceptionDates}
                                  onSelect={(dates) => {
                                    if (dates && dates.length > exceptionDates.length) {
                                      const newDate = dates.find((d) => !exceptionDates.some((ed) => dayjs(ed).isSame(d, "day")));
                                      if (newDate) {
                                        setExceptionDates((prev) => [...prev, newDate].sort((a, b) => a.getTime() - b.getTime()));
                                      }
                                    }
                                  }}
                                  className="p-2 sm:p-3"
                                />
                              </PopoverContent>
                            </Popover>
                          )}

                          {/* Summary */}
                          {exceptionDates.length > 0 && (
                            <div className="bg-gray-50 p-3 sm:p-4 rounded-lg mt-3 sm:mt-4">
                              <h4 className="text-xs sm:text-sm font-medium mb-2">Promo TIDAK berlaku pada:</h4>
                              <div className="text-xs sm:text-sm text-gray-600 space-y-1">
                                {Object.entries(
                                  exceptionDates.reduce(
                                    (acc, date) => {
                                      const monthYear = dayjs(date).format("MMMM YYYY");
                                      if (!acc[monthYear]) acc[monthYear] = [];
                                      acc[monthYear].push(dayjs(date).format("DD"));
                                      return acc;
                                    },
                                    {} as Record<string, string[]>,
                                  ),
                                ).map(([monthYear, days]) => (
                                  <div key={monthYear}>
                                    • {monthYear}: {days.join(", ")}
                                  </div>
                                ))}
                              </div>
                            </div>
                          )}
                        </div>
                      )}
                    </div>
                  </label>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Step 4: Per-Trip Configuration */}
        {step === 4 && !isGlobalPromo && (
          <div className="w-full space-y-5 sm:space-y-6">
            {(watch("tripType") === "specific" && selectedTrips.length === 0 && (!id || (id && data))) || (watch("tripType") === "all" && allTrips.length === 0) ? (
              <div className="text-center py-8 sm:py-12">
                <p className="text-sm sm:text-base text-gray-500">{watch("tripType") === "all" ? "Memuat data trip..." : "Tidak ada trip yang dipilih. Kembali ke langkah sebelumnya untuk memilih trip."}</p>
              </div>
            ) : (
              <>
                {/* Destination Tabs - Horizontal Scroll on Mobile */}
                <div className="border-b border-gray-200 overflow-x-auto pb-1">
                  <div className="flex gap-1 min-w-max sm:min-w-0 w-full">
                    {(watch("tripType") === "all" ? allTrips.map((t) => t.id) : selectedTrips)?.map((tripId) => {
                      const trip = getTripById(tripId);
                      if (!trip) return null;

                      return (
                        <button
                          key={tripId}
                          type="button"
                          onClick={() => {
                            setActiveTab(tripId);
                            if (!tripConfigs[tripId]) {
                              updateTripConfig(tripId, {
                                tripId,
                                dateRuleType: "apply-period",
                                selectedSpecificDates: [],
                                weeklyDays: [],
                                monthlyMonths: [],
                                discountMode: "percentage",
                                discountValue: 0,
                                price: trip.price || 0,
                              });
                            }
                          }}
                          className={`px-3 sm:px-4 py-2 sm:py-3 text-xs sm:text-sm font-medium whitespace-nowrap border-b-2 transition-colors ${activeTab === tripId ? "border-blue-600 text-blue-600" : "border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300"}`}
                        >
                          {trip.title.length > 20 ? `${trip.title.substring(0, 20)}...` : trip.title}
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Active Tab Content */}
                {activeTab &&
                  tripConfigs[activeTab] &&
                  (() => {
                    const config = tripConfigs[activeTab];
                    const trip = getTripById(activeTab);

                    return (
                      <div className="space-y-5 sm:space-y-6">
                        <div className="grid grid-cols-1 lg:grid-cols-2 gap-5 sm:gap-6">
                          {/* Pengaturan Cashback */}
                          {rewardType === "cashback_voucher" && (
                            <div className="space-y-3 sm:space-y-4">
                              <div className="flex items-center gap-2">
                                <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-600 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                                </svg>
                                <h3 className="text-sm sm:text-base font-medium">Pengaturan Cashback</h3>
                              </div>

                              <div className="space-y-3 sm:space-y-4">
                                {/* Cashback Type */}
                                <div className="space-y-2">
                                  <label className="text-xs sm:text-sm font-medium">Tipe Cashback</label>
                                  <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                                    <label className="flex items-center gap-2 text-sm">
                                      <input type="radio" name={`cashbackType-${activeTab}`} checked={config.cashbackType === "percentage" || !config.cashbackType} onChange={() => updateTripConfig(activeTab, { cashbackType: "percentage", cashbackFixedAmount: undefined })} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                                      <span>Persentase</span>
                                    </label>
                                    <label className="flex items-center gap-2 text-sm">
                                      <input type="radio" name={`cashbackType-${activeTab}`} checked={config.cashbackType === "fixed"} onChange={() => updateTripConfig(activeTab, { cashbackType: "fixed", cashbackPercentage: undefined, cashbackMaximumCap: undefined })} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                                      <span>Nominal Tetap</span>
                                    </label>
                                  </div>
                                </div>

                                {/* Cashback Value Input */}
                                {config.cashbackType === "fixed" ? (
                                  <div className="space-y-2">
                                    <label className="text-xs sm:text-sm font-medium">
                                      Nominal Cashback (Rp)<span className="text-red-500">*</span>
                                    </label>
                                    <div className="relative">
                                      <div className="absolute inset-y-0 left-3 flex items-center pointer-events-none">
                                        <span className="text-gray-500 text-xs sm:text-sm">Rp</span>
                                      </div>
                                      <input type="number" value={config.cashbackFixedAmount ?? ""} onChange={(e) => updateTripConfig(activeTab, { cashbackFixedAmount: e.target.value ? parseFloat(e.target.value) : undefined })} disabled={seeOnly} className="w-full pl-8 sm:pl-10 pr-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" placeholder="0" />
                                    </div>
                                  </div>
                                ) : (
                                  <>
                                    <div className="space-y-2">
                                      <label className="text-xs sm:text-sm font-medium">
                                        Persentase Cashback (%)<span className="text-red-500">*</span>
                                      </label>
                                      <div className="relative">
                                        <input type="number" value={config.cashbackPercentage ?? ""} onChange={(e) => updateTripConfig(activeTab, { cashbackPercentage: e.target.value ? parseFloat(e.target.value) : undefined })} min="0" max="100" step="0.1" disabled={seeOnly} className="w-full px-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" placeholder="0" />
                                        <div className="absolute inset-y-0 right-3 flex items-center pointer-events-none">
                                          <span className="text-gray-500 text-xs sm:text-sm">%</span>
                                        </div>
                                      </div>
                                    </div>

                                    <div className="space-y-2">
                                      <label className="text-xs sm:text-sm font-medium">Maksimal Cashback (Rp)</label>
                                      <div className="relative">
                                        <div className="absolute inset-y-0 left-3 flex items-center pointer-events-none">
                                          <span className="text-gray-500 text-xs sm:text-sm">Rp</span>
                                        </div>
                                        <input type="number" value={config.cashbackMaximumCap ?? ""} onChange={(e) => updateTripConfig(activeTab, { cashbackMaximumCap: e.target.value ? parseFloat(e.target.value) : undefined })} disabled={seeOnly} className="w-full pl-8 sm:pl-10 pr-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" placeholder="Kosongkan jika tidak ada batas" />
                                      </div>
                                    </div>
                                  </>
                                )}

                                {/* Cashback Distribution */}
                                <div className="space-y-2 mt-3 sm:mt-4">
                                  <label className="text-xs sm:text-sm font-medium">Distribusi Voucher</label>
                                  <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                                    <label className="flex items-center gap-2 cursor-pointer text-sm">
                                      <input type="radio" name={`cashbackDistribution-${activeTab}`} checked={config.cashbackDistribution === "single_voucher" || !config.cashbackDistribution} onChange={() => updateTripConfig(activeTab, { cashbackDistribution: "single_voucher" })} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                                      <span>Satu Voucher (Total)</span>
                                    </label>
                                    <label className="flex items-center gap-2 cursor-pointer text-sm">
                                      <input type="radio" name={`cashbackDistribution-${activeTab}`} checked={config.cashbackDistribution === "splitted_voucher"} onChange={() => updateTripConfig(activeTab, { cashbackDistribution: "splitted_voucher" })} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                                      <span>Pecah per Peserta</span>
                                    </label>
                                  </div>
                                  <p className="text-[10px] sm:text-xs text-gray-500">
                                    *Satu Voucher: 1 voucher dengan nilai total cashback.
                                    <br />
                                    *Pecah per Peserta: 1 voucher per peserta dengan nilai cashback masing-masing.
                                  </p>
                                </div>

                                {/* Cashback Estimate Preview */}
                                <div className="mt-3 sm:mt-4 p-3 sm:p-4 bg-gray-50 rounded-lg">
                                  <h4 className="text-xs sm:text-sm font-medium mb-2">Estimasi Cashback</h4>
                                  <div className="space-y-1 text-xs sm:text-sm">
                                    <div className="flex justify-between">
                                      <span className="text-gray-600">Harga Trip</span>
                                      <span className="font-medium">Rp {tripConfigs[activeTab].price.toLocaleString("id-ID")}</span>
                                    </div>
                                    <div className="flex justify-between">
                                      <span className="text-gray-600">Cashback Diterima (per pax)</span>
                                      <span className="font-medium text-green-600">
                                        {config.cashbackType === "fixed"
                                          ? `Rp ${(config.cashbackFixedAmount || 0).toLocaleString("id-ID")}`
                                          : (() => {
                                              let amount = tripConfigs[activeTab].price * ((config.cashbackPercentage || 0) / 100);
                                              if (config.cashbackMaximumCap && amount > config.cashbackMaximumCap) {
                                                amount = config.cashbackMaximumCap;
                                              }
                                              return `Rp ${amount.toLocaleString("id-ID")}`;
                                            })()}
                                      </span>
                                    </div>
                                  </div>
                                </div>
                              </div>
                            </div>
                          )}

                          {/* Pengaturan Diskon */}
                          {rewardType !== "cashback_voucher" && (
                            <div className="space-y-3 sm:space-y-4">
                              <div className="flex items-center gap-2">
                                <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-600 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                                </svg>
                                <h3 className="text-sm sm:text-base font-medium">Pengaturan Diskon</h3>
                              </div>

                              <div className="space-y-3 sm:space-y-4">
                                {/* Discount Type */}
                                <div className="space-y-2">
                                  <label className="text-xs sm:text-sm font-medium">Discount Type</label>
                                  <div className="flex flex-col sm:flex-row gap-2 sm:gap-4">
                                    <label className="flex items-center gap-2 text-sm">
                                      <input type="radio" name={`discountMode-${activeTab}`} checked={config.discountMode === "percentage"} onChange={() => updateTripConfig(activeTab, { discountMode: "percentage", discountValue: 0 })} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                                      <span>Persentase</span>
                                    </label>
                                    <label className="flex items-center gap-2 text-sm">
                                      <input type="radio" name={`discountMode-${activeTab}`} checked={config.discountMode === "fix-amount"} onChange={() => updateTripConfig(activeTab, { discountMode: "fix-amount", discountValue: 0, maximumDiscount: undefined })} className="w-4 h-4 text-blue-600" disabled={seeOnly} />
                                      <span>Fix Amount</span>
                                    </label>
                                  </div>
                                </div>

                                {/* Discount Value */}
                                <div className="space-y-2">
                                  <label className="text-xs sm:text-sm font-medium">
                                    Discount Value ({config.discountMode === "percentage" ? "%" : "Rp"})<span className="text-red-500">*</span>
                                  </label>
                                  <div className="relative">
                                    <input
                                      type="number"
                                      value={config.discountValue ?? ""}
                                      onChange={(e) => {
                                        const value = e.target.value;
                                        updateTripConfig(activeTab, {
                                          discountValue: value === "" ? undefined : config.discountMode === "fix-amount" ? parseInt(value, 10) || undefined : parseFloat(value) || undefined,
                                        });
                                      }}
                                      step={config.discountMode === "fix-amount" ? "1" : "0.01"}
                                      max={config.discountMode === "percentage" ? 100 : undefined}
                                      disabled={seeOnly}
                                      className="w-full px-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                                    />
                                  </div>
                                </div>

                                {/* Maximum Discount */}
                                {config.discountMode === "percentage" && (
                                  <div className="space-y-2">
                                    <label className="text-xs sm:text-sm font-medium">Batas Maksimal Diskon (Rp)</label>
                                    <div className="relative">
                                      <div className="absolute inset-y-0 left-3 flex items-center pointer-events-none">
                                        <span className="text-gray-500 text-xs sm:text-sm">Rp</span>
                                      </div>
                                      <input type="number" value={config.maximumDiscount || ""} onChange={(e) => updateTripConfig(activeTab, { maximumDiscount: e.target.value ? Number(e.target.value) : undefined })} disabled={seeOnly} className="w-full pl-8 sm:pl-10 pr-3 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" />
                                    </div>
                                    <p className="text-[10px] sm:text-xs text-gray-500">Kosongkan jika tidak ada batas maksimal diskon.</p>
                                  </div>
                                )}

                                {/* Discount Preview */}
                                <div className="mt-3 sm:mt-4 p-3 sm:p-4 bg-gray-50 rounded-lg">
                                  <h4 className="text-xs sm:text-sm font-medium mb-2">Contoh Kalkulasi</h4>
                                  <div className="space-y-1 text-xs sm:text-sm">
                                    <div className="flex justify-between">
                                      <span className="text-gray-600">Harga Awal</span>
                                      <span className="font">Rp {tripConfigs[activeTab].price.toLocaleString("id-ID")}</span>
                                    </div>
                                    <div className="flex justify-between">
                                      <span className="text-gray-600">Harga Diskon</span>
                                      <span className="font-medium text-green-600">
                                        {config.discountMode === "percentage"
                                          ? (() => {
                                              let discountAmount = tripConfigs[activeTab].price * (config.discountValue / 100);
                                              if (config.maximumDiscount && discountAmount > config.maximumDiscount) {
                                                discountAmount = config.maximumDiscount;
                                              }
                                              return `Rp ${(tripConfigs[activeTab].price - discountAmount).toLocaleString("id-ID")}`;
                                            })()
                                          : `Rp ${(tripConfigs[activeTab].price - (config.discountValue || 0)).toLocaleString("id-ID")}`}
                                      </span>
                                    </div>
                                  </div>
                                </div>
                              </div>
                            </div>
                          )}

                          {/* Pengaturan Kuota */}
                          <div className="space-y-3 sm:space-y-4">
                            <div className="flex items-center gap-2">
                              <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-400 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
                              </svg>
                              <h3 className="text-sm sm:text-base font-medium">{rewardType === "cashback_voucher" ? "Batasan Peserta (Opsional)" : "Pengaturan Kuota"}</h3>
                            </div>
                            <div className="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4">
                              {/* Kuota Minimum */}
                              {rewardType !== "cashback_voucher" && (
                                <div className="space-y-2 w-full sm:w-48">
                                  <label className="text-xs sm:text-sm text-gray-600">Kuota Minimum</label>
                                  <div className="relative">
                                    <input type="number" value={config.quotaMinimum || ""} onChange={(e) => updateTripConfig(activeTab, { quotaMinimum: Number(e.target.value) })} placeholder="0" disabled={seeOnly} className="w-full pl-8 sm:pl-10 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" />
                                    <div className="absolute inset-y-0 left-3 flex items-center pointer-events-none">
                                      <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
                                      </svg>
                                    </div>
                                  </div>
                                </div>
                              )}

                              {/* Kuota Maximum */}
                              <div className="space-y-2 w-full sm:w-48">
                                <label className="text-xs sm:text-sm text-gray-600">{rewardType === "cashback_voucher" ? "Maksimal Pax per Transaksi" : "Kuota Maksimum"}</label>
                                <div className="relative">
                                  <input type="number" value={config.quotaMaximum || ""} onChange={(e) => updateTripConfig(activeTab, { quotaMaximum: Number(e.target.value) })} placeholder={rewardType === "cashback_voucher" ? "Contoh: 3" : "0"} disabled={seeOnly} className="w-full pl-8 sm:pl-10 py-2 sm:py-2.5 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" />
                                  <div className="absolute inset-y-0 left-3 flex items-center pointer-events-none">
                                    <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
                                    </svg>
                                  </div>
                                </div>
                              </div>
                            </div>
                          </div>
                        </div>
                      </div>
                    );
                  })()}
              </>
            )}
          </div>
        )}

        {/* Effect to set initial active tab for "all" mode */}
        {step === 4 &&
          watch("tripType") === "all" &&
          allTrips.length > 0 &&
          !activeTab &&
          (() => {
            const firstId = allTrips[0].id;
            setActiveTab(firstId);
            if (!tripConfigs[firstId]) {
              updateTripConfig(firstId, {
                tripId: firstId,
                dateRuleType: "apply-period",
                selectedSpecificDates: [],
                weeklyDays: [],
                monthlyMonths: [],
                discountMode: "percentage",
                discountValue: 0,
                price: allTrips[0].price || 0,
              });
            }
          })()}

        {/* Step 5: Summary/Review */}
        {step === 5 && (
          <div className="w-full space-y-6 sm:space-y-8">
            {/* Header */}
            <div className="space-y-1 sm:space-y-2">
              <h2 className="text-lg sm:text-xl font-semibold text-gray-900">Konfigurasi per Destinasi</h2>
              <p className="text-xs sm:text-sm text-gray-600">Atur aturan tanggal dan diskon untuk setiap destinasi yang dipilih</p>
            </div>

            {/* Summary Cards Grid */}
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-3 sm:gap-4">
              {/* Promo Summary Card */}
              <div className="border border-gray-200 rounded-lg p-4 sm:p-6 space-y-3 sm:space-y-4">
                <div className="flex items-center gap-2 pb-2 border-b border-gray-200">
                  <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-700 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                  </svg>
                  <h3 className="text-sm sm:text-base font-semibold text-gray-900">Promo Summary</h3>
                </div>

                <div className="space-y-2 sm:space-y-3">
                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Promo Name</span>
                    <span className="text-xs sm:text-sm font-medium text-gray-900 sm:text-right break-words">{watch("name") || "-"}</span>
                  </div>

                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Trip</span>
                    <span className="text-xs sm:text-sm font-medium text-gray-900 sm:text-right break-words">
                      {(selectedTrips.length > 0 ? selectedTrips : watch("tripType") === "all" ? allTrips.map((t) => t.id) : []).length > 0
                        ? (selectedTrips.length > 0 ? selectedTrips : watch("tripType") === "all" ? allTrips.map((t) => t.id) : [])
                            .map((tripId) => {
                              const trip = getTripById(tripId);
                              return trip?.title;
                            })
                            .join(", ")
                        : "-"}
                    </span>
                  </div>

                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Tipe</span>
                    <span className="text-xs sm:text-sm font-medium text-gray-900 sm:text-right">-</span>
                  </div>
                </div>
              </div>

              {/* Period & Rules Card */}
              <div className="border border-gray-200 rounded-lg p-4 sm:p-6 space-y-3 sm:space-y-4">
                <div className="flex items-center gap-2 pb-2 border-b border-gray-200">
                  <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-700 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                  </svg>
                  <h3 className="text-sm sm:text-base font-semibold text-gray-900">Period & Rules</h3>
                </div>

                <div className="space-y-2 sm:space-y-3">
                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Buying Period</span>
                    <span className="text-xs sm:text-sm font-medium text-gray-900 sm:text-right">{purchasePeriod?.from && purchasePeriod?.to ? `${dayjs(purchasePeriod.from).format("YYYY-MMM-DD")} - ${dayjs(purchasePeriod.to).format("YYYY-MMM-DD")}` : "-"}</span>
                  </div>

                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Usage Period</span>
                    <span className="text-xs sm:text-sm font-medium text-gray-900 sm:text-right">{usagePeriod?.from && usagePeriod?.to ? `${dayjs(usagePeriod.from).format("YYYY-MMM-DD")} - ${dayjs(usagePeriod.to).format("YYYY-MMM-DD")}` : "-"}</span>
                  </div>

                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Discount</span>
                    <div className="sm:text-right space-y-1">
                      {(selectedTrips.length > 0 ? selectedTrips : watch("tripType") === "all" ? allTrips.map((t) => t.id) : []).length > 0 ? (
                        (selectedTrips.length > 0 ? selectedTrips : watch("tripType") === "all" ? allTrips.map((t) => t.id) : []).map((tripId) => {
                          const config = tripConfigs[tripId];
                          const trip = getTripById(tripId);
                          if (!config) return null;
                          return (
                            <div key={tripId} className="text-xs sm:text-sm font-medium text-gray-900">
                              {trip?.title}: {config.discountValue}
                              {config.discountMode === "percentage" ? "%" : " IDR"} off
                            </div>
                          );
                        })
                      ) : (
                        <span className="text-xs sm:text-sm font-medium text-gray-900">-</span>
                      )}
                    </div>
                  </div>
                </div>
              </div>

              {/* Quota & Requirements Card */}
              <div className="border border-gray-200 rounded-lg p-4 sm:p-6 space-y-3 sm:space-y-4">
                <div className="flex items-center gap-2 pb-2 border-b border-gray-200">
                  <svg className="w-4 h-4 sm:w-5 sm:h-5 text-gray-700 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z" />
                  </svg>
                  <h3 className="text-sm sm:text-base font-semibold text-gray-900">Quota & Requirements</h3>
                </div>

                <div className="space-y-2 sm:space-y-3">
                  <div className="flex flex-col sm:flex-row sm:justify-between sm:items-start gap-1">
                    <span className="text-xs sm:text-sm text-gray-500">Minimum Pax</span>
                    <span className="text-xs sm:text-sm font-medium text-gray-900 sm:text-right">
                      <div className="sm:text-right space-y-1">
                        {(selectedTrips.length > 0 ? selectedTrips : watch("tripType") === "all" ? allTrips.map((t) => t.id) : []).length > 0 ? (
                          (selectedTrips.length > 0 ? selectedTrips : watch("tripType") === "all" ? allTrips.map((t) => t.id) : []).map((tripId) => {
                            const config = tripConfigs[tripId];
                            const trip = getTripById(tripId);
                            if (!config || !config.quotaMinimum) return null;
                            return (
                              <div key={tripId} className="text-xs sm:text-sm font-medium text-gray-900">
                                {trip?.title}: {config.quotaMinimum} pax
                              </div>
                            );
                          })
                        ) : (
                          <span className="text-xs sm:text-sm font-medium text-gray-900">-</span>
                        )}
                      </div>
                    </span>
                  </div>
                </div>
              </div>
            </div>

            {/* Mobile App Behavior Preview */}
            <div className="space-y-3 sm:space-y-4">
              <h3 className="text-base sm:text-lg font-semibold text-gray-900">Mobile App Behavior Preview</h3>

              <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3 sm:gap-4">
                {/* Quota Not Used */}
                <div className="border border-gray-300 rounded-lg p-3 sm:p-4 bg-gray-50">
                  <div className="flex items-start gap-2 mb-2">
                    <div className="w-1.5 h-1.5 sm:w-2 sm:h-2 rounded-full bg-gray-400 mt-1.5 flex-shrink-0"></div>
                    <div className="flex-1">
                      <h4 className="font-medium text-xs sm:text-sm text-gray-900 mb-1">Kuota belum terpenuhi</h4>
                      <p className="text-[10px] sm:text-xs text-gray-600">Kurang 1 orang lagi! Amankan diskon 15% kamu sekarang</p>
                    </div>
                  </div>
                </div>

                {/* Promo Applied */}
                <div className="border border-green-300 rounded-lg p-3 sm:p-4 bg-green-50">
                  <div className="flex items-start gap-2 mb-2">
                    <div className="w-1.5 h-1.5 sm:w-2 sm:h-2 rounded-full bg-green-500 mt-1.5 flex-shrink-0"></div>
                    <div className="flex-1">
                      <h4 className="font-medium text-xs sm:text-sm text-green-900 mb-1">Promo Applied</h4>
                      <p className="text-[10px] sm:text-xs text-green-700">🎉 Summer Promo applied! You save IDR 225,000</p>
                    </div>
                  </div>
                </div>

                {/* Quota Exhausted */}
                <div className="border border-red-300 rounded-lg p-3 sm:p-4 bg-red-50">
                  <div className="flex items-start gap-2 mb-2">
                    <div className="w-1.5 h-1.5 sm:w-2 sm:h-2 rounded-full bg-red-500 mt-1.5 flex-shrink-0"></div>
                    <div className="flex-1">
                      <h4 className="font-medium text-xs sm:text-sm text-red-900 mb-1">Quota Exhausted</h4>
                      <p className="text-[10px] sm:text-xs text-red-700">Yah, kuota promoya sudah penuh. Cek tanggal lain, yuk!</p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Button Navigation */}
        <div className="w-full flex flex-col-reverse sm:flex-row justify-between gap-3 sm:gap-x-3 mt-6 sm:mt-8">
          <div className="w-full sm:w-auto">
            {step > 1 && (
              <Button type="button" variant="outline" onClick={() => handlePrevious()} className="w-full sm:w-auto">
                Sebelumnya
              </Button>
            )}
          </div>
          <div className="flex flex-col sm:flex-row gap-3 w-full sm:w-auto">
            {step < steps.length ? (
              <>
                <Button type="button" variant="outline" onClick={() => handleSave("draft")} disabled={isLoadingOnSubmit || seeOnly || !watch("name")} className="w-full sm:w-auto order-2 sm:order-1">
                  {isLoadingOnSubmit ? "Menyimpan..." : "Simpan sebagai Draft"}
                </Button>
                <Button type="button" variant="primary" onClick={() => handleNext()} className="w-full sm:w-auto order-1 sm:order-2">
                  Selanjutnya
                </Button>
              </>
            ) : (
              <>
                <Button type="button" variant="outline" onClick={() => handleSave("draft")} disabled={isLoadingOnSubmit || seeOnly} className="w-full sm:w-auto order-2 sm:order-1">
                  {isLoadingOnSubmit ? "Menyimpan..." : "Simpan sebagai Draft"}
                </Button>
                <Button type="button" variant="primary" onClick={() => handleSave("published")} disabled={isLoadingOnSubmit || seeOnly} className="w-full sm:w-auto order-1 sm:order-2">
                  {isLoadingOnSubmit ? "Menyimpan..." : "Publikasikan"}
                </Button>
              </>
            )}
          </div>
        </div>
      </form>
    </>
  );
}
