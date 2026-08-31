import { useState, useRef, useEffect } from "react";
import { Controller } from "react-hook-form";
import { DayPicker, Matcher } from "react-day-picker";
import { format, isValid, parse } from "date-fns";
import "react-day-picker/dist/style.css";

interface DateInputProps {
  name: string;
  control: any;
  label?: string;
  placeholder?: string;
  rules?: any;
  onChangeExtra?: (val: string) => void;
  className?: string;
  value?: string;
  defaultValue?: string;
  disabledDays?: Matcher | Matcher[];
}

export const DateInput = ({
  name,
  control,
  label,
  placeholder = "dd/MM/yyyy",
  rules,
  onChangeExtra,
  className,
  value,
  defaultValue,
  disabledDays,
}: DateInputProps) => {
  const [open, setOpen] = useState(false);
  const ref = useRef<HTMLDivElement>(null);

  // Close calendar when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (ref.current && !ref.current.contains(event.target as Node)) {
        setOpen(false);
      }
    };
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  return (
    <div className="flex flex-col gap-1 w-full relative" ref={ref}>
      {label && (
        <label className="text-[14px] font-medium" htmlFor={name}>
          {label}
        </label>
      )}

      <Controller
        name={name}
        control={control}
        rules={rules}
        defaultValue={defaultValue || ""}
        render={({ field, fieldState }) => {
          // Convert saved value (dd/MM/yyyy string) into Date for DayPicker
          const parsedValue = value
            ? (() => {
                // Try parsing as dd/MM/yyyy (Excel format)
                const parsed = parse(value, "dd/MM/yyyy", new Date());
                return isValid(parsed) ? parsed : undefined;
              })()
            : undefined;

          return (
            <>
              {/* Input field that shows formatted date */}
              <input
                id={name}
                type="text"
                value={value || ""}
                readOnly
                onClick={() => setOpen(!open)}
                placeholder={placeholder}
                className={`w-full bg-gray-50 border border-gray-200 rounded-[8px] p-[10px] text-[14px] focus:outline-none cursor-pointer placeholder:text-[#9A9A9A] ${
                  fieldState?.error ? "border-red-500" : "border-gray-200"
                } ${className}`}
              />

              {/* Popup Calendar */}
              {open && (
                <div className="absolute z-10 mt-2 bg-white shadow-lg rounded-lg p-2">
                  <DayPicker
                    mode="single"
                    selected={parsedValue}
                    onSelect={(date) => {
                      const formatted = date ? format(date, "dd/MM/yyyy") : "";
                      field.onChange(formatted);
                      if (onChangeExtra) onChangeExtra(formatted);
                      setOpen(false);
                    }}
                    captionLayout="dropdown"
                    disabled={disabledDays}
                  />
                </div>
              )}
            </>
          );
        }}
      />

      {control?._formState?.errors?.[name] && (
        <span className="text-primary-500 text-sm">
          {control?._formState?.errors?.[name]?.message as any}
        </span>
      )}
    </div>
  );
};
