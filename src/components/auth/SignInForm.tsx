import { useState } from "react";
import { Link } from "react-router-dom";
import { EyeCloseIcon, EyeIcon } from "../../icons";
import Form from "../form/Form";
import z from "zod";
import { useAuth } from "../../context/AuthContext";
import { SubmitHandler, useFormContext } from "react-hook-form";
import { Turnstile } from "@marsidev/react-turnstile";
import { API_URL, TURNSTILE_SITE_KEY } from "../../constants/constants";

const signInSchema = z.object({
  email: z.string().min(1, "Alamat email wajib diisi").email("Format email tidak valid"),
  password: z.string().min(1, "Kata sandi wajib diisi"),
});

type SignInSchema = z.infer<typeof signInSchema>;

function SignInFields() {
  const {
    register,
    formState: { errors, isSubmitting },
  } = useFormContext<SignInSchema>();
  const isLocal = API_URL === "http://localhost:3010/api";
  const [showPassword, setShowPassword] = useState(false);
  const [isChecked, setIsChecked] = useState(false);
  const [isCaptchaDone, setIsCaptchaDone] = useState(false);

  const onVerify = (token: string | null) => {
    if (token !== null) {
      setIsCaptchaDone(true);
    } else {
      setIsCaptchaDone(false);
    }
  };

  return (
    <div className="space-y-5">
      {/* Email Input */}
      <div>
        <label htmlFor="email" className="block text-sm font-semibold text-gray-700 mb-1.5">
          Alamat Email <span className="text-red-500">*</span>
        </label>
        <div className="relative">
          <input
            id="email"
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

      {/* Password Input */}
      <div>
        <label htmlFor="password" className="block text-sm font-semibold text-gray-700 mb-1.5">
          Kata Sandi <span className="text-red-500">*</span>
        </label>
        <div className="relative">
          <input
            id="password"
            type={showPassword ? "text" : "password"}
            placeholder="Masukkan kata sandi Anda"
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

      {/* Remember me & Forgot password */}
      <div className="flex items-end justify-end mt-2">
        <Link
          to="/forgot-password"
          className="text-sm font-semibold text-[#25A6DD] hover:text-blue-700 hover:underline transition-all"
        >
          Lupa kata sandi?
        </Link>
      </div>

      {/* Captcha */}
      <div className="mt-4">
        <Turnstile
          siteKey={TURNSTILE_SITE_KEY ?? ""}
          onSuccess={onVerify}
          options={{
            action: "submit-form",
            theme: "light",
            size: "normal",
            language: "id",
          }}
          scriptOptions={{
            appendTo: "body",
          }}
        />
      </div>

      {/* Submit Button */}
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
            Memproses...
          </>
        ) : (
          <>
            Masuk Portal
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2.5" d="M14 5l7 7m0 0l-7 7m7-7H3" />
            </svg>
          </>
        )}
      </button>
    </div>
  );
}

export default function SignInForm() {
  const { login } = useAuth();

  const onSubmit: SubmitHandler<SignInSchema> = async (formData) => {
    await login(formData);
  };

  return (
    <div className="w-full">
      {/* Logo */}
      <div className="flex justify-center mb-8">
        <img
          src="/images/logo/logo-tb.png"
          alt="Travel Buddies Logo"
          className="h-12 w-auto object-contain"
        />
      </div>

      {/* Header */}
      <div className="text-center mb-8">
        <h1 className="text-2xl font-bold text-gray-900 mb-2">
          Selamat Datang,<br />Agent Travel Buddies!
        </h1>
        <p className="text-sm text-gray-500">
          Silakan masukkan email dan kata sandi Anda untuk mulai mengelola pesanan hari ini.
        </p>
      </div>

      <Form schema={signInSchema} onSubmit={onSubmit}>
        <SignInFields />
      </Form>
    </div>
  );
}
