import { useState } from "react";
import { useForm } from "react-hook-form";
import toast from "react-hot-toast";
import PageMeta from "../../components/common/PageMeta";
import PageTitle from "../../components/common/PageTitle";
import Button from "../../components/ui/button/Button";
import { useAuth } from "../../context/AuthContext";
import { API_URL } from "../../constants/constants";
import { EyeCloseIcon, EyeIcon } from "../../icons";

const passwordRegex = /^(?=.*[\d\W]).{8,}$/;

type ChangePasswordForm = {
  currentPassword: string;
  newPassword: string;
  confirmPassword: string;
};

export default function ChangePassword() {
  const { fetchWithAuth } = useAuth();
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [showCurrent, setShowCurrent] = useState(false);
  const [showNew, setShowNew] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);

  const {
    register,
    handleSubmit,
    watch,
    reset,
    formState: { errors },
  } = useForm<ChangePasswordForm>({
    defaultValues: {
      currentPassword: "",
      newPassword: "",
      confirmPassword: "",
    },
    mode: "onChange",
  });

  const onSubmit = async (values: ChangePasswordForm) => {
    setIsSubmitting(true);

    try {
      const res = await fetchWithAuth(
        `${API_URL}/auth/agent/reset-password`,
        {
          method: "PUT",
          headers: {
            Accept: "application/json",
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            oldPassword: values.currentPassword,
            newPassword: values.newPassword,
          }),
        }
      );

      const data = await res.json();

      if (!res.ok) {
        throw new Error(
          data?.error || data?.message || "Gagal mengubah password"
        );
      }

      toast.success("Password berhasil diubah", { position: "top-center" });
      reset();
    } catch (error: any) {
      toast.error(error?.message || "Gagal mengubah password", {
        position: "top-center",
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <>
      <PageMeta title="Ganti Password" description="Ganti password akun" />

      <div className="bg-white p-4 md:p-6 rounded-2xl border border-gray-200 shadow-theme-xs">
        <PageTitle pageTitle="Ganti Password" hasBack backUrl="/" />

        <form
          className="space-y-5 max-w-xl mt-2"
          onSubmit={handleSubmit(onSubmit)}
        >
          <div className="flex flex-col gap-1">
            <label
              className="text-[14px] font-medium"
              htmlFor="currentPassword"
            >
              Password Saat Ini
            </label>
            <div className="relative">
              <input
                id="currentPassword"
                type={showCurrent ? "text" : "password"}
                autoComplete="off"
                className={`w-full bg-gray-50 border rounded-[8px] p-[10px] text-[14px] focus:outline-none placeholder:text-[#9A9A9A] ${
                  errors.currentPassword ? "border-red-500" : "border-gray-200"
                }`}
                placeholder="Masukkan password saat ini password"
                {...register("currentPassword", {
                  required: "Password saat ini wajib diisi",
                })}
              />
              <span
                onClick={() => setShowCurrent((prev) => !prev)}
                className="absolute z-30 -translate-y-1/2 cursor-pointer right-4 top-1/2 text-gray-500"
              >
                {!showCurrent ? (
                  <EyeCloseIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                ) : (
                  <EyeIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                )}
              </span>
            </div>
            {errors.currentPassword && (
              <span className="text-red-500 text-sm">
                {errors.currentPassword.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1">
            <label className="text-[14px] font-medium" htmlFor="newPassword">
              Password Baru
            </label>
            <div className="relative">
              <input
                id="newPassword"
                type={showNew ? "text" : "password"}
                autoComplete="off"
                className={`w-full bg-gray-50 border rounded-[8px] p-[10px] text-[14px] focus:outline-none placeholder:text-[#9A9A9A] ${
                  errors.newPassword ? "border-red-500" : "border-gray-200"
                }`}
                placeholder="Masukkan password baru"
                {...register("newPassword", {
                  required: "Password baru wajib diisi",
                  minLength: {
                    value: 8,
                    message: "Password minimal 8 karakter",
                  },
                  validate: {
                    notSameAsOld: (value: string) =>
                      value !== watch("currentPassword") ||
                      "Password baru tidak boleh sama dengan password lama",
                    pattern: (value: string) =>
                      passwordRegex.test(value) ||
                      "Minimal 8 karakter dan harus ada angka atau simbol",
                  },
                })}
              />
              <span
                onClick={() => setShowNew((prev) => !prev)}
                className="absolute z-30 -translate-y-1/2 cursor-pointer right-4 top-1/2 text-gray-500"
              >
                {!showNew ? (
                  <EyeCloseIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                ) : (
                  <EyeIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                )}
              </span>
            </div>
            {errors.newPassword && (
              <span className="text-red-500 text-sm">
                {errors.newPassword.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1">
            <label
              className="text-[14px] font-medium"
              htmlFor="confirmPassword"
            >
              Konfirmasi Password Baru
            </label>
            <div className="relative">
              <input
                id="confirmPassword"
                type={showConfirm ? "text" : "password"}
                autoComplete="off"
                className={`w-full bg-gray-50 border rounded-[8px] p-[10px] text-[14px] focus:outline-none placeholder:text-[#9A9A9A] ${
                  errors.confirmPassword ? "border-red-500" : "border-gray-200"
                }`}
                placeholder="Masukkan ulang password baru"
                {...register("confirmPassword", {
                  required: "Konfirmasi password wajib diisi",
                  validate: (value: string) =>
                    value === watch("newPassword") ||
                    "Konfirmasi password tidak sama",
                })}
              />
              <span
                onClick={() => setShowConfirm((prev) => !prev)}
                className="absolute z-30 -translate-y-1/2 cursor-pointer right-4 top-1/2 text-gray-500"
              >
                {!showConfirm ? (
                  <EyeCloseIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                ) : (
                  <EyeIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                )}
              </span>
            </div>
            {errors.confirmPassword && (
              <span className="text-red-500 text-sm">
                {errors.confirmPassword.message}
              </span>
            )}
          </div>

          <div className="flex items-center gap-3 pt-2">
            <Button
              type="submit"
              size="sm"
              loading={isSubmitting}
              loadingText="Menyimpan..."
            >
              Ubah password
            </Button>
            <Button
              type="button"
              size="sm"
              variant="outline"
              onClick={() => reset()}
              disabled={isSubmitting}
            >
              Reset
            </Button>
          </div>
        </form>
      </div>
    </>
  );
}
