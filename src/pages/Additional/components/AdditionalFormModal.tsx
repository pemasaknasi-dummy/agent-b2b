import { Dialog, Transition } from "@headlessui/react";
import { QueryObserverResult, RefetchOptions } from "@tanstack/react-query";
import { Fragment } from "react/jsx-runtime";
import { X } from "lucide-react";
import { TextInput } from "../../../components/form-input/text-input";
import { useForm } from "react-hook-form";
import { useEffect, useState } from "react";
import { Select } from "../../../components/form-input/dropdown";
import { API_URL } from "../../../constants/constants";
import toast from "react-hot-toast";
import { getSession } from "../../../utils/session";
import Button from "../../../components/ui/button/Button";
import { Additional } from "../type";

interface Props {
  isOpen: boolean;
  handleCloseModal: () => void;
  selectedAdditional: Partial<Additional>;
  refetch: (options?: RefetchOptions) => Promise<QueryObserverResult<unknown, Error>>;
  seeOnly: boolean;
}

interface SelectProps {
  id: string;
  label: string;
}

export const AdditionalFormModal = ({ isOpen, selectedAdditional, handleCloseModal, refetch, seeOnly }: Props) => {
  const {
    handleSubmit,
    watch,
    control,
    reset,
    formState: { errors: _errors },
  } = useForm<Additional>({
    defaultValues: {
      id: selectedAdditional?.id || undefined,
      name: selectedAdditional?.name || "",
      unit: selectedAdditional?.unit || undefined,
    },
  });

  const isEditMode = Object.keys(selectedAdditional).length > 0;

  // STATE Unit
  const [selectUnit, setSelectUnit] = useState<SelectProps | null>(null);
  const [isSubmitting, setIsSubmitting] = useState(false);

  const units = ["Pcs", "Pax", "Room", "Malam", "Room / 2 malam", "Unit", "Room / Malam", "Room / Night", "/ Koper", "/ Pax/day", "/ Pax/jam", "Mobil", "Day"];

  const handleClose = () => {
    reset();
    if (!isEditMode) {
      setSelectUnit(null);
    }
    handleCloseModal();
  };

  const onSubmit = async () => {
    setIsSubmitting(true);
    try {
      const url = isEditMode ? `${API_URL}/additionals/${selectedAdditional.id}` : `${API_URL}/additionals`;

      const method = isEditMode ? "PATCH" : "POST";

      const payload = {
        name: watch("name"),
        unit: selectUnit?.label,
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
        toast.success(`Berhasil menyimpan additional`, {
          position: "top-center",
        });
        setTimeout(() => {
          handleClose();
          refetch();
        }, 1000);
      } else {
        toast.error(data?.error ?? `Gagal ${isEditMode ? "mengupdate" : "membuat"} data additional`, {
          position: "top-center",
        });
      }
    } catch (error) {
      console.error("modal additional error: ", error);
      toast.error(`Gagal ${isEditMode ? "mengupdate" : "membuat"} data additional`, {
        position: "top-center",
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  useEffect(() => {
    if (selectedAdditional) {
      reset({
        id: selectedAdditional?.id || undefined,
        name: selectedAdditional?.name || "",
        unit: selectedAdditional?.unit || undefined,
      });

      setSelectUnit(selectedAdditional.unit ? { id: selectedAdditional.unit, label: selectedAdditional.unit } : null);
    } else {
      reset({
        id: undefined,
        name: "",
        unit: undefined,
      });
      setSelectUnit(null);
    }
  }, [selectedAdditional, reset]);

  return (
    <Transition appear show={isOpen} as={Fragment}>
      <Dialog as="div" className="relative z-50" onClose={handleCloseModal}>
        <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0" enterTo="opacity-100" leave="ease-in duration-200" leaveFrom="opacity-100" leaveTo="opacity-0">
          <div className="fixed inset-0 bg-black/25" />
        </Transition.Child>

        <div className="fixed inset-0 overflow-y-auto px-2">
          <div className="flex min-h-full items-center justify-center p-2 sm:p-4 text-center">
            <Transition.Child as={Fragment} enter="ease-out duration-300" enterFrom="opacity-0 scale-95" enterTo="opacity-100 scale-100" leave="ease-in duration-200" leaveFrom="opacity-100 scale-100" leaveTo="opacity-0 scale-95">
              <Dialog.Panel className="w-full sm:w-3/4 md:w-1/2 lg:w-1/3 xl:w-1/4 max-w-2xl transform rounded-2xl bg-white p-4 sm:p-6 text-left align-middle shadow-xl transition-all">
                {/* Header */}
                <Dialog.Title>
                  <div className="flex justify-between items-center">
                    <h2 className="font-bold text-lg sm:text-[20px]">{isEditMode ? "Detail item tambahan" : "Buat item tambahan baru"}</h2>
                    <X className="cursor-pointer w-5 h-5 sm:w-6 sm:h-6 hover:bg-gray-100 rounded-full p-1 transition-colors" onClick={handleClose} />
                  </div>
                </Dialog.Title>

                {/* Form Fields */}
                <div className="space-y-4 mt-3">
                  {/* NAME */}
                  <TextInput
                    name="name"
                    type="text"
                    control={control}
                    label="Nama Additional"
                    placeholder="Masukkan nama item"
                    value={watch("name")}
                    required
                    rules={{
                      required: "Name additional harus diisi",
                    }}
                    disabled={seeOnly}
                  />

                  {/* Unit / Satuan */}
                  <Select
                    key={watch("id")}
                    value={selectUnit ?? (watch("unit") ? { id: watch("unit"), label: watch("unit") } : null)}
                    name="type"
                    control={control}
                    label="Satuan"
                    placeholder="Pilih satuan"
                    options={units.map((u) => ({
                      id: u,
                      label: u,
                    }))}
                    required
                    onChangeExtra={(val) => setSelectUnit(val)}
                    rules={!isEditMode ? { required: "Satuan harus diisi" } : {}}
                    disabled={seeOnly}
                  />
                </div>

                {/* Action Buttons */}
                {!seeOnly && (
                  <div className="mt-6 sm:mt-8 flex justify-end">
                    <Button variant="black" onClick={handleSubmit(onSubmit)} loading={isSubmitting} loadingText={isEditMode ? "Menyimpan..." : "Menambahkan..."} className="w-full sm:w-auto justify-center">
                      {isEditMode ? "Simpan Perubahan" : "Tambahkan"}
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
