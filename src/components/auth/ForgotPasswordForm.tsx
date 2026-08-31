import { useState, useEffect, useRef } from "react";
import { Link, useNavigate } from "react-router-dom";
import z from "zod";
import Form from "../form/Form";
import { SubmitHandler, useFormContext } from "react-hook-form";
import {
  forgotPasswordAgent,
  verifyOtpAgent,
  resetPasswordWithOtpAgent,
} from "../../services/auth/forgot-password";
import { EyeCloseIcon, EyeIcon } from "../../icons";
import toast from "react-hot-toast";

// --- Step 1 Schema: Email ---
const emailSchema = z.object({
  email: z.string().min(1, "Alamat email wajib diisi").email("Format email tidak valid"),
});
type EmailSchema = z.infer<typeof emailSchema>;

// --- Step 3 Schema: New Password ---
const newPasswordSchema = z
  .object({
    password: z.string().min(6, "Kata sandi minimal 6 karakter"),
    confirmPassword: z.string().min(6, "Konfirmasi kata sandi minimal 6 karakter"),
  })
  .refine((data) => data.password === data.confirmPassword, {
    message: "Kata sandi tidak cocok",
    path: ["confirmPassword"],
  });
type NewPasswordSchema = z.infer<typeof newPasswordSchema>;

export default function ForgotPasswordForm() {
  const navigate = useNavigate();
  const [step, setStep] = useState<1 | 2 | 3 | 4>(1);
  const [email, setEmail] = useState("");
  const [otp, setOtp] = useState(["", "", "", "", "", ""]);
  const [resendTimer, setResendTimer] = useState(0);
  const [isVerifyingOtp, setIsVerifyingOtp] = useState(false);
  const [isResendingOtp, setIsResendingOtp] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);

  const otpInputsRef = useRef<(HTMLInputElement | null)[]>([]);

  // Countdown timer for Resend OTP
  useEffect(() => {
    let interval: NodeJS.Timeout;
    if (resendTimer > 0) {
      interval = setInterval(() => {
        setResendTimer((prev) => prev - 1);
      }, 1000);
    }
    return () => clearInterval(interval);
  }, [resendTimer]);

  // Handle Step 1: Submit Email
  const handleEmailSubmit: SubmitHandler<EmailSchema> = async (data) => {
    try {
      await forgotPasswordAgent(data.email);
      setEmail(data.email);
      setStep(2);
      setResendTimer(60);
      toast.success("Kode OTP berhasil dikirim ke email Anda");
    } catch (error: any) {
      const errorMsg = error?.response?.data?.error || error?.message || "Gagal mengirim OTP";
      toast.error(errorMsg);
    }
  };

  // Handle Resend OTP
  const handleResendOtp = async () => {
    if (resendTimer > 0 || !email || isResendingOtp) return;
    setIsResendingOtp(true);
    try {
      await forgotPasswordAgent(email);
      setResendTimer(60);
      toast.success("Kode OTP baru telah dikirim");
    } catch (error: any) {
      const errorMsg = error?.response?.data?.error || error?.message || "Gagal mengirim OTP";
      toast.error(errorMsg);
    } finally {
      setIsResendingOtp(false);
    }
  };

  // Handle Step 2: Single OTP digit change
  const handleOtpChange = (index: number, value: string) => {
    if (!/^\d*$/.test(value)) return;

    const newOtp = [...otp];
    newOtp[index] = value.slice(-1);
    setOtp(newOtp);

    // Auto-focus next input
    if (value && index < 5) {
      otpInputsRef.current[index + 1]?.focus();
    }
  };

  const handleOtpKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Backspace" && !otp[index] && index > 0) {
      otpInputsRef.current[index - 1]?.focus();
    }
  };

  const handleOtpPaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
    e.preventDefault();
    const pastedData = e.clipboardData.getData("text").replace(/\D/g, "").slice(0, 6);
    if (pastedData.length > 0) {
      const newOtp = [...otp];
      for (let i = 0; i < pastedData.length; i++) {
        newOtp[i] = pastedData[i];
      }
      setOtp(newOtp);
      const nextFocus = Math.min(pastedData.length, 5);
      otpInputsRef.current[nextFocus]?.focus();
    }
  };

  // Handle Step 2: Verify OTP
  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    const fullOtp = otp.join("");
    if (fullOtp.length !== 6) {
      toast.error("Masukkan 6 digit kode OTP");
      return;
    }

    setIsVerifyingOtp(true);
    try {
      await verifyOtpAgent({ email, otp: fullOtp });
      toast.success("Kode OTP terverifikasi");
      setStep(3);
    } catch (error: any) {
      const errorMsg = error?.response?.data?.error || error?.message || "Kode OTP tidak valid";
      toast.error(errorMsg);
    } finally {
      setIsVerifyingOtp(false);
    }
  };

  // Handle Step 3: Submit New Password
  const handlePasswordSubmit: SubmitHandler<NewPasswordSchema> = async (data) => {
    const fullOtp = otp.join("");
    try {
      await resetPasswordWithOtpAgent({
        email,
        otp: fullOtp,
        newPassword: data.password,
      });
      toast.success("Kata sandi berhasil diperbarui");
      setStep(4);
    } catch (error: any) {
      const errorMsg = error?.response?.data?.error || error?.message || "Gagal mereset kata sandi";
      toast.error(errorMsg);
    }
  };

  return (
    <div className="w-full">
      {/* ========================================================= */}
      {/* STEP 1: INPUT EMAIL                                       */}
      {/* ========================================================= */}
      {step === 1 && (
        <>
          <div className="text-center mb-8">
            <div className="w-14 h-14 bg-[#e9f6fc] text-[#25A6DD] rounded-full flex items-center justify-center mx-auto mb-4">
              <svg className="w-7 h-7" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" />
              </svg>
            </div>
            <h2 className="text-2xl font-bold text-gray-900 mb-2">Lupa Kata Sandi?</h2>
            <p className="text-sm text-gray-500">
              Masukkan email yang terdaftar untuk menerima 6-digit kode OTP pemulihan kata sandi.
            </p>
          </div>

          <Form schema={emailSchema} onSubmit={handleEmailSubmit}>
            <Step1Fields />
          </Form>
        </>
      )}

      {/* ========================================================= */}
      {/* STEP 2: INPUT OTP                                         */}
      {/* ========================================================= */}
      {step === 2 && (
        <div className="fade-in">
          <div className="text-center mb-8">
            <div className="w-14 h-14 bg-[#e9f6fc] text-[#25A6DD] rounded-full flex items-center justify-center mx-auto mb-4">
              <svg className="w-7 h-7" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
              </svg>
            </div>
            <h2 className="text-2xl font-bold text-gray-900 mb-2">Masukkan Kode OTP</h2>
            <p className="text-sm text-gray-500">
              Kode OTP 6-digit telah dikirim ke email <strong className="text-gray-900">{email}</strong>.
            </p>
          </div>

          <form onSubmit={handleVerifyOtp} className="space-y-6">
            {/* 6 Digit Inputs */}
            <div className="flex justify-center gap-2 sm:gap-3">
              {otp.map((digit, index) => (
                <input
                  key={index}
                  ref={(el) => { otpInputsRef.current[index] = el; }}
                  type="text"
                  inputMode="numeric"
                  maxLength={1}
                  value={digit}
                  onChange={(e) => handleOtpChange(index, e.target.value)}
                  onKeyDown={(e) => handleOtpKeyDown(index, e)}
                  onPaste={handleOtpPaste}
                  className="w-11 h-13 sm:w-12 sm:h-14 text-center text-xl font-bold bg-gray-50 border border-gray-200 rounded-xl focus:bg-white focus:outline-none focus:ring-2 focus:ring-[#25A6DD]/30 focus:border-[#25A6DD] transition-all"
                />
              ))}
            </div>

            {/* Resend OTP button */}
            <div className="text-center text-sm text-gray-500">
              Belum menerima kode?{" "}
              {isResendingOtp ? (
                <span className="inline-flex items-center gap-1.5 font-semibold text-[#25A6DD] animate-pulse">
                  <svg className="animate-spin h-4 w-4 text-[#25A6DD]" fill="none" viewBox="0 0 24 24">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  Mengirim ulang kode OTP...
                </span>
              ) : resendTimer > 0 ? (
                <span className="font-semibold text-gray-700">
                  Kirim ulang dalam ({resendTimer}s)
                </span>
              ) : (
                <button
                  type="button"
                  disabled={isResendingOtp}
                  onClick={handleResendOtp}
                  className="font-bold text-[#25A6DD] hover:underline disabled:opacity-50 disabled:cursor-not-allowed disabled:no-underline"
                >
                  Kirim Ulang OTP
                </button>
              )}
            </div>

            <button
              type="submit"
              disabled={isVerifyingOtp || otp.join("").length !== 6}
              className="w-full bg-[#25A6DD] hover:bg-blue-600 text-white font-bold py-3.5 px-4 rounded-xl shadow-md hover:shadow-lg transition-all duration-200 flex items-center justify-center gap-2 disabled:opacity-60 disabled:cursor-not-allowed"
            >
              {isVerifyingOtp ? (
                <>
                  <svg className="animate-spin -ml-1 mr-2 h-5 w-5 text-white" fill="none" viewBox="0 0 24 24">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  Memverifikasi...
                </>
              ) : (
                <>
                  Verifikasi OTP
                  <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2.5" d="M14 5l7 7m0 0l-7 7m7-7H3" />
                  </svg>
                </>
              )}
            </button>

            <div className="text-center pt-1">
              <button
                type="button"
                onClick={() => setStep(1)}
                className="text-xs font-semibold text-gray-400 hover:text-gray-600 transition-colors"
              >
                Ubah Alamat Email
              </button>
            </div>
          </form>
        </div>
      )}

      {/* ========================================================= */}
      {/* STEP 3: SET NEW PASSWORD                                  */}
      {/* ========================================================= */}
      {step === 3 && (
        <div className="fade-in">
          <div className="text-center mb-8">
            <div className="w-14 h-14 bg-[#e9f6fc] text-[#25A6DD] rounded-full flex items-center justify-center mx-auto mb-4">
              <svg className="w-7 h-7" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M15 7a2 2 0 012 2m4 0a6 6 0 01-7.743 5.743L11 17H9v2H7v2H4a1 1 0 01-1-1v-2.586a1 1 0 01.293-.707l5.964-5.964A6 6 0 0121 9z" />
              </svg>
            </div>
            <h2 className="text-2xl font-bold text-gray-900 mb-2">Buat Kata Sandi Baru</h2>
            <p className="text-sm text-gray-500">
              Silakan masukkan kata sandi baru yang mudah Anda ingat, namun aman.
            </p>
          </div>

          <Form schema={newPasswordSchema} onSubmit={handlePasswordSubmit}>
            <Step3Fields
              showPassword={showPassword}
              setShowPassword={setShowPassword}
              showConfirmPassword={showConfirmPassword}
              setShowConfirmPassword={setShowConfirmPassword}
            />
          </Form>
        </div>
      )}

      {/* ========================================================= */}
      {/* STEP 4: SUCCESS SCREEN                                    */}
      {/* ========================================================= */}
      {step === 4 && (
        <div className="text-center py-4 fade-in">
          <div className="w-16 h-16 bg-green-100 text-green-500 rounded-full flex items-center justify-center mx-auto mb-5">
            <svg className="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
          </div>
          <h2 className="text-2xl font-bold text-gray-900 mb-3">Berhasil Diperbarui!</h2>
          <p className="text-sm text-gray-600 mb-8 leading-relaxed">
            Kata sandi akun Agent Anda telah berhasil diganti. Sekarang Anda sudah bisa masuk kembali menggunakan kata sandi yang baru.
          </p>

          <button
            type="button"
            onClick={() => navigate("/login")}
            className="w-full bg-[#25A6DD] hover:bg-blue-600 text-white font-bold py-3.5 px-4 rounded-xl shadow-md hover:shadow-lg transition-all duration-200"
          >
            Masuk ke Portal Sekarang
          </button>
        </div>
      )}
    </div>
  );
}

// Subcomponent for Step 1
function Step1Fields() {
  const {
    register,
    formState: { errors, isSubmitting },
  } = useFormContext<EmailSchema>();

  return (
    <div className="space-y-5">
      <div>
        <label htmlFor="reset-email" className="block text-sm font-semibold text-gray-700 mb-1.5">
          Alamat Email <span className="text-red-500">*</span>
        </label>
        <div className="relative">
          <input
            id="reset-email"
            type="email"
            placeholder="contoh: budi@email.com"
            {...register("email")}
            className="w-full pl-4 pr-10 py-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:bg-white focus:outline-none focus:ring-2 focus:ring-[#25A6DD]/20 focus:border-[#25A6DD] transition-all"
          />
          <div className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none">
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />
            </svg>
          </div>
        </div>
        {errors["email"] && (
          <span className="text-red-500 text-xs mt-1 block">
            {errors["email"].message}
          </span>
        )}
      </div>

      <button
        type="submit"
        disabled={isSubmitting}
        className="w-full bg-[#25A6DD] hover:bg-blue-600 text-white font-bold py-3.5 px-4 rounded-xl shadow-md hover:shadow-lg transition-all duration-200 flex items-center justify-center gap-2 disabled:opacity-70 disabled:cursor-not-allowed"
      >
        {isSubmitting ? (
          <>
            <svg className="animate-spin -ml-1 mr-2 h-5 w-5 text-white" fill="none" viewBox="0 0 24 24">
              <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
              <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            Mengirim OTP...
          </>
        ) : (
          <>
            Kirim Kode OTP
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8" />
            </svg>
          </>
        )}
      </button>

      <div className="text-center pt-2">
        <Link to="/login" className="text-sm font-semibold text-gray-500 hover:text-gray-800 transition-colors">
          &larr; Kembali ke halaman login
        </Link>
      </div>
    </div>
  );
}

// Subcomponent for Step 3
function Step3Fields({
  showPassword,
  setShowPassword,
  showConfirmPassword,
  setShowConfirmPassword,
}: {
  showPassword: boolean;
  setShowPassword: (val: boolean) => void;
  showConfirmPassword: boolean;
  setShowConfirmPassword: (val: boolean) => void;
}) {
  const {
    register,
    formState: { errors, isSubmitting },
  } = useFormContext<NewPasswordSchema>();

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
          </>
        )}
      </button>
    </div>
  );
}
