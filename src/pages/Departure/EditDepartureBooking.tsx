import { FieldErrorsImpl, useForm } from "react-hook-form";
import { Popover, PopoverContent, PopoverTrigger } from "@radix-ui/react-popover";
import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageTitle from "../../components/common/PageTitle";
import { CalendarIcon, Save, Search, Trash } from "lucide-react";
import { useEffect, useState } from "react";
import dayjs from "dayjs";
import { DayPicker } from "react-day-picker";
import "react-day-picker/dist/style.css";
import { TextInput } from "../../components/form-input/text-input";
import { Select } from "../../components/form-input/dropdown";
import { Combobox } from "@headlessui/react";
import { useNavigate, useParams } from "react-router";
import toast from "react-hot-toast";
import { useBookingById } from "../../services/bookings/use-booking-detail";
import Button from "../../components/ui/button/Button";
import * as Tooltip from "@radix-ui/react-tooltip";
import { TripDetail } from "../Trip/type";
import { useQueryClient } from "@tanstack/react-query";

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

interface SelectProps {
  id: string;
  label: string;
}

interface AdditionalState {
  additionalId: number | null;
  quantity: number | null;
  unit?: number | null;
  added: boolean;
}

interface PaymentProof {
  url: string;
  note: string;
}

interface SelectedFileState {
  file: File | null;
  note: string;
}

interface ParticipantState {
  label: SelectProps | null;
  name: string;
  gender: SelectProps | null;
  phone: string;
  noKtp: string;
  dateOfBirth: Date | null;
  added?: boolean;
  meetingPoint?: SelectProps | null;
  email?: string;
}

export default function EditDepartureBooking() {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { id, bookingId } = useParams();
  const { data: bookingData, isSuccess } = useBookingById(String(bookingId));
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [orderDate, setOrderDate] = useState<Date | null>(null);
  const [adminPaymentStatus, setAdminPaymentStatus] = useState<string | null>(null);

  const [dateId, setDateId] = useState<Date | number | null>(null);
  const [selectedSource, setSelectedSource] = useState<SelectProps>();
  const [selectedTrip, setSelectedTrip] = useState<Partial<TripDetail>>({});
  const [selectedFiles, setSelectedFiles] = useState<SelectedFileState[]>([]);
  const [paymentProofs, setPaymentProofs] = useState<PaymentProof[]>([]);

  const [additionals, setAdditionals] = useState<AdditionalState[]>([
    {
      additionalId: null,
      quantity: null,
      added: false,
    },
  ]);
  const [participants, setParticipants] = useState<ParticipantState[]>([
    {
      name: "",
      label: null,
      phone: "",
      gender: null,
      dateOfBirth: null,
      noKtp: "",
      meetingPoint: null,
      added: false,
      email: "",
    },
  ]);

  const [queries, setQueries] = useState<string[]>([]);

  const isFull = bookingData?.tripDate?.status === "full";
  const isApp = bookingData?.source?.name === "Aplikasi";
  const isFreeParticipant = participants?.every((p) => p.label?.id === "influencer" || p.label?.id === "employee" || p.label?.id === "giveaway");

  useEffect(() => {
    if (isSuccess && bookingData) {
      const fetchedData = bookingData?.bookingParticipants?.map((p: any, index) => {
        setValue(`name_${index}`, p.participant.name);
        setValue(`noKtp_${index}`, p.participant.noKtp);
        setValue(`phone_${index}`, p.participant.phone);
        setValue(`gender_${index}`, genderOptions.find((g) => g.id === p.participant.gender) || null);
        setValue(`label_${index}`, labelOptions.find((l) => l.id === p?.label) || null);
        setValue(`participants.${index}.dateOfBirth`, new Date(p.participant.dateOfBirth));

        return {
          name: p?.participant?.name,
          gender: genderOptions?.find((g) => g.id === p?.participant?.gender) || null,
          label: labelOptions?.find((l) => l.id === p?.label) || null,
          noKtp: p?.participant?.noKtp?.startsWith("EMPTY-") ? "" : p?.participant?.noKtp,
          dateOfBirth: p?.participant?.dateOfBirth === null ? null : new Date(p?.participant?.dateOfBirth),
          phone: p?.participant?.phone,
          added: false,
          email: p?.participant?.email,
        };
      });
      setParticipants(fetchedData);
      // setAdditionals(bookingData?.additional_order);
      setSelectedSource({
        id: String(bookingData?.source?.id),
        label: bookingData?.source?.name,
      });
      setDateId(bookingData?.tripDateId);
      if (bookingData?.orderDate) {
        setOrderDate(bookingData?.orderDate);
      }

      // Fetch and set the selected trip details
      if (bookingData?.trip?.id) {
        handleSelectTrip({ id: bookingData.trip.id }, true);
      }

      if (bookingData?.adminPaymentStatus) {
        setAdminPaymentStatus(bookingData.adminPaymentStatus as string);
      }
    }
  }, [isSuccess, bookingId]);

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
    control,
    clearErrors,
    unregister,
  } = useForm<any>({
    mode: "onChange",
  });
  // Handle file selection
  const handleFileSelect = (index: number, e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    setSelectedFiles((prev) => {
      const updated = [...prev];
      const current = updated[index] ?? { file: null, note: "" };
      updated[index] = { ...current, file };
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

  useEffect(() => {
    if (bookingData) {
      const mappedProofs: PaymentProof[] = (bookingData.paymentProof || []).map((item: any) => (typeof item === "string" ? { url: item, note: "" } : { url: item.url, note: item.note || "" }));
      setPaymentProofs(mappedProofs); // existing URLs with optional notes
      setSelectedFiles([]); // new files start empty
    }
  }, [bookingData]);

  // Add new empty file slot
  const addPaymentProof = () => {
    setSelectedFiles((prev) => [...prev, { file: null, note: "" }]);
  };

  const onSubmit = async () => {
    setIsSubmitting(true);

    try {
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

      // Booking payload
      const payload = {
        tripDateId: dateId,
        slots: participants.length,
        sourceId: Number(selectedSource?.id),
        orderDate,
        participants: participants?.map((p, index) => {
          const { meetingPoint, email, ...rest } = p;

          const normalizedKtp = !p.noKtp || p.noKtp.trim() === "" ? `EMPTY-${Date.now()}-${index}` : p.noKtp.trim();
          return {
            ...rest,
            noKtp: normalizedKtp,
            gender: p.gender?.id,
            dateOfBirth: p.dateOfBirth ? dayjs(p.dateOfBirth).format("YYYY-MM-DD") : "",
            label: p.label?.id,
          };
        }),
        meetingPoint: participants.map((p) => Number(p.meetingPoint?.id)),
        additional_order: additionals
          ?.filter((a) => (a?.quantity ?? 0) > 0)
          .map((a) => ({
            additionalId: a.additionalId,
            quantity: a.quantity,
          })),
        paymentProof: mergedPaymentProofs,
        adminPaymentStatus,
      };

      const res = await fetch(`${API_URL}/bookings/${bookingId}`, {
        method: "PUT",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
        body: JSON.stringify(payload),
      });

      if (res.ok) {
        queryClient.invalidateQueries({
          queryKey: ["booking-items", bookingId],
        });
        toast.success("Berhasil menyimpan booking", { position: "top-center" });
        setTimeout(() => navigate(`/departure/${id}`), 1000);
      } else {
        toast.error("Gagal menyimpan booking", { position: "top-center" });
      }
      setIsSubmitting(false);
    } catch (err) {
      setIsSubmitting(false);
      console.error("Failed to booking trip:", err);
    }
  };

  const addParticipant = () => {
    if (isFull && isApp) {
      return;
    }

    const newParticipant = {
      name: "",
      label: null,
      phone: "",
      gender: null,
      dateOfBirth: null,
      noKtp: "",
      meetingPoint: null,
      added: true,
      email: "",
    };

    setParticipants([...participants, newParticipant]);
  };

  const addAditional = () => {
    if (isFull || isApp) return;

    setAdditionals([
      ...additionals,
      {
        additionalId: null,
        quantity: null,
        added: true,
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

  const handleSelectTrip = async (trip: any, isEdit?: boolean) => {
    await fetch(`${API_URL}/trips/${trip.id}`)
      .then((res) => res.json())
      .then((data) => {
        setSelectedTrip(data);
        if (isEdit) {
          const updatedParticipants =
            bookingData?.bookingParticipants?.map((p: any, pIndex: number) => {
              const matchedMeetingPoint = bookingData?.meetingPointParticipants[pIndex]?.destinationMeetingPoint;

              // SET VALUE for validation
              if (matchedMeetingPoint) {
                setValue(
                  `meetingPoint_${pIndex}`,
                  {
                    id: String(matchedMeetingPoint.id),
                    label: `${matchedMeetingPoint.time} ${matchedMeetingPoint.meetingPoint?.location}`,
                  },
                  { shouldValidate: true },
                );
              } else {
                setValue(`meetingPoint_${pIndex}`, null);
              }
              return {
                name: p?.participant?.name,
                label: labelOptions?.find((l) => l.id === p?.label) || null,
                gender: genderOptions?.find((g) => g.id === p.participant?.gender) || null,
                noKtp: p?.participant?.noKtp?.startsWith("EMPTY-") ? "" : p?.participant?.noKtp,
                dateOfBirth: p?.participant?.dateOfBirth === null ? null : new Date(p?.participant?.dateOfBirth),
                phone: p?.participant?.phone,
                email: p?.participant?.email,
                meetingPoint: matchedMeetingPoint
                  ? {
                      id: matchedMeetingPoint.id.toString(),
                      label: `${matchedMeetingPoint.time} ${matchedMeetingPoint.meetingPoint?.location}`,
                    }
                  : null,
              };
            }) || [];
          setParticipants(updatedParticipants);

          const tripAdditional = data?.additionals?.map((ad: any) => {
            const targettedAdditional = data?.destinations[0]?.additionals?.find((d: any) => d.id === ad?.additionalId);

            const additionalQuantity = bookingData?.additional_order?.find((bookingAdditional) => bookingAdditional?.additionalId === ad?.additionalId);

            return {
              additionalId: targettedAdditional?.id,
              quantity: additionalQuantity?.quantity,
              unit: targettedAdditional?.unit,
            };
          });
          setAdditionals(tripAdditional);
        }
      })
      .catch((err) => console.error(err));
  };

  const handleDeleteUploadedProof = (index: number) => {
    setPaymentProofs((prev) => {
      const updated = prev.filter((_, i) => i !== index);
      setValue("paymentProof", updated.length > 0 || selectedFiles.some((item) => item.file) ? "exists" : "", { shouldValidate: true });
      return updated;
    });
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

  const handleQuantityChange = (
    index: number,
    value: number,

    mode: string,
    isRequired?: boolean,
  ) => {
    if (isRequired && mode === "decrease" && value < 1) {
      return;
    }

    setAdditionals((prev) => prev.map((a, i) => (i === index ? { ...a, quantity: Math.max(0, value) } : a)));
  };

  useEffect(() => {
    register("paymentProof", {
      required: {
        message: "Bukti pembayaran harus diisi",
        value: isFreeParticipant || isApp ? false : true,
      },
    });
  }, [register]);

  useEffect(() => {
    const totalProofs = paymentProofs.length + selectedFiles.filter((item) => item.file).length;

    setValue("paymentProof", totalProofs > 0 ? "exists" : "", {
      shouldValidate: true,
    });
  }, [selectedFiles, paymentProofs, setValue]);

  const handleOrderDateSelect = (selected: Date | undefined) => {
    if (!selected) {
      setOrderDate(null);
      return;
    }
    setOrderDate(selected);

    clearErrors("dateTrip");
    unregister("dateTrip");
  };

  return (
    <>
      <PageBreadcrumb pageTitle="Edit Detail Peserta" showTitle={false} />
      <div className="bg-white p-3 sm:p-4 rounded-lg">
        <PageTitle hasBack backUrl={`/departure/${id}`} pageTitle="Edit Detail Peserta" />

        <div className="mt-4 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Detail Peserta</h2>
          </div>

          <div className="mt-4 flex flex-col gap-6 sm:gap-10">
            {participants?.map((participant, index) => {
              const pErr = errors.participants as FieldErrorsImpl<any>[] | undefined;

              return (
                <div key={index} className="space-y-4">
                  <div className="flex justify-between items-center">
                    <h3 className="font-bold text-lg sm:text-xl mb-2">Peserta {index + 1}</h3>

                    {participant.added && (
                      <div onClick={() => removeParticipant(index)} className="bg-[#FFE2E2] p-2 rounded-lg cursor-pointer hover:bg-[#FFC2C2] transition-colors">
                        <Trash color="#FF3D00" />
                      </div>
                    )}
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 lg:gap-8">
                    {/* Nama Lengkap */}
                    <div className="w-full">
                      <TextInput
                        name={`name_${index}`}
                        control={control}
                        label="Nama Peserta"
                        placeholder="Masukkan nama peserta"
                        onChangeExtra={(val) => updateParticipant(index, "name", val)}
                        value={participant.name}
                        disabled={isFull && isApp}
                        rules={{
                          required: "Nama peserta harus diisi",
                        }}
                      />
                    </div>

                    {/* Jenis Kelamin */}
                    <div className="w-full">
                      <Select
                        value={participant?.gender}
                        name={`gender_${index}`}
                        control={control}
                        label="Jenis Kelamin"
                        placeholder="Pilih salah satu"
                        options={genderOptions}
                        onChangeExtra={(val) => updateParticipant(index, "gender", val)}
                        disabled={isFull && isApp}
                        rules={{
                          required: "Jenis kelamin harus diisi",
                        }}
                      />
                    </div>

                    {/* KTP */}
                    <div className="w-full">
                      <TextInput name={`noKtp_${index}`} control={control} label="No KTP/Passport/KIA" placeholder="Masukkan nomor" onChangeExtra={(val) => updateParticipant(index, "noKtp", val)} value={participant.noKtp} disabled={isFull && isApp}  />
                    </div>

                    {/* Tanggal Lahir */}
                    <div className="flex flex-col gap-1 w-full">
                      <input type="hidden" />
                      <label className="text-[14px] font-medium">Tanggal Lahir</label>
                      <Popover>
                        <PopoverTrigger asChild>
                          <div className={`bg-gray-50 w-full flex items-center gap-2 rounded-[8px] p-[10px] text-[14px] border cursor-pointer ${pErr?.[index]?.dateOfBirth ? "border-red-500" : "border-gray-200"}`}>
                            <CalendarIcon className="text-gray-200 flex-shrink-0" />
                            <span className="truncate">{participant.dateOfBirth ? `${dayjs(participant.dateOfBirth).format("DD/MM/YYYY")}` : <span className="text-[#9A9A9A]">dd/mm/yyyy</span>}</span>
                          </div>
                        </PopoverTrigger>
                        <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50 w-[280px] sm:w-auto">
                          <DayPicker
                            captionLayout="dropdown"
                            mode="single"
                            selected={participant.dateOfBirth ?? undefined}
                            onSelect={(val) => {
                              updateParticipant(index, "dateOfBirth", val);
                              setValue(`participants.${index}.dateOfBirth`, val, {
                                shouldValidate: true,
                              });
                              clearErrors(`participants.${index}.dateOfBirth`);
                            }}
                            weekStartsOn={1}
                            disabled={isFull && isApp}
                            className="w-full"
                          />
                        </PopoverContent>
                      </Popover>

                      {pErr?.[index]?.dateOfBirth && <span className="text-sm text-red-500 ml-1">{pErr?.[index]?.dateOfBirth.message as string}</span>}
                    </div>

                    {/* Nomor HP */}
                    <div className="w-full">
                      <TextInput type="number" name={`phone_${index}`} control={control} label="No HP" placeholder="Masukkan nomor HP" onChangeExtra={(val) => updateParticipant(index, "phone", val)} value={participant.phone} disabled={isFull && isApp}  />
                    </div>

                    {/* Label */}
                    <div className="w-full">
                      <Select
                        value={participant?.label}
                        name={`label_${index}`}
                        control={control}
                        label="Label sebagai"
                        placeholder="Pilih salah satu"
                        options={labelOptions}
                        onChangeExtra={(val) => {
                          updateParticipant(index, "label", val);
                        }}
                        disabled={isFull && isApp}
                        rules={{
                          required: "Label harus diisi",
                        }}
                      />
                    </div>

                    {/* Meeting Point */}
                    <div className="w-full">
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
                                  id: String(m.id),
                                  label: `${m.time} ${m?.meetingPoint.location}`,
                                };
                              }) ?? [])
                            : []
                        }
                        onChangeExtra={(val) => updateParticipant(index, "meetingPoint", val)}
                        disabled={isFull && isApp}
                      />
                    </div>

                    {/* Email */}
                    <div className="w-full sm:col-span-2 lg:col-span-1">
                      <TextInput name={`email_${index}`} control={control} readOnly label="Email Peserta" placeholder="Masukkan email peserta" onChangeExtra={(val) => updateParticipant(index, "email", val)} value={participant.email} disabled={true}  />
                    </div>
                  </div>

                  <div className="w-full border-b border-gray-200 pt-6 sm:pt-8" />
                </div>
              );
            })}

            {/* Tombol Tambah Peserta */}
            <div className="flex justify-center sm:justify-end mt-4">
              <Tooltip.Provider delayDuration={200}>
                <Tooltip.Root>
                  <Tooltip.Trigger asChild>
                    <Button onClick={addParticipant} variant="outline-blue" className={`w-full sm:w-56 ${isFull && isApp ? "opacity-60" : ""}`} disabled={isFull && isApp} startIcon={<img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />}>
                      Tambah Peserta
                    </Button>
                  </Tooltip.Trigger>
                </Tooltip.Root>
              </Tooltip.Provider>
            </div>
          </div>
        </div>

        {/* Detail Harga & Item Tambahan */}
        <div className="mt-6 sm:mt-8">
          <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Detail Harga & Item Tambahan</h2>
          <h3 className="mt-4 font-bold text-base sm:text-lg">Item Tambahan</h3>

          {/* Additionals */}
          {Object.keys(selectedTrip).length > 0 && (selectedTrip?.destinations?.[0]?.additionals ?? []).length > 0 && (
            <div className="mt-6 space-y-6 sm:space-y-8">
              {additionals?.map((additional, index) => {
                const selectedAdditional = (selectedTrip?.destinations?.[0]?.additionals ?? []).find((item) => item.id === additional.additionalId);

                const additionalPrice = (selectedTrip?.destinations?.[0]?.additional_prices ?? []).find((a) => a.additionalId === additional.additionalId)?.promoPrice ?? (selectedTrip?.destinations?.[0]?.additional_prices ?? []).find((a) => a.additionalId === additional.additionalId)?.price;

                const query = queries[index] ?? "";
                const filteredAdditionals = query === "" ? selectedTrip?.destinations?.[0]?.additionals || [] : (selectedTrip?.destinations?.[0]?.additionals ?? []).filter((item) => item.name.toLowerCase().includes(query.toLowerCase()));
                const isRequired = selectedTrip?.additionals?.find((d) => d.additionalId === additional?.additionalId)?.isRequired;

                return (
                  <div key={index} className="flex flex-col gap-4 bg-white p-4 rounded-lg border border-gray-100">
                    <div className="flex flex-col sm:flex-row items-start gap-4">
                      {/* Label dan Badge Wajib */}
                      <div className="w-full flex items-center gap-2">
                        <label className="text-sm font-medium">Item tambahan {index + 1}</label>
                        {isRequired && <span className="bg-orange-500 px-2 py-1 text-white rounded-xl text-xs whitespace-nowrap">Wajib</span>}
                      </div>
                    </div>

                    {/* Grid untuk item tambahan */}
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      {/* Item Selector */}
                      <div className="flex flex-col gap-2 w-full">
                        <label className="text-sm font-medium">Pilih Item</label>
                        <Combobox value={selectedAdditional || null} onChange={(item) => handleSelectAdditional(item, index)}>
                          <div className="relative">
                            <div className="relative w-full cursor-default overflow-hidden rounded-lg border border-gray-200 bg-gray-50 text-left focus:outline-none">
                              <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400" size={20} />
                              <Combobox.Input className={`focus:outline-none w-full border-none bg-transparent p-2 pl-10 pr-3 text-gray-900 focus:ring-0 text-sm ${isFull || isApp ? "cursor-not-allowed bg-gray-100" : ""}`} displayValue={(item: any) => item?.name || ""} placeholder="Pilih Additional" onChange={(e) => handleQueryChange(index, e.target.value)} readOnly />
                            </div>

                            {query?.length > 0 && (
                              <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                {filteredAdditionals.length === 0 ? (
                                  <div className="cursor-default select-none py-2 px-4 text-gray-500">Tidak ditemukan</div>
                                ) : (
                                  filteredAdditionals.map((item, idx) => (
                                    <Combobox.Option key={idx} value={item} className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                      {({ selected }) => <span className={`block truncate ${selected ? "font-medium" : "font-normal"}`}>{item.name}</span>}
                                    </Combobox.Option>
                                  ))
                                )}
                              </Combobox.Options>
                            )}
                          </div>
                        </Combobox>
                      </div>

                      {/* Harga */}
                      <div className="flex flex-col gap-2 w-full">
                        <label className="text-sm font-medium">Harga</label>
                        <div className="flex items-center">
                          <div className="flex items-center rounded-l-md bg-[#999999] text-white px-3 py-2 text-sm">Rp</div>
                          <div className="w-full text-gray-500 flex items-center rounded-r-md px-3 py-2 bg-gray-50 border border-gray-200 text-sm truncate">{additionalPrice?.toLocaleString("ID-id") ?? "-"}</div>
                        </div>
                      </div>

                      {/* Satuan */}
                      <div className="flex flex-col gap-2 w-full">
                        <label className="text-sm font-medium">Satuan</label>
                        <div className="w-fit min-w-16 capitalize text-gray-500 flex items-center rounded-md px-3 py-2 bg-gray-50 border border-gray-200 text-sm">{additional?.unit ?? "-"}</div>
                      </div>

                      {/* Jumlah Pesanan */}
                      <div className="flex flex-col gap-2 w-full">
                        <label className="text-sm font-medium">Jumlah Pesanan</label>
                        <div className="flex items-center gap-2">
                          <button disabled={isFull || isApp} onClick={() => handleQuantityChange(index, (additional.quantity ?? 0) - 1, "decrease", isRequired)} className={`bg-brand-50 border px-3 py-2 rounded-md border-brand-500 ${isFull || isApp ? "cursor-not-allowed opacity-50" : "hover:bg-brand-100"} transition-colors`}>
                            -
                          </button>
                          <input type="number" readOnly={isFull || isApp} className={`flex justify-center rounded-md px-3 py-2 bg-gray-50 border border-gray-200 w-16 text-center text-sm ${isFull ? "cursor-not-allowed bg-gray-100" : ""}`} defaultValue={0} value={additional.quantity ?? 0} onChange={(e) => handleQuantityChange(index, Number(e.target.value), "input", isRequired)} />
                          <button disabled={isFull || isApp} onClick={() => handleQuantityChange(index, (additional.quantity ?? 0) + 1, "increase", isRequired)} className={`bg-brand-50 border px-3 py-2 rounded-md border-brand-500 ${isFull || isApp ? "cursor-not-allowed opacity-50" : "hover:bg-brand-100"} transition-colors`}>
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

          <div className="w-full border-b border-gray-200 pt-6 sm:pt-8 mt-6 sm:mt-8" />

          {/* Payment Proof Section */}
          {bookingData?.sourceId !== 1 && (
            <div className="flex flex-col gap-4 mt-6 sm:mt-8">
              <div className="flex flex-col gap-4">
                <label className="text-[14px] font-medium">Upload bukti pembayaran</label>

                {/* Existing uploaded URLs */}
                {paymentProofs.map((proof, index) => (
                  <div key={`uploaded-${index}`} className="flex flex-col sm:flex-row items-start sm:items-center gap-2 p-3 bg-gray-50 rounded-lg">
                    <div className="w-full sm:w-48 text-white flex items-center rounded-lg sm:rounded-l-md bg-green-500 px-4 py-2 text-sm">Terupload</div>
                    <div className="w-full text-gray-500 flex items-center rounded-lg sm:rounded-r-md px-4 py-2 bg-white border border-gray-200 text-sm truncate">
                      <a href={proof.url} target="_blank" rel="noreferrer" className="truncate hover:text-blue-600">
                        {proof.url.split("/").pop()}
                      </a>
                    </div>
                    <input type="text" className="w-full sm:w-48 text-gray-700 rounded-md px-3 py-2 bg-white border border-gray-200 text-sm" placeholder="Catatan" value={proof.note} onChange={(e) => handleUploadedNoteChange(index, e.target.value)} disabled={isFull && isApp} />
                    <button type="button" onClick={() => handleDeleteUploadedProof(index)} className="w-full sm:w-auto text-red-500 px-4 py-2 border border-red-500 rounded-md hover:bg-red-50 transition-colors text-sm">
                      Hapus
                    </button>
                  </div>
                ))}

                {/* Selected files (new uploads) */}
                {selectedFiles.map((fileState, index) => (
                  <div key={`selected-${index}`} className="flex flex-col sm:flex-row items-start sm:items-center gap-2 p-3 bg-gray-50 rounded-lg">
                    <label className="w-full sm:w-48 flex items-center rounded-lg sm:rounded-l-md bg-brand-500 text-white px-4 py-2 cursor-pointer hover:bg-brand-600 transition-colors text-sm">
                      Pilih File
                      <input type="file" className="hidden" onChange={(e) => handleFileSelect(index, e)} />
                    </label>
                    <div className="w-full text-gray-500 flex items-center rounded-lg sm:rounded-r-md px-4 py-2 bg-white border border-gray-200 text-sm truncate">{fileState?.file?.name || "Pilih file"}</div>
                    <input type="text" className="w-full sm:w-48 text-gray-700 rounded-md px-3 py-2 bg-white border border-gray-200 text-sm" placeholder="Catatan" value={fileState.note} onChange={(e) => handleSelectedFileNoteChange(index, e.target.value)} disabled={isFull && isApp} />
                    <button type="button" onClick={() => handleRemoveSelectedFile(index)} className="w-full sm:w-auto text-red-500 px-4 py-2 border border-red-500 rounded-md hover:bg-red-50 transition-colors text-sm">
                      Hapus
                    </button>
                  </div>
                ))}

                <button disabled={isFull && isApp} type="button" onClick={addPaymentProof} className={`mt-2 w-full sm:w-56 py-2 px-4 bg-brand-500 text-white rounded-md text-sm ${isFull && isApp ? "cursor-not-allowed opacity-50" : "hover:bg-brand-600"} transition-colors`}>
                  Tambah Payment Proof
                </button>

                {errors.paymentProof && <span className="text-red-500 ml-1 text-sm">{errors.paymentProof.message as string}</span>}

                <input
                  type="hidden"
                  value={paymentProofs.length > 0 || selectedFiles.some((item) => item.file) ? "exists" : ""}
                  readOnly
                  {...register("paymentProof", {
                    required: {
                      message: "Bukti pembayaran harus diisi",
                      value: isFreeParticipant || isApp ? false : true,
                    },
                  })}
                />
              </div>
            </div>
          )}

          {/* Payment Status */}
          {selectedSource?.label !== "Aplikasi" && (
            <div className="mt-6 sm:mt-7 flex flex-col gap-2">
              <label className="text-sm text-gray-600 font-medium">Payment Status</label>
              <select value={adminPaymentStatus ?? ""} onChange={(e) => setAdminPaymentStatus(e.target.value)} className="border border-gray-300 rounded-lg px-4 py-2 w-full sm:w-42 text-sm focus:ring-2 focus:ring-brand-500 focus:border-transparent">
                <option value="UNPAID">Belum Dibayar</option>
                <option value="PAID">Lunas</option>
                <option value="DP">DP</option>
                <option value="REFUND">Refund</option>
                <option value="CANCEL">Cancel</option>
              </select>
            </div>
          )}

          {/* Order Date */}
          {!isApp && (
            <div className="relative flex flex-col gap-2 mt-8 sm:mt-12">
              <label htmlFor="trip_date" className="text-sm font-medium">
                Tanggal Order Dibuat
              </label>

              <input type="hidden" value={orderDate ? dayjs(orderDate).format("YYYY-MM-DD") : ""} {...register("orderDate")} />

              <Popover>
                <PopoverTrigger asChild>
                  <div className={`bg-gray-50 w-full sm:w-[280px] flex items-center gap-2 rounded-[8px] p-[10px] text-[14px] border cursor-pointer ${errors.dateTrip ? "border-red-500" : "border-gray-200"}`}>
                    <CalendarIcon className="text-gray-200 flex-shrink-0" />
                    <span className="truncate">{orderDate ? `${dayjs(orderDate).format("DD/MM/YYYY")}` : <span className="text-[#9A9A9A]">dd/mm/yyyy</span>}</span>
                  </div>
                </PopoverTrigger>
                <PopoverContent align="start" side="bottom" className="bg-white rounded-lg shadow-lg p-3 z-50 w-[280px] sm:w-auto">
                  <DayPicker mode="single" captionLayout="dropdown" selected={orderDate ?? undefined} onSelect={handleOrderDateSelect} weekStartsOn={1} className="w-full" />
                </PopoverContent>
              </Popover>

              {errors.dateTrip && <span className="text-red-500 text-sm mt-1">{errors.dateTrip.message as string}</span>}
            </div>
          )}
        </div>

        {/* Save button */}
        <div className="flex mt-6 sm:mt-8 w-full justify-center sm:justify-end">
          <Button disabled={isFull && isApp} variant="orange" onClick={handleSubmit(onSubmit)} loading={isSubmitting} loadingText="Menyimpan..." className={`w-full sm:w-auto px-6 py-2.5 ${isFull && isApp ? "opacity-50 cursor-not-allowed" : ""}`}>
            <Save className="w-4 h-4 sm:w-5 sm:h-5" />
            <span className="ml-2">Simpan</span>
          </Button>
        </div>
      </div>
    </>
  );
}
