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

interface UserFormModalProps {
  isOpen: boolean;
  handleCloseModal: () => void;
  selectedUser: any;
  refetch: (
    options?: RefetchOptions
  ) => Promise<QueryObserverResult<unknown, Error>>;
  seeOnly: boolean;
}

interface SelectProps {
  id: string;
  label: string;
}

export const UserFormModal = ({
  isOpen,
  selectedUser,
  handleCloseModal,
  refetch,
  seeOnly,
}: UserFormModalProps) => {
  const [selectedRole, setSelectedRole] = useState<SelectProps | null>(null);
  const [photo, setPhoto] = useState<string | File>(selectedUser?.photo || "");
  const [showPassword, setShowPassword] = useState(false);

  const {
    setValue,
    handleSubmit,
    watch,
    control,
    formState: { errors: _errors },
    reset,
  } = useForm<any>({
    defaultValues: {
      id: selectedUser?.id || undefined,
      name: selectedUser?.name || "",
      email: selectedUser?.email || "",
      role: selectedUser?.roleId || undefined,
      photo: selectedUser?.photo || "",
    },
  });
  const fileInputRef = useRef<HTMLInputElement>(null);
  const isEditMode = Object.keys(selectedUser).length > 0;
  const [isSubmitting, setIsSubmitting] = useState(false);
  const roleOption = [
    { id: "1", label: "Super Admin" },
    { id: "2", label: "Chief Executive Officer" },
    { id: "3", label: "Chief Marketing Officer" },
    { id: "4", label: "Chief Sales Officer" },
    { id: "5", label: "Supervisor Travel Consultant" },
    { id: "6", label: "Travel Consultant" },
    { id: "7", label: "Chief Operational Officer" },
    { id: "9", label: "Chief Finance Officer" },
  ];

  useEffect(() => {
    if (isOpen && isEditMode && selectedUser) {
      // Mode Edit
      const roleObj = selectedUser?.role
      ? {
          id: String(selectedUser.role.id),
          label:
            roleOption?.find((r) => Number(r.id) === selectedUser.role?.id)
              ?.label ?? "",
        }
      : null;

      reset({
        id: selectedUser?.id || undefined,
        name: selectedUser?.name || "",
        email: selectedUser?.email || "",
        role: roleObj,
        photo: selectedUser?.photo || "",
      });

      setPhoto(selectedUser?.photo);
      setSelectedRole(roleObj);
    }

    if (!isOpen) {
      // close modal reset
      reset({
        id: undefined,
        name: "",
        email: "",
        role: undefined,
        photo: "",
      });

      setTimeout(() => {
        setValue("role", undefined);
      }, 0);

      setPhoto("");
      setSelectedRole(null);
    }
  }, [isOpen, isEditMode, selectedUser, reset]);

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
    if (typeof img === "string" || img === null) return img; // already a URL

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
        ? `${API_URL}/users/internal/${selectedUser?.id}`
        : `${API_URL}/auth/register-internal`;
      const method = isEditMode ? "PUT" : "POST";

      const payload = {
        name: watch("name"),
        email: watch("email"),
        role: Number(selectedRole?.id),
        photo: uploadedPhotoUrl,
      };

      if (!isEditMode) {
        Object.assign(payload, {
          password: watch("password"),
        });
      }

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
        toast.success(`Berhasil menyimpan user`, {
          position: "top-center",
        });
        setTimeout(() => {
          handleCloseModal();
          refetch();
        }, 1000);
      } else {
        toast.error(
          data?.error ??
            `Gagal ${isEditMode ? "mengupdate" : "membuat"} data user`,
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
                      {isEditMode ? "Edit User" : "Tambah User"}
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
                      label="Nama User"
                      placeholder="Masukkan nama user"
                      value={watch("name")}
                      required
                      rules={{
                        required: "Nama user harus diisi",
                      }}
                      disabled={seeOnly}
                    />
                    <TextInput
                      name="email"
                      type="text"
                      control={control}
                      label="Alamat Email"
                      placeholder="Masukkan alamat email"
                      value={watch("email")}
                      required
                      rules={{
                        required: "Email harus diisi",
                        pattern: {
                          value: /^[^\s@]+@[^\s@]+\.[^\s@]+$/, // regex email
                          message: "Format email tidak valid",
                        },
                      }}
                      disabled={seeOnly}
                    />

                    {!isEditMode && (
                      <div className="relative">
                        <TextInput
                          name="password"
                          type={showPassword ? "text" : "password"}
                          control={control}
                          label="Password"
                          placeholder="Masukkan password"
                          value={watch("password")}
                          required
                          rules={{
                            required: "Password harus diisi",
                          }}
                          showPassword={showPassword}
                          setShowPassword={setShowPassword}
                          disabled={seeOnly}
                        />
                      </div>
                    )}
                    <Select
                      value={selectedRole}
                      name="role"
                      control={control}
                      label="Role"
                      placeholder="Pilih role"
                      options={roleOption}
                      onChangeExtra={(val) => setSelectedRole(val)}
                      required
                      rules={
                        !isEditMode
                          ? { required: "Role harus diisi" }
                          : {}
                      }
                      disabled={isEditMode || seeOnly}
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
