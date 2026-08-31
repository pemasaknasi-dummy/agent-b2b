import { Dialog, Transition } from "@headlessui/react";
import { X } from "lucide-react";
import { Fragment, useEffect, useRef, useState } from "react";
import { TextInput } from "../../../components/form-input/text-input";
import { useForm } from "react-hook-form";
import { Select } from "../../../components/form-input/dropdown";
import { getSession } from "../../../utils/session";
import { API_URL } from "../../../constants/constants";
import toast from "react-hot-toast";
import { QueryObserverResult, RefetchOptions } from "@tanstack/react-query";
import Button from "../../../components/ui/button/Button";
import { Crew } from "../type";

interface CrewFormModalProps {
  isOpen: boolean;
  handleCloseModal: () => void;
  selectedCrew: any;
  refetch: (
    options?: RefetchOptions
  ) => Promise<QueryObserverResult<unknown, Error>>;
  seeOnly: boolean;
}

interface SelectProps {
  id: string;
  label: string;
}

export const CrewFormModal = ({
  isOpen,
  selectedCrew,
  handleCloseModal,
  refetch,
  seeOnly,
}: CrewFormModalProps) => {
  const [selectedType, setSelectedType] = useState<SelectProps | null>(null);
  const [photo, setPhoto] = useState<string | File>(selectedCrew?.photo || "");
  const {
    setValue,
    handleSubmit,
    watch,
    control,
    formState: { errors: _errors },
    reset,
  } = useForm<Crew>({
    defaultValues: {
      id: selectedCrew?.id || undefined,
      name: selectedCrew?.name || "",
      email: selectedCrew?.email || "",
      phone: selectedCrew?.phone || "",
      type: selectedCrew?.type || null,
      photo: selectedCrew?.photo || "",
    },
  });
  const fileInputRef = useRef<HTMLInputElement>(null);
  const isEditMode = Object.keys(selectedCrew).length > 0;
  const [isSubmitting, setIsSubmitting] = useState(false);
  const teamStatusOption = [
    { id: "Internal", label: "Internal" },
    { id: "Vendor", label: "Vendor" },
  ];

  useEffect(() => {
    if (isOpen && isEditMode && selectedCrew) {
      // Mode Edit
      const typeObj = {
        id: selectedCrew.type,
        label: selectedCrew.type,
      };

      reset({
        id: selectedCrew?.id || undefined,
        name: selectedCrew?.name || "",
        email: selectedCrew?.email || "",
        phone: selectedCrew?.phone || "",
        type: typeObj,
        photo: selectedCrew?.photo || "",
      });

      setPhoto(selectedCrew?.photo);
      setSelectedType(typeObj);
    }

    if (!isOpen) {
      // close modal reset
      reset({
        id: undefined,
        name: "",
        email: "",
        phone: "",
        type: undefined,
        photo: "",
      });

      setTimeout(() => {
        setValue("type", undefined);
      }, 0);

      setPhoto("");
      setSelectedType(null);
    }
  }, [isOpen, isEditMode, selectedCrew, reset]);

  const handlePhotoClick = () => {
    fileInputRef.current?.click();
  };

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setPhoto(file);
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

    const data = await res.json();
    if (!res.ok) {
      throw new Error(data?.message || "Upload failed");
    }
    return data.url; // uploaded image URL
  };

  const onSubmit = async () => {
    setIsSubmitting(true);
    try {
      // Upload image only if it's a new file
      const uploadedPhotoUrl = await uploadImage(photo);

      const url = isEditMode
        ? `${API_URL}/crews/${selectedCrew?.id}`
        : `${API_URL}/crews`;
      const method = isEditMode ? "PUT" : "POST";

      const payload = {
        name: watch("name"),
        phone: watch("phone"),
        email: watch("email"),
        type: selectedType?.id,
        photo: uploadedPhotoUrl,
        statusPublish: "published",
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
        toast.success(`Berhasil menyimpan crew`, {
          position: "top-center",
        });
        setTimeout(() => {
          handleCloseModal();
          refetch();
        }, 1000);
      } else {
        toast.error(
          data?.error ??
            `Gagal ${isEditMode ? "mengupdate" : "membuat"} data crew`,
          {
            position: "top-center",
          }
        );
      }
    } catch (err: any) {
      toast.error(err.message || "Gagal mengupload foto atau menyimpan data", {
        position: "top-center",
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <Transition appear show={isOpen} as={Fragment}>
      <Dialog as="div" className="relative z-50" onClose={handleCloseModal}>
        <Transition.Child
          as={Fragment}
          enter="ease-out duration-300"
          enterFrom="opacity-0"
          enterTo="opacity-100"
          leave="ease-in duration-200"
          leaveFrom="opacity-100"
          leaveTo="opacity-0"
        >
          <div className="fixed inset-0 bg-black/25" />
        </Transition.Child>

        <div className="fixed inset-0 overflow-y-auto">
          <div className="flex min-h-full items-center justify-center p-4 text-center">
            <Transition.Child
              as={Fragment}
              enter="ease-out duration-300"
              enterFrom="opacity-0 scale-95"
              enterTo="opacity-100 scale-100"
              leave="ease-in duration-200"
              leaveFrom="opacity-100 scale-100"
              leaveTo="opacity-0 scale-95"
            >
              <Dialog.Panel className="w-full max-w-2xl transform rounded-2xl bg-white p-6 text-left align-middle shadow-xl transition-all">
                <Dialog.Title>
                  <div className="flex justify-between items-center">
                    <h2 className="font-bold text-[20px]">
                      {isEditMode ? "Edit Crew" : "Tambah Crew"}
                    </h2>
                    <X className="cursor-pointer" onClick={handleCloseModal} />
                  </div>
                </Dialog.Title>

                <div className="mt-4 space-y-4">
                  <div className="flex flex-col items-center gap-1 justify-center my-4">
                    {photo ? (
                      <img
                        src={
                          typeof photo === "string"
                            ? photo
                            : URL.createObjectURL(photo)
                        }
                        className="w-24 h-24 rounded-full object-cover"
                      />
                    ) : (
                      <div className="bg-gray-300 w-24 h-24 rounded-full" />
                    )}

                    {!seeOnly && (
                      <div
                        className="underline text-blue-500 cursor-pointer"
                        onClick={handlePhotoClick}
                      >
                        Edit Foto
                      </div>
                    )}

                    <input
                      type="file"
                      accept="image/*"
                      ref={fileInputRef}
                      className="hidden"
                      onChange={handleFileChange}
                    />
                  </div>

                  <div className="space-y-4">
                    <TextInput
                      name="name"
                      type="text"
                      control={control}
                      label="Nama Crew"
                      placeholder="Masukkan nama crew"
                      value={watch("name")}
                      required
                      rules={{
                        required: "Nama crew harus diisi",
                      }}
                      disabled={seeOnly}
                    />
                    <TextInput
                      name="phone"
                      type="text"
                      control={control}
                      label="Nomor Handphone"
                      placeholder="Masukkan nomor handphone"
                      value={watch("phone")}
                      required
                      rules={{
                        required: "Nomor handphone harus diisi",
                      }}
                      disabled={seeOnly}
                    />
                    <TextInput
                      name="email"
                      type="text"
                      control={control}
                      label="Alamat Email"
                      placeholder="Masukkan alamat email"
                      rules={{
                        pattern: {
                          value: /^[^\s@]+@[^\s@]+\.[^\s@]+$/, // regex email
                          message: "Format email tidak valid",
                        },
                      }}
                      disabled={seeOnly}
                    />
                    <Select
                      value={selectedType}
                      name="type"
                      control={control}
                      label="Team Status"
                      placeholder="Pilih team status"
                      options={teamStatusOption}
                      onChangeExtra={(val) => setSelectedType(val)}
                      required
                      rules={
                        !isEditMode
                          ? { required: "Team status harus diisi" }
                          : {}
                      }
                      disabled={seeOnly}
                    />
                  </div>
                </div>

                {!seeOnly && (
                  <div className="mt-8 flex justify-end">
                    <Button
                      variant="primary"
                      onClick={handleSubmit(onSubmit)}
                      loading={isSubmitting}
                      loadingText={
                        isEditMode ? "Menyimpan..." : "Menambahkan..."
                      }
                    >
                      {isEditMode ? "Simpan" : "Tambahkan"}
                    </Button>
                  </div>
                )}
              </Dialog.Panel>
            </Transition.Child>
          </div>
        </div>
      </Dialog>
    </Transition>
  );
};
