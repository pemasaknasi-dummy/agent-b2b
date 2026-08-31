// components/common/FormInput.tsx
import React from "react";
import { useFormContext, FieldError } from "react-hook-form";
import Input from "../input/InputField";

interface FormInputProps {
  name: string; // field name from schema
  label?: string;
  type?: "text" | "number" | "email" | "password" | "date" | "time" | string;
  placeholder?: string;
  className?: string;
  disabled?: boolean;
}

const FormInput: React.FC<FormInputProps> = ({
  name,
  label,
  type = "text",
  placeholder,
  className,
  disabled,
}) => {
  const {
    register,
    formState: { errors, touchedFields },
  } = useFormContext();

  const fieldError = errors[name] as FieldError | undefined;

  return (
    <div className="flex flex-col gap-1 mb-3">
      {label && (
        <label htmlFor={name} className="text-sm font-medium">
          {label}
        </label>
      )}

      <Input
        id={name}
        type={type}
        placeholder={placeholder}
        disabled={disabled}
        error={!!fieldError}
        success={touchedFields[name] && !fieldError}
        hint={fieldError?.message as string | undefined}
        {...register(name)}
        className={className}
      />
    </div>
  );
};

export default FormInput;
