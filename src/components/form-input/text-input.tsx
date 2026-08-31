import { Controller } from "react-hook-form";
import { Dispatch, forwardRef, SetStateAction, useRef } from "react";
import { EyeCloseIcon, EyeIcon } from "../../icons";

interface InputProps {
  name: string;
  type?: string;
  control: any;
  label?: string;
  placeholder?: string;
  rules?: any;
  onChangeExtra?: (val: any) => void;
  defaultValue?: string;
  value?: any;
  fileName?: string;
  setFileName?: Dispatch<SetStateAction<string>>;
  rows?: number; // 👈 optional prop for textarea height
  required?: boolean;
  readOnly?: boolean;
  disabled?: boolean;
  showPassword?: boolean;
  setShowPassword?: Dispatch<SetStateAction<boolean>>;
}

export const TextInput = forwardRef<
  HTMLInputElement | HTMLTextAreaElement,
  InputProps
>(
  (
    {
      name,
      control,
      label,
      placeholder = "Masukkan teks",
      rules,
      onChangeExtra,
      defaultValue,
      type = "text",
      value,
      fileName,
      setFileName,
      rows = 4,
      required = false,
      readOnly = false,
      disabled = false,
      showPassword = false,
      setShowPassword,
    },
    ref
  ) => {
    const fileInputRef = useRef<HTMLInputElement | null>(null);

    return (
      <div className="flex flex-col gap-1 w-full">
        {label && (
          <label className="text-[14px] font-medium" htmlFor={name}>
            {label} {required && <span className="text-red-500">*</span>}
          </label>
        )}

        <Controller
          name={name}
          control={control}
          rules={rules}
          defaultValue={defaultValue || ""}
          render={({ field, fieldState }) => (
            <div className="relative">
              {type === "file" ? (
                <>
                  {/* Hidden file input */}
                  <input
                    id={name}
                    type="file"
                    accept=".doc,.docx,.pdf"
                    ref={(el) => {
                      fileInputRef.current = el;
                      if (typeof ref === "function") ref(el);
                      else if (ref) (ref as any).current = el;
                    }}
                    className="hidden"
                    onChange={(e) => {
                      const file = e.target.files?.[0];
                      if (file) {
                        setFileName?.(file.name);
                        field.onChange(file);
                        onChangeExtra?.(file);
                      }
                    }}
                  />

                  {/* Styled visible box */}
                  <div
                    onClick={() => fileInputRef.current?.click()}
                    className={`w-full bg-gray-50 border border-gray-200 rounded-[8px] p-[10px] text-[14px] cursor-pointer ${
                      fieldState?.error ? "border-red-500" : "border-gray-200"
                    }`}
                  >
                    {fileName || placeholder}
                  </div>
                </>
              ) : type === "textarea" ? (
                <textarea
                  id={name}
                  ref={ref as React.Ref<HTMLTextAreaElement>}
                  rows={rows}
                  value={value ?? field.value}
                  // maxLength={1000}
                  onChange={(e) => {
                    field.onChange(e.target.value);
                    onChangeExtra?.(e.target.value);
                  }}
                  className={`w-full bg-gray-50 border rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none placeholder:text-[#9A9A9A] ${
                    fieldState?.error ? "border-red-500" : "border-gray-200"
                  }`}
                  placeholder={placeholder}
                  readOnly={readOnly}
                  disabled={disabled}
                />
              ) : (
                <input
                  id={name}
                  type={type}
                  ref={ref as React.Ref<HTMLInputElement>}
                  value={value ?? field.value}
                  onChange={(e) => {
                    field.onChange(e.target.value);
                    onChangeExtra?.(e.target.value);
                  }}
                  className={`w-full bg-gray-50 border border-gray-200 rounded-[8px] p-[10px] text-[14px] focus:outline-none placeholder:text-[#9A9A9A] ${
                    fieldState?.error ? "border-red-500" : "border-gray-200"
                  }`}
                  placeholder={placeholder}
                  autoComplete="off"
                  readOnly={readOnly}
                  disabled={disabled}
                />
              )}
              {type === "textarea" && (
                <div className="flex justify-end">
                  <span
                    className={`text-sm text-gray-500 ${
                      (value ?? field.value)?.length >= 1000
                        ? "text-red-500"
                        : "text-gray-500"
                    }`}
                  >
                    {(value ?? field.value)?.length} / 1000
                  </span>
                </div>
              )}
              {setShowPassword && (
                <span
                  onClick={() => setShowPassword?.(!showPassword)}
                  className="absolute z-30 -translate-y-1/2 cursor-pointer right-4 top-1/2"
                >
                  {showPassword ? (
                    <EyeIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                  ) : (
                    <EyeCloseIcon className="fill-gray-500 dark:fill-gray-400 size-5" />
                  )}
                </span>
              )}
            </div>
          )}
        />

        {/* Validation message */}
        {control?._formState?.errors?.[name] && (
          <span className="text-red-500 text-sm">
            {control?._formState?.errors?.[name]?.message as any}
          </span>
        )}
      </div>
    );
  }
);

TextInput.displayName = "TextInput";
