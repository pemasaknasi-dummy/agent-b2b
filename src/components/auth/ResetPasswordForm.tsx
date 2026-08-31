import { useState, useEffect } from "react";
import { useSearchParams, useNavigate, Link } from "react-router-dom";
import { EyeCloseIcon, EyeIcon } from "../../icons";
import Form from "../form/Form";
import z from "zod";
import { SubmitHandler, useFormContext } from "react-hook-form";
import toast from "react-hot-toast";
import { resetPasswordByToken } from "../../services/auth/reset-password";

const resetPasswordSchema = z
  .object({
    password: z.string().min(6, "Kata sandi minimal 6 karakter"),
    confirmPassword: z.string().min(6, "Konfirmasi kata sandi minimal 6 karakter"),
  })
  .refine((data) => data.password === data.confirmPassword, {
    message: "Kata sandi tidak cocok",
    path: ["confirmPassword"],
  });

type ResetPasswordSchema = z.infer<typeof resetPasswordSchema>;

function ResetPasswordFields({ isSuccess }: { isSuccess: boolean }) {
  const {
    register,
    formState: { errors, isSubmitting },
  } = useFormContext<ResetPasswordSchema>();

  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);

  if (isSuccess) {
    return (
      <div className="text-center py-2">
        <div className="w-16 h-16 bg-green-100 text-green-500 rounded-full flex items-center justify-center mx-auto mb-5">
          <svg className="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
        </div>
        <h2 className="text-2xl font-bold text-gray-900 mb-3">Berhasil Diperbarui!</h2>
        <p className="text-sm text-gray-600 mb-8 leading-relaxed">
          Kata sandi Anda telah berhasil diganti. Sekarang Anda sudah bisa masuk kembali ke portal menggunakan kata sandi yang baru.
        </p>

        <Link
          to="/login"
          className="w-full bg-[#25A6DD] hover:bg-blue-600 text-white font-bold py-3.5 px-4 rounded-xl shadow-md hover:shadow-lg transition-all duration-200 flex items-center justify-center gap-2"
        >
          Masuk ke Portal Sekarang
        </Link>
      </div>
    );
  }

  return (
    <div className="space-y-5">
      {/* New Password */}
      <div>
        <label htmlFor="new-password" className="block text-sm font-semibold text-gray-700 mb-1.5">
          Kata Sandi Baru <span className="text-red-500">*</span>
        </label>
        <div className="relative">
          <input
            id="new-password"
            type={showPassword ? "text" : "password"}
            placeholder="Masukkan kata sandi baru"
            {...register("password")}
            className="w-full pl-4 pr-10 py-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:bg-white focus:outline-none focus:ring-2 focus:ring-[#25A6DD]/20 focus:border-[#25A6DD] transition-all"
          />
          <button
            type="button"
            onClick={() => setShowPassword(!showPassword)}
            className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600 focus:outline-none p-1"
          >
            {showPassword ? (
              <EyeIcon className="fill-gray-500 size-5" />
            ) : (
              <EyeCloseIcon className="fill-gray-500 size-5" />
            )}
          </button>
        </div>
        {errors["password"] && (
          <span className="text-red-500 text-xs mt-1 block">
            {errors["password"].message}
          </span>
        )}
      </div>

      {/* Confirm Password */}
      <div>
        <label htmlFor="confirm-password" className="block text-sm font-semibold text-gray-700 mb-1.5">
          Ulangi Kata Sandi Baru <span className="text-red-500">*</span>
        </label>
        <div className="relative">
          <input
            id="confirm-password"
            type={showConfirmPassword ? "text" : "password"}
            placeholder="Ketik ulang kata sandi baru"
            {...register("confirmPassword")}
            className="w-full pl-4 pr-10 py-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:bg-white focus:outline-none focus:ring-2 focus:ring-[#25A6DD]/20 focus:border-[#25A6DD] transition-all"
          />
          <button
            type="button"
            onClick={() => setShowConfirmPassword(!showConfirmPassword)}
            className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600 focus:outline-none p-1"
          >
            {showConfirmPassword ? (
              <EyeIcon className="fill-gray-500 size-5" />
            ) : (
              <EyeCloseIcon className="fill-gray-500 size-5" />
            )}
          </button>
        </div>
        {errors["confirmPassword"] && (
          <span className="text-red-500 text-xs mt-1 block">
            {errors["confirmPassword"].message}
          </span>
        )}
      </div>

      <button
        type="submit"
        disabled={isSubmitting}
        className="w-full bg-[#25A6DD] hover:bg-blue-600 text-white font-bold py-3.5 px-4 rounded-xl shadow-md hover:shadow-lg transition-all duration-200 flex items-center justify-center gap-2 mt-4 disabled:opacity-70 disabled:cursor-not-allowed"
      >
        {isSubmitting ? (
          <>
            <svg className="animate-spin -ml-1 mr-2 h-5 w-5 text-white" fill="none" viewBox="0 0 24 24">
              <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
              <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            Menyimpan...
          </>
        ) : (
          <>
            Simpan Kata Sandi Baru
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4" />
            </svg>
          </>
        )}
      </button>
    </div>
  );
}

export default function ResetPasswordForm() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get("token");
  const navigate = useNavigate();
  const [isSuccess, setIsSuccess] = useState(false);

  useEffect(() => {
    if (!token) {
      toast.error("Token tidak ditemukan atau tidak valid");
      navigate("/login");
    }
  }, [token, navigate]);

  const onSubmit: SubmitHandler<ResetPasswordSchema> = async (formData) => {
    if (!token) return;
    try {
      await resetPasswordByToken({ token, newPassword: formData.password });
      setIsSuccess(true);
      toast.success("Kata sandi berhasil diperbarui");
    } catch (error: any) {
      const errorMsg = error?.response?.data?.error || error?.message || "Gagal mereset kata sandi";
      toast.error(errorMsg);
    }
  };

  return (
    <div className="w-full">
      {!isSuccess && (
        <div className="text-center mb-8">
          <div className="w-14 h-14 bg-[#e9f6fc] text-[#25A6DD] rounded-full flex items-center justify-center mx-auto mb-4">
            <svg className="w-7 h-7" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M15 7a2 2 0 012 2m4 0a6 6 0 01-7.743 5.743L11 17H9v2H7v2H4a1 1 0 01-1-1v-2.586a1 1 0 01.293-.707l5.964-5.964A6 6 0 0121 9z" />
            </svg>
          </div>
          <h2 className="text-2xl font-bold text-gray-900 mb-2">Buat Kata Sandi Baru</h2>
          <p className="text-sm text-gray-500">
            Silakan masukkan kata sandi baru yang mudah Anda ingat, namun aman dan sulit ditebak.
          </p>
        </div>
      )}

      <Form schema={resetPasswordSchema} onSubmit={onSubmit}>
        <ResetPasswordFields isSuccess={isSuccess} />
      </Form>
    </div>
  );
}
