import { useState } from "react";
import { Link } from "react-router";
import { EyeCloseIcon, EyeIcon } from "../../icons";
import Label from "../form/Label";
import Input from "../form/input/InputField";
import Checkbox from "../form/input/Checkbox";
import Button from "../ui/button/Button";
import Form from "../form/Form";
import z from "zod";
import { useAuth } from "../../context/AuthContext";
import { SubmitHandler, useFormContext } from "react-hook-form";
import { Turnstile } from "@marsidev/react-turnstile";
import { API_URL, TURNSTILE_SITE_KEY } from "../../constants/constants";

const signInSchema = z.object({
  email: z.string().min(1, "Alamat email wajib diisi"),
  password: z.string().min(1, "Kata sandi wajib diisi"),
});

type SignInSchema = z.infer<typeof signInSchema>;

function SignInFields() {
  const {
    register,
    formState: { errors },
  } = useFormContext<SignInSchema>(); // ✅ now inside FormProvider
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
    <div className="space-y-6">
      <div>
        <Label>
          Email <span className="text-error-500">*</span>
        </Label>
        <Input
          placeholder="info@gmail.com"
          {...register("email")}
          error={errors["email"]}
        />
        {errors["email"] && (
          <span className="text-[#F87171] text-xs">
            {errors["email"].message}
          </span>
        )}
      </div>
      <div>
        <Label>
          Password <span className="text-error-500">*</span>
        </Label>
        <div className="relative">
          <Input
            type={showPassword ? "text" : "password"}
            placeholder="Enter your password"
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
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-3">
          <Checkbox checked={isChecked} onChange={setIsChecked} />
          <span className="block font-normal text-gray-700 text-theme-sm dark:text-gray-400">
            Keep me logged in
          </span>
        </div>
        <Link
          to="/reset-password"
          className="text-sm text-brand-500 hover:text-brand-600 dark:text-brand-400"
        >
          Forgot password?
        </Link>
      </div>
      <div>
        <Turnstile
          siteKey={TURNSTILE_SITE_KEY ?? ""}
          onSuccess={onVerify}
          options={{
            action: "submit-form",
            theme: "light",
            size: "normal",
            language: "en",
          }}
          scriptOptions={{
            appendTo: "body",
          }}
        />
        <Button
          // disabled={!isCaptchaDone && !isLocal}
          type="submit"
          className="mt-6 w-full shadow-lg hover:shadow-xl transition-all duration-300 hover:-translate-y-0.5"
        >
          Sign in
        </Button>
      </div>
    </div>
  );
}

export default function SignInForm() {
  const { login } = useAuth();

  const onSubmit: SubmitHandler<SignInSchema> = async (formData) => {
    await login(formData);
  };

  return (
    <div className="flex flex-col flex-1">
      <div className="flex flex-col justify-center flex-1 w-full max-w-md mx-auto">
        <div>
          <div className="mb-8">
            <h1 className="text-3xl font-bold text-gray-900 mb-2 tracking-tight">
              Welcome back
            </h1>
            <p className="text-gray-500">
              Please enter your credentials to access your account.
            </p>
          </div>
          <Form schema={signInSchema} onSubmit={onSubmit}>
            <SignInFields />
          </Form>
        </div>
      </div>
    </div>
  );
}
