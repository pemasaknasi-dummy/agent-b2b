import { useState, useEffect } from "react";
import { useSearchParams } from "react-router-dom";
import { EyeCloseIcon, EyeIcon } from "../../icons";
import Label from "../form/Label";
import Input from "../form/input/InputField";
import Button from "../ui/button/Button";
import Form from "../form/Form";
import z from "zod";
import { SubmitHandler, useFormContext } from "react-hook-form";
import toast from "react-hot-toast";
import { setNewPassword } from "../../services/auth/set-password";
import { useNavigate } from "react-router-dom";

import * as sessionService from "../../utils/session";

const setNewPasswordSchema = z.object({
  password: z.string().min(6, "Kata sandi minimal 6 karakter"),
  confirmPassword: z.string().min(6, "Konfirmasi kata sandi minimal 6 karakter"),
}).refine((data) => data.password === data.confirmPassword, {
  message: "Kata sandi tidak cocok",
  path: ["confirmPassword"],
});

type SetNewPasswordSchema = z.infer<typeof setNewPasswordSchema>;

function SetNewPasswordFields() {

  const {
    register,
    formState: { errors },
  } = useFormContext<SetNewPasswordSchema>();
  
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);

  return (
    <div className="space-y-6">
      <div>
        <Label>
          Kata Sandi Baru <span className="text-error-500">*</span>
        </Label>
        <div className="relative">
          <Input
            type={showPassword ? "text" : "password"}
            placeholder="Masukkan kata sandi baru"
            {...register("password")}
            error={errors["password"]}
          />
          {errors["password"] && (
            <span className="text-[#F87171] text-xs">
              {errors["password"].message}
            </span>
          )}
          <span
            onClick={() => setShowPassword(!showPassword)}
            className="absolute z-30 -translate-y-1/2 cursor-pointer right-4 top-1/2"
          >
            {showPassword ? (
              <EyeIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
            ) : (
              <EyeCloseIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
            )}
          </span>
        </div>
      </div>
      <div>
        <Label>
          Konfirmasi Kata Sandi <span className="text-error-500">*</span>
        </Label>
        <div className="relative">
          <Input
            type={showConfirmPassword ? "text" : "password"}
            placeholder="Ulangi kata sandi baru"
            {...register("confirmPassword")}
            error={errors["confirmPassword"]}
          />
          {errors["confirmPassword"] && (
            <span className="text-[#F87171] text-xs">
              {errors["confirmPassword"].message}
            </span>
          )}
          <span
            onClick={() => setShowConfirmPassword(!showConfirmPassword)}
            className="absolute z-30 -translate-y-1/2 cursor-pointer right-4 top-1/2"
          >
            {showConfirmPassword ? (
              <EyeIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
            ) : (
              <EyeCloseIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
            )}
          </span>
        </div>
      </div>
     
      <div>
        <Button
          type="submit"
          className="mt-6 w-full shadow-lg hover:shadow-xl transition-all duration-300 hover:-translate-y-0.5"
        >
          Set New Password
        </Button>
      </div>
    </div>
  );
}

export default function SetNewPasswordForm() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get("token");
  const navigate = useNavigate();

  useEffect(() => {
    if (!token) {
        toast.error("Token tidak valid atau tidak ditemukan");
        navigate("/login");
        return;
    }
    
    const checkVerified = async () => {
      try {
        await setNewPassword({ token, newPassword: "" }); // this will fail, but we check if it fails with verified.
      } catch (error: any) {
        const errorMsg = error?.message;
        if (errorMsg === "Akun sudah diverifikasi, silahkan login") {
           toast.error(errorMsg);
           navigate("/login");
        }
      }
    };
    checkVerified();

  }, [token, navigate]);

  const onSubmit: SubmitHandler<SetNewPasswordSchema> = async (formData) => {
    if (!token) return;
    try {
      const response = await setNewPassword({ token, newPassword: formData.password });
      
      sessionService.setSession(response.token, response.data);
      sessionService.setRefreshToken(response.refreshToken);
      
      // Auto logic by reloading or triggering AuthContext state update
      toast.success("Kata sandi berhasil disimpan dan berhasil login");
      window.location.href = "/";
    } catch (error: any) {
        const errorMsg = error?.response?.data?.error || error?.message || "Gagal menyimpan kata sandi";
        if (errorMsg === "Akun sudah diverifikasi, silahkan login") {
           toast.error(errorMsg);
           navigate("/login");
        } else {
           toast.error(errorMsg);
        }
    }
  };

  return (
    <div className="flex flex-col flex-1">
      <div className="flex flex-col justify-center flex-1 w-full max-w-md mx-auto">
        <div>
          <div className="mb-8">
            <h1 className="text-3xl font-bold text-gray-900 mb-2 tracking-tight">
              Buat Kata Sandi Baru
            </h1>
            <p className="text-gray-500">
              Silakan buat kata sandi baru untuk akun agent Anda.
            </p>
          </div>
          <Form schema={setNewPasswordSchema} onSubmit={onSubmit}>
            <SetNewPasswordFields />
          </Form>
        </div>
      </div>
    </div>
  );
}
