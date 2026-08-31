import { useForm } from "react-hook-form";
import PageBreadcrumb from "../../components/common/PageBreadCrumb";
import PageTitle from "../../components/common/PageTitle";
import { Search, Timer, Trash, Trash2, X } from "lucide-react";
import "react-day-picker/dist/style.css";
import { TextInput } from "../../components/form-input/text-input";
import React, { Fragment, useEffect, useState } from "react";
import { Combobox, Dialog, Transition } from "@headlessui/react";
import { useMeetingPointList } from "../../services/meeting-points/use-meeting-points-list";
import { getSession } from "../../utils/session";
import { API_URL } from "../../constants/constants";
import toast from "react-hot-toast";
import { useNavigate, useParams } from "react-router";
import { useCategoryList } from "../../services/destinations/use-categories-list";
import { useAuth } from "../../context/AuthContext";
import Button from "../../components/ui/button/Button";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { CategoriesDestination, DestinationDetail, MeetingPoints } from "./type";
import { Additional, AdditionalPrices } from "../Additional/type";

interface AdditionalState {
  id: number | null;
  name: string;
  unit: string;
  price: number | null;
  basePrice: number | null;
  promoPrice: number | null;
  search: string | null;
}

export default function DestinationForm() {
  const { permissions } = useStoredPermissions();
  const { id } = useParams();
  const { logout } = useAuth();
  const navigate = useNavigate();
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [isFocus, setIsFocus] = useState<boolean>(false);
  const seeOnly = !permissions?.includes("destination.create");

  const [images, setImages] = useState<(File | string | null)[]>([null, null, null, null, null]); // or however many
  const [additionals, setAdditionals] = useState<AdditionalState[]>([
    {
      id: null,
      name: "",
      unit: "",
      price: null,
      basePrice: null,
      promoPrice: null,
      search: null,
      // promoStartDate: "",
      // promoEndDate: "",
    },
  ]);
  const [meetingPoints, setMeetingPoints] = useState<MeetingPoints[]>([
    {
      id: null,
      location: "",
      time: "",
      isActive: true,
    },
  ]);
  const [savedMeetingPoints, setSavedMeetingPoints] = useState<MeetingPoints[]>([
    {
      id: null,
      location: "",
      time: "",
      isActive: true,
    },
  ]);
  const { data, refetch } = useMeetingPointList();
  const { data: categoryList } = useCategoryList();
  const meetingPointsData = data?.items;
  const categoriesData = categoryList?.items?.map((cat) => {
    return {
      id: cat.id,
      title: cat.name,
      selected: false,
    };
  });
  const [queries, setQueries] = useState<string[]>([]);

  // ADDITIONAL
  const [resultAdditionals, setResultAdditionals] = useState<AdditionalState[] | null>(null);
  const [additionalsInputTerm, setAdditionalInputTerm] = useState("");
  const [additionalsInputFinal, setAdditionalInputFinal] = useState("");

  const handleSearchChange = (index: number, value: string) => {
    setAdditionals((prev) =>
      prev.map((ad, i) => {
        if (i !== index) return ad;

        // jika input dikosongkan
        if (value.trim() === "") {
          return {
            ...ad,
            search: "",
            selected: null,
            id: null,
            name: "",
            unit: "",
            price: null,
            basePrice: null,
            promoPrice: null,
          };
        }

        return {
          ...ad,
          search: value,
        };
      }),
    );

    setAdditionalInputTerm(value);
  };

  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      if (additionalsInputTerm.trim()) {
        fetch(`${API_URL}/additionals?q=${additionalsInputTerm}`)
          .then((res) => res.json())
          .then((data) => {
            setAdditionalInputFinal(additionalsInputTerm);
            setResultAdditionals(data.items);
          })
          .catch((err) => console.error(err));
      }
    }, 1000);

    return () => clearTimeout(delayDebounce);
  }, [additionalsInputTerm]);

  const [isShowMeetingPointModal, setIsShowMeetingPointModal] = useState(false);

  const {
    handleSubmit,
    formState: { errors },
    watch,
    setValue,
    control,
    register,
    unregister,
  } = useForm<DestinationDetail>({
    mode: "onChange",
  });

  const [categories, setCategories] = useState<number[]>([]);

  // STATE LOCATIONS
  const [selectedLocation, setSelectedLocation] = useState<any | null>(null);
  const [isSelectedLocation, setIsSelectedLocation] = useState<boolean>(false);
  const [resultLocations, setResultLocations] = useState<any[]>([]);
  const [locationInputTerm, setLocationInputTerm] = useState<string>("");
  const [locationInputFinal, setLocationInputFinal] = useState<string>("");
  const [lastValidLocation, setLastValidLocation] = useState<string>("");

  // STATE isDraft
  const [isDraft, setIsDraft] = useState<boolean>(false);

  useEffect(() => {
    const fetchDestinationById = async () => {
      const res = await fetch(`${API_URL}/destinations/${id}`, {
        method: "GET",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
      });

      const destinationData = await res.json();
      if (res.ok) {
        setValue("title", destinationData?.title);
        setValue("location", destinationData?.location);
        setSelectedLocation(destinationData?.location);
        setLastValidLocation(destinationData?.location);
        setLocationInputTerm(destinationData?.location);
        setValue("description", destinationData?.description);
        if (destinationData?.images?.length) {
          // Fill existing images into the state, keeping 5 slots
          const updatedImages = Array(5)
            .fill(null)
            .map((_, i) => destinationData.images[i] || null);

          setImages(updatedImages);
          // setValue Images for validation
          setValue("images", updatedImages);
          // setValue("images", JSON.stringify(updatedImages));
        }
        setMeetingPoints(
          destinationData?.destinationMeetingPoints?.map((mp: any) => {
            return {
              id: mp.meetingPoint.id,
              time: mp.time,
              location: mp.meetingPoint.location,
              isActive: mp.isActive ?? true,
            };
          }),
        );
        setSavedMeetingPoints(
          destinationData?.meetingPoints?.map((mp: any) => {
            return {
              id: mp.id,
              time: mp.time,
              location: mp.location,
              isActive: mp.isActive ?? true,
            };
          }),
        );
        setAdditionals(
          destinationData?.additionals?.map((ad: Additional) => {
            return {
              id: ad?.id,
              name: ad?.name,
              unit: ad?.unit,
              price: destinationData?.additional_prices?.find((adp: AdditionalPrices) => adp.additionalId === ad?.id).price,
              basePrice: destinationData?.additional_prices?.find((adp: AdditionalPrices) => adp.additionalId === ad?.id).basePrice,
              promoPrice: destinationData?.additional_prices?.find((adp: AdditionalPrices) => adp.additionalId === ad?.id).promoPrice,
              // promoStartDate: ad?.promoStartDate,
              // promoEndDate: ad?.promoEndDate,
            };
          }),
        );
        if (categoriesData && destinationData?.categories) {
          setCategories(destinationData?.categories?.map((c: CategoriesDestination) => c.id));
          setValue(
            "categories",
            destinationData?.categories?.map((c: CategoriesDestination) => c.id),
          );
        } else if (categoriesData) {
          // fallback if destinationData.categories is empty
          setCategories([]);
        }
      }
    };
    if (!!id) {
      fetchDestinationById();
    }
  }, [id]);

  const onSubmit = async (status: string, values: any) => {
    setIsSubmitting(true);

    try {
      // Upload images first
      const uploadedImages = await Promise.all(
        images.map(async (img) => {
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
          return data.url; // use the API URL
        }),
      );

      const payload = {
        title: values.title,
        subtitle: values.subtitle,
        description: values.description,
        location: selectedLocation,
        images: uploadedImages.filter(Boolean), // only valid URLs
        meetingPoints: meetingPoints?.map((mp) => {
          return {
            meetingPointId: mp.id,
            time: mp.time,
            isActive: mp.isActive ?? true,
          };
        }),
        categories: categories,
        additionals: additionals?.map((ad) => ad.id),
        additional_prices: additionals?.map((ad) => ({
          price: ad.price,
          promoPrice: ad.promoPrice,
          basePrice: ad.basePrice,
          additionalId: ad.id,
          // promoStartDate: ad.promoStartDate,
          // promoEndDate: ad.promoEndDate,
        })),
        statusPublish: status,
      };

      if (additionals?.some((a) => a.promoPrice && (a.promoPrice ?? 0) < (a.basePrice ?? 0))) {
        toast.error("Harga promo tidak boleh lebih rendah dari harga dasar", {
          position: "top-center",
        });
        return;
      }
      if (!id) {
        const res = await fetch(`${API_URL}/destinations`, {
          method: "POST",
          headers: {
            Accept: "application/json",
            "Content-Type": "application/json",
            Authorization: `Bearer ${getSession()}`,
          },
          body: JSON.stringify(payload),
        });

        const data = await res.json();

        if (res.ok) {
          toast.success("Berhasil menyimpan data destinasi", {
            position: "top-center",
          });
          setTimeout(() => navigate("/destination"), 1000);
        } else {
          if (res.status === 403) {
            logout();
          }
          toast.error(data?.error ?? `Gagal ${id ? "mengupdate" : "membuat"} data destination`, {
            position: "top-center",
          });
        }
      } else {
        const res = await fetch(`${API_URL}/destinations/${id}`, {
          method: "PUT",
          headers: {
            Accept: "application/json",
            "Content-Type": "application/json",
            Authorization: `Bearer ${getSession()}`,
          },
          body: JSON.stringify(payload),
        });

        const data = await res.json();

        if (res.ok) {
          toast.success("Berhasil membuat data destination", {
            position: "top-center",
          });
          setTimeout(() => navigate("/destination"), 1000);
        } else {
          toast.error(data?.error ?? `Gagal ${id ? "mengupdate" : "membuat"} data destination`, {
            position: "top-center",
          });
        }
      }
      setIsSubmitting(false);
    } catch (err: any) {
      setIsSubmitting(false);
      console.error("Failed to create destination:", err);
      toast.error(err.message || "Upload failed", { position: "top-center" });
    } finally {
      setIsSubmitting(false);
    }
  };

  // Function to handle image upload
  const handleImageUpload = (index: number) => {
    if (seeOnly) return;
    const fileInput = document.createElement("input");
    fileInput.type = "file";
    fileInput.accept = "image/*";

    fileInput.onchange = (e) => {
      const target = e.target as HTMLInputElement;
      if (target.files && target.files[0]) {
        const file = target.files[0];

        // Store the File object locally
        const newImages = [...images];
        newImages[index] = file;
        setImages(newImages);
      }
    };

    fileInput.click();
  };

  // Function to remove image
  const handleRemoveImage = (index: number) => {
    const newImages = [...images];
    newImages[index] = null;
    setImages(newImages);
  };

  const handleSelectMeetingPoint = (item: any, index: number) => {
    const updated = meetingPoints?.map((mp, mpIdx) => {
      if (mpIdx === index) {
        return {
          ...mp,
          id: item.id,
          location: item.location,
        };
      }
      return mp;
    });
    setMeetingPoints(updated);
  };

  const onDeleteMeetingPoint = (index: number) => {
    const newArr = meetingPoints?.filter((_, meepoIdx) => meepoIdx !== index);
    if (meetingPoints?.length > 1) {
      setMeetingPoints(newArr);
    }
  };

  const handleQueryChange = (index: number, value: string) => {
    setQueries((prev) => {
      const updated = [...prev];
      updated[index] = value;
      return updated;
    });
  };

  const addMeetingPoint = () => {
    setMeetingPoints([
      ...meetingPoints,
      {
        id: null,
        location: "",
        time: "",
        isActive: true,
      },
    ]);
  };

  const addNewMeetingPoint = async (index: number) => {
    const res = await fetch(`${API_URL}/destinations/meeting-points`, {
      method: "POST",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Authorization: `Bearer ${getSession()}`,
      },
      body: JSON.stringify({
        location: queries[index],
      }),
    });

    if (res.ok) {
      const newMeetingPoint = await res.json(); // get the newly created meeting point from API
      toast.success("Berhasil menambah meeting point", {
        position: "top-center",
      });

      handleSelectMeetingPoint(newMeetingPoint, index);

      refetch();
    }
  };

  const onSaveMeetingPoints = () => {
    setSavedMeetingPoints(meetingPoints);
    setIsShowMeetingPointModal(false);
  };

  const addAditional = () => {
    setAdditionals([
      ...additionals,
      {
        id: null,
        name: "",
        unit: "",
        price: null,
        basePrice: null,
        promoPrice: null,
        search: null,
        // promoStartDate: "",
        // promoEndDate: "",
      },
    ]);
  };

  const handleSelectAdditional = (item: any, index: number) => {
    setAdditionals((prev) =>
      prev.map((ad, i) =>
        i === index
          ? {
              ...ad,
              id: item.id,
              name: item.name,
              unit: item.unit,
              search: item.name,
            }
          : ad,
      ),
    );

    // optional: clear search result setelah select
    setResultAdditionals([]);
    setAdditionalInputTerm("");
  };

  const handleDeleteAdditional = (index: number) => {
    setAdditionals((prev) => {
      // minimal harus ada 1 row
      if (prev.length === 1) {
        return [
          {
            id: null,
            name: "",
            unit: "",
            price: null,
            basePrice: null,
            promoPrice: null,
            search: "",
          },
        ];
      }

      return prev.filter((_, i) => i !== index);
    });
  };

  const handleBasePriceChange = (index: number, e: React.ChangeEvent<HTMLInputElement>) => {
    const onlyNumbers = e.target.value.replace(/\D/g, "");
    const numericValue = Number(onlyNumbers) || 0;

    setAdditionals((prev) => prev.map((a, i) => (i === index ? { ...a, basePrice: numericValue } : a)));
  };

  const handlePublicPriceChange = (index: number, e: React.ChangeEvent<HTMLInputElement>) => {
    const onlyNumbers = e.target.value.replace(/\D/g, "");
    const numericValue = Number(onlyNumbers) || 0;

    setAdditionals((prev) => prev.map((a, i) => (i === index ? { ...a, price: numericValue } : a)));
  };

  const handlePromoPriceChange = (index: number, e: React.ChangeEvent<HTMLInputElement>) => {
    const value = e.target.value;

    const numericValue = value === "" ? null : Number(value.replace(/\D/g, ""));

    setAdditionals((prev) => prev.map((a, i) => (i === index ? { ...a, promoPrice: numericValue } : a)));
  };

  const handleChangeCategories = (catId: number) => {
    if (!categories?.includes(catId)) {
      setCategories((prev) => [...prev, catId]);
    } else {
      const newArr = categories?.filter((cat) => cat !== catId);
      setCategories(newArr);
    }
  };

  const handleChangeLocation = (e: React.ChangeEvent<HTMLInputElement>) => {
    const value = e.target.value;
    setLocationInputTerm(value);

    if (value.trim() === "") {
      setSelectedLocation("");
      setLastValidLocation("");
      setValue("location", "");
    }
  };

  const handleSelectLocation = async (locationName: string) => {
    setSelectedLocation(locationName);
    setLocationInputTerm(locationName);
    setLastValidLocation(locationName);
    setValue("location", locationName);
    unregister("location");
  };

  // Handle Search Locations
  useEffect(() => {
    const delayDebounce = setTimeout(() => {
      if (locationInputTerm.trim() && locationInputTerm.trim() !== selectedLocation) {
        fetch(`${API_URL}/locations?q=${locationInputTerm}`)
          .then((res) => res.json())
          .then((data) => {
            setLocationInputFinal(locationInputTerm);
            setResultLocations(data.items);
          })
          .catch((err) => {
            console.error(err);
          });
      }
    }, 1000); // 1000ms debounce

    return () => clearTimeout(delayDebounce);
  }, [locationInputTerm, selectedLocation]);

  const handleBlur = () => {
    setTimeout(() => {
      if (isSelectedLocation) {
        setIsSelectedLocation(false);
        return;
      }
      const isInputValid = resultLocations.some((loc) => loc.title === locationInputTerm);

      if (!isInputValid && lastValidLocation) {
        setLocationInputTerm(lastValidLocation);
        setSelectedLocation(lastValidLocation);
      } else if (!isInputValid && !lastValidLocation) {
        setLocationInputTerm("");
        setSelectedLocation("");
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

  return (
    <>
      <PageBreadcrumb pageTitle={`${id ? "Ubah Destinasi" : "Tambah Destinasi"}`} showTitle={false} />

      {/* Main Container */}
      <div className="bg-white p-4 sm:p-4 rounded-lg mt-4">
        <PageTitle hasBack pageTitle={`${id ? "Ubah Destinasi" : "Tambah Destinasi"}`} />

        {/* Informasi Dasar Destinasi */}
        <div className="mt-4 sm:mt-6">
          <div className="flex justify-between items-center">
            <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Informasi dasar destinasi</h2>
          </div>

          {/* Nama Destinasi & Lokasi - Stack on mobile */}
          <div className="flex flex-col sm:flex-row items-start gap-4 sm:gap-8 mt-4">
            {/* Nama Destinasi */}
            <div className="flex flex-col gap-2 w-full sm:w-1/2">
              <TextInput
                name="title"
                control={control}
                label="Nama Destinasi"
                placeholder="Masukkan nama destinasi"
                value={watch("title")}
                // required
                // rules={{
                //   required: "Nama destinasi harus diisi",
                // }}
                disabled={seeOnly}
              />
            </div>

            {/* Lokasi */}
            <div className="flex flex-col gap-2 w-full sm:w-1/2">
              <div className="flex flex-col gap-2">
                <label className="text-[14px] font-medium" htmlFor="destination">
                  Lokasi <span className="text-red-500">*</span>
                </label>

                {/* Hidden Input for valiadation required Location */}
                <input
                  type="hidden"
                  value={selectedLocation || ""}
                  {...register("location", {
                    // required: !isDraft && "Lokasi harus diisi",
                  })}
                  disabled={seeOnly}
                />

                <Combobox value={selectedLocation} onChange={setSelectedLocation} disabled={seeOnly}>
                  <div className="relative">
                    {/* Input */}
                    <div className={`relative w-full cursor-default overflow-hidden rounded-lg border bg-gray-50 text-left focus:outline-none ${errors.location && !isDraft ? "border-red-500" : "border-gray-200"}`}>
                      <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                      <Combobox.Input id="destination" className="w-full border-none bg-transparent p-2.5 sm:p-[10px] ml-7 pr-3 leading-5 text-gray-900 focus:ring-0 focus:outline-none text-sm" displayValue={(item: any) => item?.title ?? ""} onChange={handleChangeLocation} placeholder="Pilih Lokasi" autoComplete="off" value={locationInputTerm} onFocus={() => setIsFocus(true)} onBlur={handleBlur} />

                      {/* IF destination not found */}
                      {locationInputFinal?.length > 0 && resultLocations.length === 0 && isFocus && locationInputTerm.trim() !== selectedLocation && (
                        <div className="absolute w-full z-10 top-12 left-0 bg-white rounded-lg px-3 py-3 ring-1 ring-slate-300">
                          <h1 className="italic text-slate-500 text-sm">Hasil tidak ditemukan</h1>
                        </div>
                      )}
                    </div>

                    {/* validation input required */}
                    {errors.location && !isDraft && <span className="absolute -bottom-6 text-xs sm:text-sm text-red-500">{errors.location.message as string}</span>}

                    {/* Options Dropdown */}
                    {resultLocations.length > 0 && (
                      <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                        {resultLocations.map((item, idx) => (
                          <Combobox.Option onClick={() => handleSelectLocation(item.name)} onPointerDown={() => setIsSelectedLocation(true)} key={idx} value={item.name} className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                            {({ selected, active }) => <span className={`block truncate text-sm ${selected ? "font-medium" : "font-normal"}`}>{item.name}</span>}
                          </Combobox.Option>
                        ))}
                      </Combobox.Options>
                    )}
                  </div>
                </Combobox>
              </div>
            </div>
          </div>

          {/* Kategori */}
          <div className="flex items-start gap-8 mt-4">
            <div className="w-full">
              <div className="flex flex-col gap-2">
                <label className="text-[14px] font-medium">
                  Kategori <span className="text-red-500">*</span>
                </label>
                <div className="flex sm:flex-row items-start sm:items-center gap-3 sm:gap-8 flex-wrap">
                  {categoryList?.items?.map((cat: any) => (
                    <div className="flex items-center gap-2" key={cat?.id}>
                      <input
                        checked={categories?.includes(cat.id)}
                        id={cat?.id}
                        type="checkbox"
                        className="w-5 h-5 sm:w-6 sm:h-6 cursor-pointer"
                        {...register("categories", {
                          // required: !isDraft && "Kategori harus diisi",
                        })}
                        onChange={() => handleChangeCategories(cat.id)}
                        disabled={seeOnly}
                      />
                      <label htmlFor={cat?.id} className="cursor-pointer text-sm sm:text-base">
                        {cat.name}
                      </label>
                    </div>
                  ))}
                </div>

                {errors.categories && categories.length === 0 && !isDraft && <span className="text-xs sm:text-sm text-red-500">{errors.categories?.message as string}</span>}
              </div>
            </div>
          </div>

          {/* Deskripsi & Upload Gambar */}
          <div className="flex flex-col lg:flex-row items-start gap-4 sm:gap-8 mt-4">
            {/* Deskripsi */}
            <div className="flex flex-col gap-2 w-full lg:w-1/2">
              <TextInput
                name="description"
                type="textarea"
                control={control}
                label="Deskripsi"
                placeholder="Masukkan deskripsi destinasi"
                // required
                // rules={{
                //   required: !isDraft && "Deskripsi harus diisi",
                // }}
                disabled={seeOnly}
              />
            </div>

            {/* Upload Gambar */}
            <div className="flex flex-col gap-2 w-full lg:w-1/2">
              <label className="text-[14px] font-medium">
                Upload Gambar <span className="text-red-500">*</span>
              </label>

              {/* Hidden input for required validation images */}
              <input
                type="hidden"
                value={JSON.stringify(images)}
                {...register("images", {
                  // validate: () => {
                  //   if (isDraft) return true; // ✅skip if isDraft true
                  //   const noImage = images.every((i) => i === null);
                  //   return !noImage || "Gambar harus diisi";
                  // },
                })}
              />

              <div className="grid grid-cols-3 sm:grid-cols-3 lg:flex items-center gap-3 sm:gap-4">
                {images.map((image, index) => (
                  <div className="flex flex-col items-center" key={index}>
                    <div className="cursor-pointer bg-[#F4FCFF] rounded-lg border border-[#0097D8] flex justify-center items-center relative w-full aspect-square max-w-[100px] sm:w-20 sm:h-20" onClick={() => handleImageUpload(index)}>
                      {image ? (
                        <>
                          <img src={typeof image === "string" ? image : URL.createObjectURL(image)} className="w-full h-full object-cover rounded-lg" alt={`Uploaded ${index + 1}`} />
                          {!seeOnly && (
                            <button
                              type="button"
                              className="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-5 h-5 sm:w-6 sm:h-6 flex items-center justify-center text-xs hover:bg-red-600 transition-colors"
                              onClick={(e) => {
                                e.stopPropagation();
                                handleRemoveImage(index);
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
                    <div className="mt-2 text-xs sm:text-sm text-center">Gambar {index + 1}</div>
                  </div>
                ))}
              </div>
              {errors.images && <span className="text-xs sm:text-sm text-red-500 mt-1">{errors.images.message as string}</span>}
            </div>
          </div>

          {/* Meeting Point */}
          <div className="mt-6">
            <label className="text-[14px] font-medium">Meeting Point</label>

            {/* Meeting Points List */}
            <div className="flex flex-col sm:flex-row flex-wrap items-start gap-2 mt-2">
              {savedMeetingPoints?.map((mp, idx) => (
                <div key={idx} className="bg-gray-50 border border-gray-200 rounded-[8px] p-2 sm:p-[10px] text-xs sm:text-sm flex items-center gap-2 w-full sm:w-auto">
                  <span className="truncate">
                    {mp.location} - {mp.time}
                  </span>
                  <span className={`px-2 py-1 rounded text-xs whitespace-nowrap ${mp.isActive ? "bg-green-100 text-green-700" : "bg-red-100 text-red-700"}`}>{mp.isActive ? "Active" : "Not Active"}</span>
                </div>
              ))}
            </div>

            {/* Add Meeting Point Button */}
            <div className="flex justify-center sm:justify-end mt-4">
              {!seeOnly && (
                <button onClick={() => setIsShowMeetingPointModal(true)} className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors">
                  <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                  Tambah Meeting Point
                </button>
              )}
            </div>
          </div>
        </div>

        {/* Detail Harga & Item Tambahan */}
        <div className="mt-8 sm:mt-6">
          <h2 className="text-lg sm:text-xl font-semibold text-gray-800 dark:text-white/90">Detail Harga & Item Tambahan</h2>

          {/* Additionals */}
          {additionals?.length > 0 && (
            <div className="mt-6 sm:mt-8 space-y-6 sm:space-y-8">
              {additionals?.map((additional, index) => {
                return (
                  <div key={index} className="mt-4 sm:mt-12 p-4 bg-gray-50 rounded-lg border border-gray-100">
                    <div className="font-bold mb-4">
                      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-2">
                        <h1 className="text-base sm:text-lg">Item tambahan {index + 1}</h1>

                        {!seeOnly && (
                          <button type="button" onClick={() => handleDeleteAdditional(index)} className="flex bg-red-100 items-center justify-center gap-1 text-red-500 hover:text-red-600 p-2 rounded-md hover:bg-slate-200 text-xs sm:text-sm w-full sm:w-auto">
                            <Trash2 size={16} />
                            Hapus
                          </button>
                        )}
                      </div>
                    </div>

                    {/* Item Selector & Satuan */}
                    <div className="flex flex-col sm:flex-row items-start gap-4 sm:gap-6 bg-white p-4 rounded-lg">
                      {/* Item Selector */}
                      <div className="w-full sm:w-[400px] flex flex-col gap-2">
                        <label className="text-sm font-medium">Nama Item</label>
                        <Combobox value={additional || null} onChange={(item) => handleSelectAdditional(item, index)} disabled={seeOnly}>
                          <div className="relative">
                            <div className="relative w-full cursor-default overflow-hidden rounded-lg border border-gray-200 bg-white text-left focus:outline-none focus:ring-2 focus:ring-blue-500">
                              <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                              <Combobox.Input className="focus:outline-none w-full border-none bg-transparent p-2.5 sm:p-2 ml-6 pr-3 text-gray-900 focus:ring-0 text-sm" placeholder="Cari nama item" displayValue={(item: any) => item?.name ?? ""} onChange={(e) => handleSearchChange(index, e.target.value)} autoComplete="off" />
                            </div>

                            {additionalsInputFinal?.length > 0 && resultAdditionals?.length === 0 ? (
                              <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                <Combobox.Option value="not-found" className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                  <span className="block truncate font-normal text-sm">Tidak ditemukan</span>
                                </Combobox.Option>
                              </Combobox.Options>
                            ) : (
                              additionalsInputFinal.length > 0 &&
                              resultAdditionals &&
                              resultAdditionals?.length > 0 && (
                                <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                  {resultAdditionals?.map((item) => (
                                    <Combobox.Option key={item.id} value={item} className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                      {({ selected }) => <span className={`block truncate text-sm ${selected ? "font-medium" : "font-normal"}`}>{item.name}</span>}
                                    </Combobox.Option>
                                  ))}
                                </Combobox.Options>
                              )
                            )}
                          </div>
                        </Combobox>
                      </div>

                      {/* Satuan */}
                      <div className="w-full sm:w-auto flex flex-col gap-2">
                        <label className="text-sm font-medium">Satuan</label>
                        <div className="w-fit min-w-16 capitalize text-gray-500 flex items-center rounded-md px-3 sm:px-4 py-2 bg-white border border-gray-200 text-sm">{additional?.unit ?? "Pilih"}</div>
                      </div>
                    </div>

                    {/* Harga Dasar */}
                    <div className="mt-6 flex flex-col gap-4">
                      <div className="flex-1 w-full flex flex-col gap-2">
                        <label className="text-sm font-medium">Harga Dasar</label>
                        <div className="relative flex flex-col sm:flex-row gap-4 sm:gap-6">
                          <div className="flex items-center w-full sm:w-1/2">
                            <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                            <input onChange={(e) => handleBasePriceChange(index, e)} type="text" className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-white border border-gray-200 text-sm" value={additional?.basePrice?.toLocaleString("de-DE") || ""} disabled={seeOnly} />
                          </div>
                          <div className="w-full sm:w-1/2 bg-[#FFF8DD] border border-[#FF3D00] px-3 sm:px-2 py-2 rounded-lg text-[#FF3D00] text-xs sm:text-sm">Harga dasar adalah harga awal yang ditetapkan untuk satu peserta dalam sebuah perjalanan sebelum adanya tambahan biaya lain.</div>
                        </div>
                      </div>
                    </div>

                    {/* Harga Publish */}
                    <div className="mt-6 flex flex-col gap-4">
                      <div className="flex-1 w-full flex flex-col gap-2">
                        <label className="text-sm font-medium">Harga Publish</label>
                        <div className="relative flex flex-col sm:flex-row gap-4 sm:gap-6">
                          <div className="flex items-center w-full sm:w-1/2">
                            <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                            <input type="text" value={additional?.price?.toLocaleString("de-DE") || ""} onChange={(e) => handlePublicPriceChange(index, e)} className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-white border border-gray-200 text-sm" disabled={seeOnly} />
                          </div>
                          <div className="w-full sm:w-1/2 bg-[#FFF8DD] border border-[#FF3D00] px-3 sm:px-2 py-2 rounded-lg text-[#FF3D00] text-xs sm:text-sm">Harga publish adalah harga resmi yang ditetapkan dan ditampilkan kepada publik sebagai acuan utama biaya perjalanan per peserta.</div>
                        </div>
                      </div>
                    </div>

                    {/* Harga Promo */}
                    <div className="mt-6 flex flex-col gap-4">
                      <div className="flex-1 w-full flex flex-col gap-2">
                        <label className="text-sm font-medium">Harga Promo</label>
                        <div className="flex flex-col sm:flex-row gap-4 sm:gap-6">
                          <div className="flex items-center w-full sm:w-1/2">
                            <div className="flex items-center rounded-l-md bg-[#0088FF] text-white px-3 sm:px-4 py-2 text-sm">Rp</div>
                            <input onChange={(e) => handlePromoPriceChange(index, e)} type="text" className="focus:outline-none w-full text-gray-500 flex items-center rounded-r-md px-3 sm:px-4 py-2 bg-white border border-gray-200 text-sm" value={additional?.promoPrice != null ? additional.promoPrice.toLocaleString("de-DE") : ""} disabled={seeOnly} />
                          </div>
                        </div>
                      </div>
                    </div>

                    {/* Promo Period - Commented out */}
                    {/* <div className="mt-8 flex items-center gap-6 ">
                  <div className="flex flex-col gap-2">
                    <label htmlFor="trip_date">Periode Mulai Promosi</label>
                    <Popover>
                      <PopoverTrigger asChild>
                        <div className="bg-gray-50 w-[280px] flex items-center gap-2 rounded-[8px] p-[10px] text-[14px] border border-gray-200">
                          <CalendarIcon className="text-gray-200" />
                          {additional.promoStartDate ? (
                            `${dayjs(additional.promoStartDate).format(
                              "DD/MM/YYYY"
                            )}`
                          ) : (
                            <span className="text-[#9A9A9A]">
                              dd/mm/yyyy
                            </span>
                          )}
                        </div>
                      </PopoverTrigger>
                      <PopoverContent
                        align="start"
                        side="bottom"
                        className="bg-white rounded-lg shadow-lg p-3 z-50"
                      >
                        <DayPicker
                          mode="single"
                          selected={additional.promoStartDate ?? undefined}
                          onSelect={(value) =>
                            handleDateSelect(index, value)
                          }
                          weekStartsOn={1}
                          disabled={[{ before: new Date() }]}
                        />
                      </PopoverContent>
                    </Popover>
                  </div>

                  <div className="flex flex-col gap-2">
                    <label htmlFor="trip_date">Periode Akhir Promosi</label>
                    <Popover>
                      <PopoverTrigger asChild>
                        <div className="bg-gray-50 w-[280px] flex items-center gap-2 rounded-[8px] p-[10px] text-[14px] border border-gray-200">
                          <CalendarIcon className="text-gray-200" />
                          {additional.promoEndDate ? (
                            `${dayjs(additional.promoEndDate).format(
                              "DD/MM/YYYY"
                            )}`
                          ) : (
                            <span className="text-[#9A9A9A]">
                              dd/mm/yyyy
                            </span>
                          )}
                        </div>
                      </PopoverTrigger>
                      <PopoverContent
                        align="start"
                        side="bottom"
                        className="bg-white rounded-lg shadow-lg p-3 z-50"
                      >
                        <DayPicker
                          mode="single"
                          selected={additional.promoEndDate ?? undefined}
                          onSelect={(value) =>
                            handleEndDateSelect(index, value)
                          }
                          weekStartsOn={1}
                          disabled={[
                            { before: new Date() },
                            { before: new Date(additional.promoStartDate) },
                          ]}
                        />
                      </PopoverContent>
                    </Popover>
                  </div>
                </div> */}
                  </div>
                );
              })}
            </div>
          )}

          {/* Add Item Button */}
          {!seeOnly && (
            <div className="flex justify-center sm:justify-end mt-6">
              <button onClick={addAditional} className="flex items-center justify-center gap-2 py-2.5 sm:py-3 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg w-full sm:w-auto text-sm hover:bg-blue-50 transition-colors">
                <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                Tambah Item
              </button>
            </div>
          )}
        </div>

        {/* Save buttons */}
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

      {/* Meeting Point Modal */}
      <Transition appear show={isShowMeetingPointModal} as={Fragment}>
        <Dialog as="div" className="relative z-50" onClose={() => setIsShowMeetingPointModal(false)}>
          <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
            <div className="fixed inset-0 bg-black/25" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-2 sm:p-4 text-center">
              <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
                <Dialog.Panel className="w-full max-w-2xl transform rounded-2xl bg-white p-4 sm:p-6 text-left align-middle shadow-xl transition-all">
                  {/* Header */}
                  <Dialog.Title>
                    <div className="flex justify-between items-center">
                      <h2 className="font-bold text-lg sm:text-[20px]">Masukkan daftar meeting point</h2>
                      <X className="cursor-pointer w-5 h-5 sm:w-6 sm:h-6 hover:bg-gray-100 rounded-full p-1 transition-colors" onClick={() => setIsShowMeetingPointModal(false)} />
                    </div>
                  </Dialog.Title>

                  {/* Content */}
                  <div className="mt-4 space-y-4 max-h-[60vh] sm:max-h-[70vh] overflow-y-auto pr-1">
                    {meetingPoints?.map((mp, index) => {
                      const selectedMeetingPoint = meetingPointsData.find((item: MeetingPoints) => item.id === mp.id);
                      const query = queries[index] ?? "";
                      const filteredMeetingPoints = query === "" ? meetingPointsData || [] : meetingPointsData.filter((item: MeetingPoints) => item.location.toLowerCase().includes(query.toLowerCase()));

                      return (
                        <div key={index} className="flex flex-col gap-4 p-4 bg-gray-50 rounded-lg border border-gray-100">
                          <div key={index} className="flex flex-col gap-4 p-4 bg-gray-50 rounded-lg border border-gray-100">
                            <div className="flex flex-col sm:flex-row items-start sm:items-end gap-3 sm:gap-4">
                              {/* Lokasi meeting point */}
                              <div className="flex flex-col gap-1 w-full sm:w-[35%]">
                                <label htmlFor={`meetingPoint-${index}`} className="text-sm font-medium">
                                  Lokasi
                                </label>
                                <Combobox value={selectedMeetingPoint || null} onChange={(item) => handleSelectMeetingPoint(item, index)}>
                                  <div className="relative">
                                    <div className="relative w-full cursor-default overflow-hidden rounded-lg border border-gray-200 bg-white text-left focus:outline-none focus:ring-2 focus:ring-blue-500">
                                      <Search className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                                      <Combobox.Input id={`meetingPoint-${index}`} className="w-full border-none bg-transparent p-2.5 sm:p-[10px] ml-6 pr-3 leading-5 text-gray-900 focus:ring-0 focus:outline-none text-sm" displayValue={(item: any) => item?.location ?? ""} onChange={(e) => handleQueryChange(index, e.target.value)} placeholder="Pilih meeting point" autoComplete="off" />
                                    </div>

                                    {/* Options Dropdown */}
                                    {query?.length > 0 && filteredMeetingPoints.length === 0 ? (
                                      <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                        <Combobox.Option value="not-found" className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                          <span className="block truncate font-normal italic text-[#9A9A9A] text-sm">Lokasi tidak ditemukan</span>
                                          <div className="mt-2 border-t border-neutral-200 pt-2">
                                            <button onClick={() => addNewMeetingPoint(index)} className="w-full flex items-center justify-center gap-2 py-2 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg text-sm hover:bg-blue-50 transition-colors">
                                              <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                                              Tambah ke daftar lokasi baru
                                            </button>
                                          </div>
                                        </Combobox.Option>
                                      </Combobox.Options>
                                    ) : (
                                      query?.length > 0 && (
                                        <Combobox.Options className="absolute mt-1 max-h-60 w-full overflow-auto rounded-lg bg-white py-1 text-sm shadow-lg ring-1 ring-black/5 focus:outline-none z-10">
                                          {filteredMeetingPoints.map((item: MeetingPoints, idx: number) => (
                                            <Combobox.Option key={idx} value={item} className={({ active }) => `relative cursor-pointer select-none py-2 pl-10 pr-4 ${active ? "bg-gray-100 text-gray-900" : "text-gray-700"}`}>
                                              {({ selected }) => <span className={`block truncate text-sm ${selected ? "font-medium" : "font-normal"}`}>{item.location}</span>}
                                            </Combobox.Option>
                                          ))}
                                        </Combobox.Options>
                                      )
                                    )}
                                  </div>
                                </Combobox>
                              </div>

                              {/* Jam meeting point */}
                              <div className="flex flex-col gap-1 w-full sm:w-[20%]">
                                <label htmlFor={`meetingPointTime-${index}`} className="text-sm font-medium">
                                  Jam
                                </label>
                                <div className="relative w-full cursor-default overflow-hidden rounded-lg border border-gray-200 bg-white text-left focus:outline-none focus:ring-2 focus:ring-blue-500">
                                  <Timer className="absolute left-2 top-1/2 -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
                                  <input
                                    id={`meetingPointTime-${index}`}
                                    defaultValue={mp.time}
                                    onChange={(e) => {
                                      const updated = meetingPoints.map((m, i) => (i === index ? { ...m, time: e.target.value } : m));
                                      setMeetingPoints(updated);
                                    }}
                                    type="time"
                                    className="w-full border-none bg-transparent p-2.5 sm:p-[10px] ml-5 pr-3 leading-5 text-gray-900 focus:ring-0 focus:outline-none text-sm"
                                  />
                                </div>
                              </div>

                              {/* Status & Delete Button - In one row */}
                              <div className="flex flex-row items-end gap-2 w-full sm:w-[35%]">
                                {/* Status Dropdown */}
                                <div className="flex flex-col gap-1 flex-1">
                                  <label htmlFor={`meetingPointStatus-${index}`} className="text-sm font-medium">
                                    Status
                                  </label>
                                  <select
                                    id={`meetingPointStatus-${index}`}
                                    value={mp.isActive ? "active" : "not-active"}
                                    onChange={(e) => {
                                      const updated = meetingPoints.map((m, i) => (i === index ? { ...m, isActive: e.target.value === "active" } : m));
                                      setMeetingPoints(updated);
                                    }}
                                    className="w-full rounded-lg border border-gray-200 bg-white p-2.5 sm:p-[10px] text-gray-900 focus:ring-2 focus:ring-blue-500 focus:outline-none text-sm"
                                  >
                                    <option value="active">Active</option>
                                    <option value="not-active">Not Active</option>
                                  </select>
                                </div>

                                {/* Delete Button */}
                                <div className="flex flex-col gap-1">
                                  <label className="text-sm font-medium opacity-0 sm:opacity-0 hidden sm:block">Action</label>
                                  <div onClick={() => onDeleteMeetingPoint(index)} className={`bg-[#FFE2E2] p-2.5 rounded-lg ${meetingPoints?.length === 1 ? "cursor-not-allowed opacity-50" : "cursor-pointer hover:bg-[#FFC2C2] transition-colors"}`}>
                                    <Trash color="#FF3D00" size={18} />
                                  </div>
                                </div>
                              </div>
                            </div>
                          </div>
                        </div>
                      );
                    })}

                    {/* Add Meeting Point Button */}
                    <button onClick={addMeetingPoint} className="w-full sm:w-auto mt-4 flex items-center justify-center gap-2 py-3 px-4 text-[#0097D8] border border-[#0097D8] rounded-lg hover:bg-blue-50 transition-colors text-sm">
                      <img src="/images/icons/plus.svg" alt="plus" className="w-4 h-4" />
                      Tambah Meeting Point
                    </button>
                  </div>

                  {/* Footer */}
                  <div className="flex justify-end mt-6">
                    <button onClick={onSaveMeetingPoints} className="w-full sm:w-auto bg-[#F98500] px-6 py-3 text-white rounded-lg flex items-center justify-center gap-2 hover:bg-[#E07700] transition-colors text-sm">
                      Simpan
                    </button>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>
    </>
  );
}
