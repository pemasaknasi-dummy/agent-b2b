import { useForm } from "react-hook-form";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageTitle from "../../components/common/PageTitle";
import { CalendarIcon, Search, Trash } from "lucide-react";
import { useEffect, useState, useRef } from "react";
import dayjs from "dayjs";
import { DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";
import { TextInput } from "../../components/form-input/text-input";
import { Select } from "../../components/form-input/dropdown";
import { Combobox } from "@headlessui/react";
import { useNavigate, useSearchParams } from "react-router";
import toast from "react-hot-toast";
import Button from "../../components/ui/button/Button";
import { DateWarningModal } from "./components/DateWarningModal";
import { DuplicateNameModal } from "./components/DuplicateNameModal";
import { TripDetail } from "../Trip/type";

const genderOptions = [
  {
    id: "Male",
    label: "Laki-laki",
  },
  {
    id: "Female",
    label: "Perempuan",
  },
];

const labelOptions = [
  {
    id: "pic",
    label: "PIC",
  },
  {
    id: "participant",
    label: "Peserta",
  },
  {
    id: "influencer",
    label: "Influencer",
  },
  {
    id: "giveaway",
    label: "Giveaway",
  },
  {
    id: "employee",
    label: "Karyawan",
  },
];

const sourceOptions = [
  {
    id: "2",
    label: "OTA",
  },
  {
    id: "3",
    label: "Agen",
  },
  // {
  //   id: "4",
  //   label: "Free",
  // },
  {
    id: "5",
    label: "Marketplace",
  },
  {
    id: "6",
    label: "Sales/Admin",
  },
];

interface SelectProps {
  id: string;
  label: string;
}

interface AdditionalDepartureState {
  additionalId: number | null;
  quantity: number | null;
  unit: string | null;
}

interface HiddenInputForm {
  paymentProof: string;
  dateTrip: string;
  orderDate: string;
  destination: string;
  participants: {
    dateOfBirth?: Date;
  }[];
}

interface PaymentProof {
  url: string;
  note: string;
}

interface SelectedFileState {
  file: File | null;
  note: string;
}

export default function CreateDeparture() {
  const navigate = useNavigate();
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [date, setDate] = useState<Date | null>(null);
  const [orderDate, setOrderDate] = useState<Date | null>(null);
  const [warningDate, setWarningDate] = useState<Date | null>(null);
  const [dateId, setDateId] = useState<number | null>(null);
  const [selectedSource, setSelectedSource] = useState<SelectProps | null>(null);
  const [adminPaymentStatus, setAdminPaymentStatus] = useState<string>("UNPAID");

  const [selectedTrip, setSelectedTrip] = useState<Partial<TripDetail>>({});
  const [enabledDates, setEnabledDates] = useState<Date[]>([]);
  const [selectedFiles, setSelectedFiles] = useState<SelectedFileState[]>([]);
  const [paymentProofs, setPaymentProofs] = useState<PaymentProof[]>([]);
  const [isDateWarning, setIsDateWarning] = useState(false);
  const [isCreateFromDetail, setIsCreateFromDetail] = useState(false);
  const [isDuplicateNameModal, setIsDuplicateNameModal] = useState(false);
  const [duplicateNames, setDuplicateNames] = useState<{ name: string; indices: number[] }[]>([]);
  const participantRefs = useRef<(HTMLDivElement | null)[]>([]);

  // STATE Destination Trip
  const [selected, setSelected] = useState<any | null>(null);
  const [selectedDestination, setSelectedDestination] = useState<Partial<TripDetail>>({});
  const [isSelectedDestination, setIsSelectedDestination] = useState<boolean>(false);
  const [results, setResults] = useState<any[]>([]);
  const [isFocusDestination, setIsFocusDestination] = useState<boolean>(false);
  const [destinationInputTerm, setDestinationInputTerm] = useState("");
  const [destinationInputFinal, setDestinationInputFinal] = useState("");
  const [lastValidSelectedDestination, setLastValidSelectedDestination] = useState<Partial<TripDetail>>({});

  const [additionals, setAdditionals] = useState<AdditionalDepartureState[]>([
    {
      additionalId: null,
      quantity: null,
      unit: null,
    },
  ]);
  const [participants, setParticipants] = useState([
    {
      name: "",
      label: {} as any,
      phone: "",
      gender: {} as any,
      dateOfBirth: null,
      noKtp: "",
      meetingPoint: {} as any,
    },
  ]);
  const [queries, setQueries] = useState<string[]>([]);

  const handleQueryChange = (index: number, value: string) => {
    setQueries((prev) => {
      const updated = [...prev];
      updated[index] = value;
      return updated;
    });
  };

  const {
    register,
    handleSubmit,
    formState: { errors },
    setValue,
    setError,
    control,
    clearErrors,
    unregister,
  } = useForm<HiddenInputForm>({
    mode: "onChange",
  });

  const [searchParams] = useSearchParams();

  const tripTitle = searchParams.get("tripTitle");
  const tripId = searchParams.get("tripId");
  const tripDate = searchParams.get("tripDate");
  const isCreateNewFromDetail = tripTitle && tripId && tripDate;
  const isFreeParticipant = participants?.every((p) => p.label?.id === "influencer" || p.label?.id === "employee" || p.label?.id === "giveaway");

  useEffect(() => {
    if (isCreateNewFromDetail) {
      handleSelectTrip(
        {
          id: tripId,
          title: tripTitle,
        },
        tripDate,
      );
    }
  }, [isCreateNewFromDetail]);

  // Handle file selection
  const handleFileSelect = (index: number, e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    setSelectedFiles((prev) => {
      const updated = [...prev];
      const current = updated[index] ?? { file: null, note: "" };
      updated[index] = { ...current, file };
      setValue("paymentProof", updated.some((item) => item.file) || paymentProofs.length > 0 ? "exists" : "", { shouldValidate: true });

      return updated;
    });

    clearErrors("paymentProof");
  };

  const handleSelectedFileNoteChange = (index: number, note: string) => {
    setSelectedFiles((prev) => {
      const updated = [...prev];
      const current = updated[index] ?? { file: null, note: "" };
      updated[index] = { ...current, note };
      return updated;
    });
  };

  const handleUploadedNoteChange = (index: number, note: string) => {
    setPaymentProofs((prev) => prev.map((item, i) => (i === index ? { ...item, note } : item)));
  };

  const handleRemoveSelectedFile = (index: number) => {
    setSelectedFiles((prev) => {
      const updated = prev.filter((_, i) => i !== index);
      setValue("paymentProof", paymentProofs.length > 0 || updated.some((item) => item.file) ? "exists" : "", { shouldValidate: true });
      return updated;
    });
  };

  // Add new empty file slot
  const addPaymentProof = () => {
    setSelectedFiles((prev) => [...prev, { file: null, note: "" }]);
  };

  const handleCloseDuplicateModal = () => {
    setIsDuplicateNameModal(false);
    // Scroll to the first duplicate participant
    if (duplicateNames.length > 0 && duplicateNames[0].indices.length > 0) {
      const firstDuplicateIndex = duplicateNames[0].indices[0];
      const targetElement = participantRefs.current[firstDuplicateIndex];
      if (targetElement) {
        targetElement.scrollIntoView({ behavior: "smooth", block: "center" });
        // Optional: Add a brief highlight effect
        targetElement.style.transition = "background-color 0.5s ease";
        targetElement.style.backgroundColor = "#FEF3C7"; // Light yellow highlight
        setTimeout(() => {
          targetElement.style.backgroundColor = "";
        }, 2000);
      }
    }
  };

  const onSubmit = async () => {
    setIsSubmitting(true);

    try {
      // Check for duplicate names and collect details
      const nameMap = new Map<string, number[]>();
      participants.forEach((participant, index) => {
        const normalizedName = participant.name?.toLowerCase().trim();
        if (normalizedName) {
          if (!nameMap.has(normalizedName)) {
            nameMap.set(normalizedName, []);
          }
          nameMap.get(normalizedName)!.push(index);
        }
      });

      // Find duplicates
      const duplicates: { name: string; indices: number[] }[] = [];
      nameMap.forEach((indices, name) => {
        if (indices.length > 1) {
          // Find the original case name from the first occurrence
          const originalName = participants[indices[0]].name;
          duplicates.push({ name: originalName, indices });
        }
      });

      if (duplicates.length > 0) {
        setDuplicateNames(duplicates);
        setIsDuplicateNameModal(true);
        return;
      }

      const newUploadedProofs: PaymentProof[] = [];

      // Upload new files only
      for (const fileState of selectedFiles) {
        if (!fileState?.file) continue;

        const formData = new FormData();
        formData.append("file", fileState.file);

        const uploadRes = await fetch(`${API_URL}/upload`, {
          method: "POST",
          body: formData,
        });
        const uploadData = await uploadRes.json();

        newUploadedProofs.push({
          url: uploadData.url,
          note: fileState.note,
        });
      }

      // Merge old paymentProofs (already in state) with newly uploaded URLs
      const mergedPaymentProofs = [...paymentProofs, ...newUploadedProofs];

      const payload = {
        tripDateId: dateId,
        slots: participants.length,
        // isPicGoing: false,
        sourceId: Number(selectedSource?.id),
        participants: participants?.map((p, index) => {
          const { label, meetingPoint, ...rest } = p;
          const normalizedKtp = !p.noKtp || p.noKtp.trim() === "" ? `EMPTY-${Date.now()}-${index}` : p.noKtp.trim();
          return {
            ...rest,
            noKtp: normalizedKtp,
            gender: p.gender.id,
            dateOfBirth: p.dateOfBirth ? dayjs(p.dateOfBirth).format("YYYY-MM-DD") : "",
            label: label.id,
          };
        }),
        meetingPoint: participants?.map((p) => {
          return p.meetingPoint.id;
        }),
        additional_order: additionals
          ?.filter((a) => (a?.quantity ?? 0) > 0)
          ?.map((a) => {
            return {
              additionalId: a.additionalId,
              quantity: a.quantity,
            };
          }),
        paymentProof: mergedPaymentProofs,
        adminPaymentStatus,
        orderDate,
      };
      const res = await fetch(`${API_URL}/bookings/${selectedTrip?.id}`, {
        method: "POST",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
        body: JSON.stringify(payload),
      });
      const data = await res.json();

      if (res.status === 200) {
        toast.success("Berhasil membuat data keberangkatan", {
          position: "top-center",
        });
        setTimeout(() => {
          navigate(`/departure/${data?.tripDateId}`);
        }, 1000);
      } else {
        toast.error(`Gagal membuat data keberangkatan: ${data.error}`, {
          position: "top-center",
        });
      }
    } catch (err) {
      console.error("Failed to booking trip:", err);
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleDeleteUploadedProof = (index: number) => {
    setPaymentProofs((prev) => {
      const updated = prev.filter((_, i) => i !== index);
      setValue("paymentProof", updated.length > 0 || selectedFiles.some((item) => item.file) ? "exists" : "", { shouldValidate: true });
      return updated;
    });
  };

  const handleDateSelect = (selected: Date | undefined) => {
    if (!selected) {
      setDate(null);
      setDateId(null);
      return;
    }
    const selectedId = selectedTrip?.availableDates?.find((d) => dayjs(d.date).isSame(selected, "day"))?.id ?? null;

    const status = selectedTrip?.availableDates?.find((d) => dayjs(d.date).isSame(selected, "day"))?.status;

    if (status !== "pending") {
      setWarningDate(selected);
      setIsDateWarning(true);
      return;
    }
    setWarningDate(null);
    setIsDateWarning(false);
    setDateId(selectedId);
    setDate(selected);
    clearErrors("dateTrip");
    unregister("dateTrip");
  };

  const handleOrderDateSelect = (selected: Date | undefined) => {
    if (!selected) {
      setOrderDate(null);
      return;
    }
    setOrderDate(selected);

    clearErrors("dateTrip");
    unregister("dateTrip");
  };

  const addParticipant = () => {
    setParticipants([
      ...participants,
      {
        name: "",
        label: {} as any,
        phone: "",
        gender: {} as any,
        dateOfBirth: null,
        noKtp: "",
        meetingPoint: {} as any,
      },
    ]);
  };

  const addAditional = () => {
    setAdditionals([
      ...additionals,
      {
        additionalId: null,
        quantity: null,
        unit: null,
      },
    ]);
  };

  const updateParticipant = (index: number, field: string, value: any) => {
    const updated = [...participants] as any;
    updated[index][field] = value;
    setParticipants(updated);
  };

  const removeParticipant = (index: number) => {
    const updated = participants.filter((_, i) => i !== index);
    if (participants?.length > 1) {
      setParticipants(updated);
    }
  };

  const removeAdditional = (index: number) => {
    const updated = additionals.filter((_, i) => i !== index);
    if (additionals?.length > 1) {
      setAdditionals(updated);
    }
  };

  const handleSelectAdditional = (item: any, index: number) => {
    const updated = additionals?.map((a, aIdx) => {
      if (aIdx === index) {
        return {
          ...a,
          additionalId: item.id,
          name: item.name,
          unit: item.unit,
        };
      }
      return a;
    });
    setAdditionals(updated);
  };

  const handleQuantityChange = (index: number, value: number, mode: string, isRequired?: boolean) => {
    if (isRequired && mode === "decrease" && value < 1) {
      return;
    }

    setAdditionals((prev) => prev.map((a, i) => (i === index ? { ...a, quantity: Math.max(0, value) } : a)));
  };

  const handleChangeDestination = (e: React.ChangeEvent<HTMLInputElement>) => {
    const value = e.target.value;
    setDestinationInputTerm(value);

    if (value === "") {
      setSelected(null);
      setSelectedDestination({});
      setLastValidSelectedDestination({});

      setError("destination", {
        type: "manual",
        message: "Destinasi harus diisi",
      });
    } else {
      clearErrors("destination");
    }
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      if (destinationInputTerm.trim() && destinationInputTerm !== selectedDestination.title) {
        fetch(`${API_URL}/trips?q=${destinationInputTerm}`)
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

  const handleSelectTrip = async (trip: any, dateParam?: string) => {
    setDestinationInputTerm(trip.title);
    await fetch(`${API_URL}/trips/${trip.id}?source=cms`)
      .then((res) => res.json())
      .then((data) => {
        const parsedDates = data?.availableDates?.map((d: any) => new Date(d.date));
        setEnabledDates(parsedDates);
        setSelectedTrip(data);
        setSelectedDestination(data);
        setLastValidSelectedDestination(data);
        setValue("destination", data);
        const tripAdditional = data?.additionals?.map((ad: any) => {
          const targettedAdditional = data?.destinations[0]?.additionals?.find((d: any) => d.id === ad?.additionalId);

          return {
            additionalId: targettedAdditional?.id,
            quantity: ad?.isRequired ? 1 : null,
            unit: targettedAdditional?.unit,
          };
        });
        setAdditionals(tripAdditional);

        if (dateParam && dateParam !== "") {
          setIsCreateFromDetail(true);
        }
        // clearErrors("destination")
      })
      .catch((err) => console.error(err));
  };

  useEffect(() => {
    if (isCreateFromDetail && isCreateNewFromDetail) {
      handleDateSelect(new Date(tripDate));
    }
  }, [isCreateFromDetail, isCreateNewFromDetail]);

  const handleBlur = () => {
    setTimeout(() => {
      if (isSelectedDestination) {
        setIsSelectedDestination(false);
        return;
      }
      if (destinationInputTerm.trim() === "") {
        setDestinationInputTerm("");
        setSelected(null);
        // setSelectedDestination({})
        setLastValidSelectedDestination({});
        setIsFocusDestination(false);
        return;
      }

      const isMatchingSelected = destinationInputTerm === selectedDestination.title;

      if (isMatchingSelected) {
        setIsFocusDestination(false);
        return;
      }

      const isInputValid = results.some((destination) => destination.title === destinationInputTerm);

      if (!isInputValid && lastValidSelectedDestination.title) {
        setDestinationInputTerm(lastValidSelectedDestination.title);
        setSelected(lastValidSelectedDestination);
        // setSelectedDestination(lastValidSelectedDestination);
      } else if (!isInputValid) {
        setDestinationInputTerm("");
        setSelected(null);
        // setSelectedDestination({});
        setLastValidSelectedDestination({});
      }

      setIsFocusDestination(false);
    }, 0);
  };

  return (
    <>
      <DuplicateNameModal isOpen={isDuplicateNameModal} duplicates={duplicateNames} handleCloseModal={handleCloseDuplicateModal} />
      <PageBreadcrumb pageTitle="Buat Keberangkatan" showTitle={false} />
      <div className="bg-white p-4 md:p-6 rounded-lg">
        <PageTitle hasBack pageTitle="Buat Keberangkatan" />

        <div className="mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Detail Trip</h2>
          </div>

          <div className="flex flex-col lg:flex-row items-start lg:items-center gap-4 lg:gap-8 mt-4">
            <div className="flex flex-col gap-2 w-full lg:w-1/2">
              <label htmlFor="destination" className="text-sm sm:text-base after:content-['*'] after:text-red-500">
                Destinasi Trip
              </label>
              {/* Input hidden for validation */}
              <input
                type="hidden"
                value={selected || null}
                {...register("destination", {
                  required: "Destinatiasi harus diisi",
                })}
              />
              <Combobox value={selected} onChange={setSelected}>
                <div className="relative">
                  {/* Input */}
                  <div className="relative w-full cursor-default rounded-lg border border-gray-200 bg-gray-50 text-left focus:outline-none">
                    <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400" size={20} />
                    <Combobox.Input id="destination" className={`w-full bg-transparent p-2 sm:p-[10px] pl-9 sm:pl-10 pr-3 text-sm sm:text-base leading-5 text-gray-900 focus:ring-0 focus:outline-none ${errors.destination ? "rounded-lg border-1 border-red-500" : "border-none"}`} displayValue={(item: any) => item?.title ?? ""} onChange={handleChangeDestination} placeholder="Pilih Destinasi Trip" autoComplete="off" onFocus={() => setIsFocusDestination(true)} onBlur={handleBlur} value={destinationInputTerm} />

                    {/* IF destination not found */}
                    {destinationInputFinal?.length > 0 && results.length === 0 && isFocusDestination && destinationInputTerm !== selectedDestination.title && (
                      <div className="absolute w-full z-10 -bottom-13 bg-white rounded-lg px-2 py-3 ring-1 ring-slate-300">
                        <h1 className="italic text-slate-500 text-xs sm:text-sm">Paket trip tidak ditemukan, mohon hubungi tim marketing untuk pembuatan paket trip yang dimaksud.</h1>
                      </div>
                    )}
                  </div>
                  {/* validation input required */}
                  {errors.destination && <span className="absolute z-10 -bottom-6 ml-1 text-xs sm:text-sm text-red-500">{errors.destination.message as string}</span>}

                  {/* Options Dropdown */}
                  {results.length > 0 && (
                    <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm sm:text-base shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                      {results.map((item, idx) => (
                        <Combobox.Option onClick={() => handleSelectTrip(item)} onPointerDown={() => setIsSelectedDestination(true)} key={idx} value={item} className={({ active }) => `relative cursor-pointer select-none py-2 pl-8 sm:pl-10 pr-4 text-sm sm:text-base ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                          {({ selected, active }) => (
                            <>
                              <span className={`block truncate ${selected ? "font-medium" : "font-normal"}`}>{item.title}</span>
                              {selected ? <span className={`absolute inset-y-0 left-0 flex items-center pl-3 ${active ? "text-gray-900" : "text-gray-600"}`}></span> : null}
                            </>
                          )}
                        </Combobox.Option>
                      ))}
                    </Combobox.Options>
                  )}
                </div>
              </Combobox>
            </div>

            <div className="relative flex flex-col gap-2 w-full lg:w-auto">
              <label htmlFor="trip_date" className="text-sm sm:text-base after:content-['*'] after:text-red-500">
                Tanggal Trip
              </label>

              {/* Input hidden for validation */}
              <input
                type="hidden"
                value={date ? dayjs(date).format("YYYY-MM-DD") : ""}
                {...register("dateTrip", {
                  required: "Tanggal harus diisi",
                })}
              />

              <Popover>
                <PopoverTrigger asChild>
                  <div className={`bg-gray-50 w-full sm:w-[280px] flex items-center gap-2 rounded-[8px] p-2 sm:p-[10px] text-xs sm:text-[14px] border ${errors.dateTrip ? "border-red-500" : "border-gray-200"}`}>
                    <CalendarIcon className="text-gray-200 w-4 h-4 sm:w-5 sm:h-5" />
                    {date ? `${dayjs(date).format("DD/MM/YYYY")}` : <span className="text-[#9A9A9A]">dd/mm/yyyy</span>}
                  </div>
                </PopoverTrigger>
                <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50">
                  <DayPicker mode="single" captionLayout="dropdown" selected={date ?? undefined} onSelect={handleDateSelect} weekStartsOn={1} fromYear={2025} toYear={2030} disabled={[{ before: new Date() }, (day) => !enabledDates.some((enabled) => enabled.toDateString() === day.toDateString())]} />
                </PopoverContent>
              </Popover>

              {errors.dateTrip && <span className="absolute -bottom-6 text-red-500 text-xs sm:text-sm">{errors.dateTrip.message as string}</span>}
            </div>
          </div>
        </div>

        <div className="mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Detail Peserta</h2>
          </div>

          <div className="relative mt-4 w-full sm:w-72">
            <Select
              value={selectedSource}
              name="source"
              control={control}
              label="Channel Pembelian"
              placeholder="Pilih channel penjualan"
              options={sourceOptions}
              onChangeExtra={(val) => setSelectedSource(val)}
              required
              rules={{
                required: "Channel pembelian harus diisi",
              }}
            />
          </div>

          <div className="mt-4 flex flex-col gap-8 sm:gap-10">
            {participants?.map((participant, index) => {
              return (
                <div
                  key={index}
                  ref={(el) => {
                    participantRefs.current[index] = el;
                  }}
                  className="transition-colors duration-500"
                >
                  <div className="flex justify-between items-center">
                    <h3 className="font-bold text-base sm:text-xl mb-2">Peserta {index + 1}</h3>
                    <div onClick={() => removeParticipant(index)} className={`bg-[#FFE2E2] p-2 rounded-lg ${participants?.length > 1 ? "cursor-pointer" : "cursor-not-allowed opacity-50"}`}>
                      <Trash color="#FF3D00" size={18} className="sm:w-5 sm:h-5" />
                    </div>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 lg:gap-8 mt-4">
                    {/* Nama Lengkap */}
                    <TextInput name={`name_${index}`} control={control} label="Nama Peserta" placeholder="Masukkan nama peserta" onChangeExtra={(val) => updateParticipant(index, "name", val)} value={participant.name} required rules={{ required: "Nama perserta harus diisi" }} />

                    {/* Jenis Kelamin */}
                    <Select
                      value={participant?.gender}
                      name={`gender_${index}`}
                      control={control}
                      label="Jenis Kelamin"
                      placeholder="Pilih salah satu"
                      options={genderOptions}
                      onChangeExtra={(val) => updateParticipant(index, "gender", val)}
                      required
                      rules={{
                        required: "Jenis kelamin harus diisi",
                      }}
                    />

                    {/* KTP */}
                    <TextInput name={`noKtp_${index}`} control={control} label="No KTP/Passport/KIA" placeholder="Masukkan nomor KTP/Passport/KIA" onChangeExtra={(val) => updateParticipant(index, "noKtp", val)} value={participant.noKtp} />

                    {/* Tanggal Lahir */}
                    <div className="relative flex flex-col gap-1">
                      <label className="text-xs sm:text-[14px] font-medium">Tanggal Lahir</label>
                      <Popover>
                        <PopoverTrigger asChild>
                          <div className={`bg-gray-50 w-full sm:w-[280px] flex items-center gap-2 rounded-[8px] p-2 sm:p-[10px] text-xs sm:text-[14px] border ${errors?.participants?.[index]?.dateOfBirth ? "border-red-500" : "border-gray-200"}`}>
                            <CalendarIcon className="text-gray-200 w-4 h-4 sm:w-5 sm:h-5" />
                            {participant.dateOfBirth ? `${dayjs(participant.dateOfBirth).format("DD/MM/YYYY")}` : <span className="text-[#9A9A9A]">dd/mm/yyyy</span>}
                          </div>
                        </PopoverTrigger>
                        <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50">
                          <DayPicker
                            captionLayout="dropdown"
                            mode="single"
                            selected={participant.dateOfBirth ?? undefined}
                            onSelect={(val) => {
                              updateParticipant(index, "dateOfBirth", val);
                              setValue(`participants.${index}.dateOfBirth`, val, { shouldValidate: true });
                            }}
                            weekStartsOn={1}
                          />
                        </PopoverContent>

                        <input type="hidden" />
                      </Popover>

                      {/* Handling error required */}
                      {errors?.participants?.[index]?.dateOfBirth && <span className="text-xs sm:text-sm text-red-500 ml-1">{errors?.participants?.[index]?.dateOfBirth.message}</span>}
                    </div>

                    {/* Nomor HP */}
                    <TextInput type="number" name={`phone_${index}`} control={control} label="No HP" placeholder="Masukkan nomor HP" onChangeExtra={(val) => updateParticipant(index, "phone", val)} value={participant.phone} />

                    {/* Label */}
                    <Select
                      value={participant?.label}
                      name={`label_${index}`}
                      control={control}
                      label="Label sebagai"
                      placeholder="Pilih salah satu"
                      options={labelOptions}
                      onChangeExtra={(val) => updateParticipant(index, "label", val)}
                      required
                      rules={{
                        required: "Label harus diisi",
                      }}
                    />

                    {/* Meeting Point */}
                    <Select
                      value={participant?.meetingPoint}
                      name={`meetingPoint_${index}`}
                      control={control}
                      label="Meeting Point"
                      placeholder="Pilih salah satu"
                      options={
                        Object.keys(selectedTrip)?.length > 0
                          ? (selectedTrip?.destinations?.[0]?.destinationMeetingPoints?.map((m) => {
                              return {
                                id: String(m?.id),
                                label: `${m.time} ${m?.meetingPoint.location}`,
                              };
                            }) ?? [])
                          : []
                      }
                      onChangeExtra={(val) => updateParticipant(index, "meetingPoint", val)}
                    />
                  </div>

                  <div className="w-full border-b border-gray-200 pt-6 sm:pt-8" />

                  <div className="flex justify-end mt-4">
                    <button onClick={addParticipant} className="flex items-center gap-2 py-2 sm:py-3 px-3 sm:px-4 text-sm sm:text-base text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto justify-center">
                      <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4 sm:w-5 sm:h-5" />
                      Tambah Peserta
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        <div className="mt-6">
          <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Detail Harga & Item Tambahan</h2>
          <h3 className="mt-4 font-bold text-sm sm:text-base">Item Tambahan</h3>

          {/* Additionals */}
          {Object.keys(selectedTrip).length > 0 && (selectedTrip?.destinations?.[0]?.additionals ?? []).length > 0 && (
            <div className="mt-6 sm:mt-8 space-y-6 sm:space-y-8">
              {additionals?.map((additional, index) => {
                const selectedAdditional = (selectedTrip?.destinations?.[0]?.additionals ?? []).find((item) => item.id === additional.additionalId);
                const additionalPromoPrice = (selectedTrip?.destinations?.[0]?.additional_prices ?? []).find((a) => a.additionalId === additional.additionalId)?.promoPrice;
                const additionalPublishPrice = (selectedTrip?.destinations?.[0]?.additional_prices ?? []).find((a) => a.additionalId === additional.additionalId)?.price;
                const additionalPrice = additionalPromoPrice ?? additionalPublishPrice;
                const query = queries[index] ?? "";
                const filteredAdditionals = query === "" ? selectedTrip?.destinations?.[0]?.additionals || [] : (selectedTrip?.destinations?.[0]?.additionals ?? []).filter((item) => item.name.toLowerCase().includes(query.toLowerCase()));
                const isRequired = selectedTrip?.additionals?.find((d) => d.additionalId === additional?.additionalId)?.isRequired;

                return (
                  <div key={index} className="flex flex-col lg:flex-row lg:flex-wrap items-start justify-between gap-4 sm:gap-6 bg-white">
                    {/* Item Selector */}
                    <div className="w-full lg:flex-1 lg:min-w-[200px] flex flex-col gap-2">
                      <label className="text-xs sm:text-sm font-medium">
                        Item tambahan {index + 1} {isRequired ? <span className="bg-orange-500 px-2 py-1 text-white rounded-xl text-xs">Wajib</span> : null}
                      </label>
                      <Combobox value={selectedAdditional || null} onChange={(item) => handleSelectAdditional(item, index)}>
                        <div className="relative">
                          <div className="relative w-full cursor-default overflow-hidden rounded-lg border border-gray-200 bg-gray-50 text-left focus:outline-none">
                            <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400" size={18} />
                            <Combobox.Input className="focus:outline-none w-full border-none bg-transparent p-2 pl-9 sm:pl-10 pr-3 text-sm sm:text-base text-gray-900 focus:ring-0" displayValue={(item: any) => item?.name || ""} placeholder="Pilih Additional" onChange={(e) => handleQueryChange(index, e.target.value)} readOnly />
                          </div>

                          {query?.length > 0 && filteredAdditionals?.length === 0 ? (
                            <div className="cursor-default select-none py-2 px-4 text-xs sm:text-sm text-gray-500">Tidak ditemukan</div>
                          ) : (
                            query?.length > 0 && (
                              <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm sm:text-base shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                {filteredAdditionals?.map((item, idx) => (
                                  <Combobox.Option key={idx} value={item} className={({ active }) => `relative cursor-pointer select-none py-2 pl-8 sm:pl-10 pr-4 text-sm sm:text-base ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                    {({ selected }) => <span className={`block truncate ${selected ? "font-medium" : "font-normal"}`}>{item.name}</span>}
                                  </Combobox.Option>
                                ))}
                              </Combobox.Options>
                            )
                          )}
                        </div>
                      </Combobox>
                    </div>

                    {/* Harga */}
                    <div className="w-full sm:w-auto lg:flex-1 lg:min-w-[150px] flex flex-col gap-2">
                      <label className="text-xs sm:text-sm font-medium">Harga</label>
                      <div className="flex items-center">
                        <div className="flex items-center rounded-l-md bg-[#999999] text-white px-3 sm:px-4 py-2 text-sm sm:text-base">Rp</div>
                        <div className="w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-gray-50 border border-gray-200 text-sm sm:text-base">{additionalPrice?.toLocaleString("ID-id") ?? "-"}</div>
                      </div>
                    </div>

                    {/* Satuan */}
                    <div className="w-full sm:w-auto lg:flex-1 lg:min-w-[100px] flex flex-col gap-2">
                      <label className="text-xs sm:text-sm font-medium">Satuan</label>
                      <div className="min-w-16 w-full sm:w-fit text-center capitalize text-gray-500 flex items-center justify-center rounded-md px-3 sm:px-4 py-2 bg-gray-50 border border-gray-200 text-sm sm:text-base">{additional?.unit ?? "-"}</div>
                    </div>

                    {/* Jumlah Pesanan */}
                    <div className="w-full lg:flex-1 lg:min-w-[150px] flex flex-col gap-2">
                      <label className="text-xs sm:text-sm font-medium">Jumlah Pesanan</label>
                      <div className="flex justify-between items-center">
                        <div className="flex items-center gap-2">
                          <button onClick={() => handleQuantityChange(index, (additional.quantity ?? 0) - 1, "decrease", isRequired)} className="bg-brand-50 border px-3 sm:px-4 py-2 rounded-md border-brand-500 text-sm sm:text-base">
                            -
                          </button>
                          <input type="number" className="flex justify-center rounded-md px-2 sm:px-4 py-2 bg-gray-50 border border-gray-200 w-12 sm:w-16 text-center text-sm sm:text-base" defaultValue={0} value={additional.quantity ?? 0} onChange={(e) => handleQuantityChange(index, Number(e.target.value), "input", isRequired)} />
                          <button onClick={() => handleQuantityChange(index, (additional.quantity ?? 0) + 1, "increase", isRequired)} className="bg-brand-50 border px-3 sm:px-4 py-2 rounded-md border-brand-500 text-sm sm:text-base">
                            +
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          )}

          <div className="w-full border-b border-gray-200 pt-6 sm:pt-8" />

          <div className="flex flex-col lg:flex-row items-start lg:items-center gap-6 sm:gap-8 mt-6 sm:mt-8">
            <div className="relative flex flex-col gap-2 mt-4 w-full">
              <label className="text-xs sm:text-[14px] font-medium after:content-['*'] after:text-red-500">Upload bukti pembayaran</label>

              {/* Existing uploaded URLs */}
              {paymentProofs.map((proof, index) => (
                <div key={`uploaded-${index}`} className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2">
                  <div className="w-full sm:w-48 text-white flex items-center justify-center rounded-t-md sm:rounded-l-md sm:rounded-t-none bg-green-500 px-4 py-2 text-xs sm:text-sm">Terupload</div>
                  <div className="w-full text-gray-500 flex items-center rounded-none sm:rounded-r-md px-4 py-2 bg-gray-50 border border-gray-200 text-xs sm:text-sm overflow-hidden">
                    <a href={proof.url} target="_blank" rel="noreferrer" className="truncate">
                      {proof.url.split("/").pop()}
                    </a>
                  </div>
                  <input type="text" className="w-full sm:w-48 text-gray-700 rounded-md px-3 py-2 bg-white border border-gray-200 text-xs sm:text-sm" placeholder="Catatan" value={proof.note} onChange={(e) => handleUploadedNoteChange(index, e.target.value)} />
                  <button type="button" onClick={() => handleDeleteUploadedProof(index)} className="text-red-500 px-3 py-2 border border-red-500 rounded-md text-xs sm:text-sm whitespace-nowrap">
                    Hapus
                  </button>
                </div>
              ))}

              {/* Selected files (new uploads) */}
              {selectedFiles.map((fileState, index) => (
                <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2" key={`selected-${index}`}>
                  <label className="w-full sm:w-48 flex items-center justify-center rounded-t-md sm:rounded-l-md sm:rounded-t-none bg-brand-500 text-white px-4 py-2 cursor-pointer text-xs sm:text-sm">
                    Pilih File
                    <input type="file" className="hidden" onChange={(e) => handleFileSelect(index, e)} />
                  </label>
                  <div className="w-full text-gray-500 flex items-center rounded-none sm:rounded-r-md px-4 py-2 bg-gray-50 border border-gray-200 text-xs sm:text-sm truncate">{fileState?.file?.name || "Pilih file"}</div>
                  <input type="text" className="w-full sm:w-48 text-gray-700 rounded-md px-3 py-2 bg-white border border-gray-200 text-xs sm:text-sm" placeholder="Catatan" value={fileState.note} onChange={(e) => handleSelectedFileNoteChange(index, e.target.value)} />
                  <button type="button" onClick={() => handleRemoveSelectedFile(index)} className="text-red-500 px-3 py-2 border border-red-500 rounded-md text-xs sm:text-sm whitespace-nowrap">
                    Hapus
                  </button>
                </div>
              ))}

              {/* Add new file button */}
              <input
                type="hidden"
                {...register("paymentProof", {
                  required: {
                    message: "Bukti pembayaran harus diisi",
                    value: isFreeParticipant ? false : true,
                  },
                })}
                value={paymentProofs.length > 0 || selectedFiles.some((item) => item.file) ? "exists" : ""}
              />

              <button type="button" onClick={addPaymentProof} className="mt-2 py-2 w-full sm:w-56 px-4 bg-brand-500 text-white rounded-md text-sm sm:text-base">
                Tambah Payment Proof
              </button>

              {errors.paymentProof && <span className="text-red-500 ml-1 text-xs sm:text-sm">{errors.paymentProof.message as string}</span>}
            </div>
          </div>

          {/* Admin Payment Status */}
          <div className="mt-7 flex flex-col gap-1">
            <label className="text-xs sm:text-sm text-gray-600">Payment Status</label>
            <select value={adminPaymentStatus} onChange={(e) => setAdminPaymentStatus(e.target.value)} className="border border-gray-300 rounded-lg px-3 sm:px-4 py-2 w-full sm:w-auto text-sm sm:text-base">
              <option value="UNPAID">Belum Dibayar</option>
              <option value="PAID">Lunas</option>
              <option value="DP">DP</option>
              <option value="REFUND">Refund</option>
              <option value="CANCEL">Cancel</option>
            </select>
          </div>

          <div className="relative flex flex-col gap-2 mt-8 sm:mt-12">
            <label htmlFor="trip_date" className="text-sm sm:text-base">
              Tanggal Order Dibuat
            </label>

            {/* Input hidden for validation */}
            <input type="hidden" value={orderDate ? dayjs(orderDate).format("YYYY-MM-DD") : ""} {...register("orderDate")} />

            <Popover>
              <PopoverTrigger asChild>
                <div className={`bg-gray-50 w-full sm:w-[280px] flex items-center gap-2 rounded-[8px] p-2 sm:p-[10px] text-xs sm:text-[14px] border ${errors.dateTrip ? "border-red-500" : "border-gray-200"}`}>
                  <CalendarIcon className="text-gray-200 w-4 h-4 sm:w-5 sm:h-5" />
                  {orderDate ? `${dayjs(orderDate).format("DD/MM/YYYY")}` : <span className="text-[#9A9A9A]">dd/mm/yyyy</span>}
                </div>
              </PopoverTrigger>
              <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50">
                <DayPicker mode="single" captionLayout="dropdown" selected={orderDate ?? undefined} onSelect={handleOrderDateSelect} weekStartsOn={1} />
              </PopoverContent>
            </Popover>

            {errors.dateTrip && <span className="absolute -bottom-6 text-red-500 text-xs sm:text-sm">{errors.dateTrip.message as string}</span>}
          </div>
        </div>

        {/* Save button */}
        <div className="flex mt-6 w-full justify-end">
          <Button variant="primary" onClick={handleSubmit(onSubmit)} loading={isSubmitting} loadingText="Membuat..." className="w-full sm:w-auto text-sm sm:text-base">
            Buat Order
          </Button>
        </div>
      </div>
      <DateWarningModal isOpen={isDateWarning} handleCloseModal={() => setIsDateWarning(false)} warningDate={warningDate} />
    </>
  );
}
