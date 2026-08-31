import { Fragment } from "react";
import { Listbox, Transition } from "@headlessui/react";
import { ChevronDownIcon } from "lucide-react";
import { Controller } from "react-hook-form";

export interface OptionProps {
  id: string;
  label: string;
}

interface SelectProps {
  name: string;
  control: any;
  label?: string;
  placeholder?: string;
  options: OptionProps[];
  rules?: any;
  onChangeExtra?: (val: OptionProps | null) => void; // callback if parent wants value
  defaultValue?: OptionProps | null; // <-- correct type
  value?: OptionProps | null;
  width?: string;
  disabled?: boolean;
  required?: boolean;
}

export const Select = ({
  name,
  control,
  label,
  placeholder = "Select an option",
  options,
  rules,
  onChangeExtra,
  defaultValue,
  value,
  width = "w-full",
  disabled,
  required = false,
}: SelectProps) => {
  return (
    <div className={`flex flex-col gap-1 ${width}`}>
      {label && (
        <label className="text-[14px] font-medium" htmlFor={name}>
          {label} {required && <span className="text-red-500">*</span>}
        </label>
      )}

      <Controller
        disabled={disabled}
        name={name}
        control={control}
        rules={rules}
        defaultValue={defaultValue || null} // <-- set default value
        render={({ field, fieldState }) => {
          return (
            <Listbox
              disabled={disabled}
              value={value ?? field.value}
              onChange={(val) => {
                field.onChange(val);
                if (onChangeExtra) onChangeExtra(val);
              }}
            >
              <div className="relative">
                <Listbox.Button
                  className={`bg-gray-50 border border-gray-200 relative w-full cursor-default rounded-md p-[10px] text-[14px] text-left focus:outline-none ${
                    fieldState?.error ? "border-red-500" : "border-[#F9F9F9]"
                  } ${disabled ? "cursor-not-allowed" : "cursor-pointer"}`}
                >
                  <span className="block truncate">
                    {field.value ? (
                      field.value.label
                    ) : value ? (
                      value.label ?? (
                        <span className="text-[#9A9A9A]">{placeholder}</span>
                      )
                    ) : (
                      <span className="text-[#9A9A9A]">{placeholder}</span>
                    )}
                  </span>
                  <span className="pointer-events-none absolute inset-y-0 right-0 flex items-center pr-2">
                    <ChevronDownIcon className="h-4 w-4" />
                  </span>
                </Listbox.Button>

                <Transition
                  as={Fragment}
                  leave="transition ease-in duration-100"
                  leaveFrom="opacity-100"
                  leaveTo="opacity-0"
                >
                  <Listbox.Options className="z-10 absolute mt-1 max-h-60 w-full overflow-auto rounded-md bg-white py-1 text-base shadow-lg ring-1 ring-black/5 focus:outline-none sm:text-sm">
                    {options.map((opt) => (
                      <Listbox.Option
                        key={opt.id}
                        className={({ active }) =>
                          `relative cursor-default select-none py-2 pl-10 pr-4 ${
                            active ? "bg-brand-500 text-white" : "text-gray-900"
                          }`
                        }
                        value={opt}
                      >
                        {({ selected }) => (
                          <span
                            className={`block truncate ${
                              selected ? "font-medium" : "font-normal"
                            }`}
                          >
                            {opt.label}
                          </span>
                        )}
                      </Listbox.Option>
                    ))}
                  </Listbox.Options>
                </Transition>
              </div>
            </Listbox>
          );
        }}
      />

      {/* error message */}
      {control?._formState?.errors?.[name] && (
        <span className="text-red-500 text-sm">
          {control?._formState?.errors?.[name]?.message as any}
        </span>
      )}
    </div>
  );
};
