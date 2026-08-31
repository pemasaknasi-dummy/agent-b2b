import PageMeta from "../../components/common/PageMeta";
import PageTitle from "../../components/common/PageTitle";
import { TextInput } from "../../components/form-input/text-input";
import { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router";
import { useForm } from "react-hook-form";
import Button from "../../components/ui/button/Button";
import { useCalendarHolidayDetail } from "../../services/calendarHoliday/use-calendar-holiday-detail";
import { useCreateCalendarHoliday } from "../../services/calendarHoliday/use-calendar-holiday-create";
import { useUpdateCalendarHoliday } from "../../services/calendarHoliday/use-calendar-holiday-update";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { format } from "date-fns";

interface CalendarHolidayFormData {
  holidayDate: string;
  holidayName: string;
  isNationalHoliday: boolean;
  tripDateId?: number;
}

export default function CalendarHolidayForm() {
  const { id } = useParams();
  const isEditMode = !!id;
  const { data } = isEditMode
    ? useCalendarHolidayDetail(Number(id))
    : { data: undefined };
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();

  const {
    handleSubmit,
    control,
    watch,
    register,
    setValue,
    formState: { errors },
  } = useForm<CalendarHolidayFormData>({
    mode: "onChange",
  });

  const [isSubmitting, setIsSubmitting] = useState(false);

  const { mutate: createHoliday } = useCreateCalendarHoliday();
  const { mutate: updateHoliday } = useUpdateCalendarHoliday();

  const seeOnly = !permissions?.includes("calendarHoliday.create");

  useEffect(() => {
    if (!data) return;

    // Format date to YYYY-MM-DD for input[type="date"]
    const formattedDate = format(new Date(data.holidayDate), "yyyy-MM-dd");
    setValue("holidayDate", formattedDate);
    setValue("holidayName", data.holidayName);
    setValue("isNationalHoliday", data.isNationalHoliday);
    if (data.tripDateId) {
      setValue("tripDateId", data.tripDateId);
    }
  }, [data, setValue]);

  const onSubmit = async (values: CalendarHolidayFormData) => {
    setIsSubmitting(true);

    const payload = {
      holidayDate: values.holidayDate,
      holidayName: values.holidayName,
      isNationalHoliday: values.isNationalHoliday,
      tripDateId: values.tripDateId || undefined,
    };

    if (isEditMode) {
      updateHoliday(
        { id: Number(id), payload },
        {
          onSuccess: () => {
            setIsSubmitting(false);
            setTimeout(() => {
              navigate("/calendar-holidays");
            }, 1000);
          },
          onError: () => {
            setIsSubmitting(false);
          },
        }
      );
    } else {
      createHoliday(payload, {
        onSuccess: () => {
          setIsSubmitting(false);
          setTimeout(() => {
            navigate("/calendar-holidays");
          }, 1000);
        },
        onError: () => {
          setIsSubmitting(false);
        },
      });
    }
  };

  return (
    <>
      <PageMeta title="Formulir Hari Libur" description="Create or edit calendar holiday" />

      <form
        className="bg-white p-4 w-full space-y-6"
        onSubmit={handleSubmit(onSubmit)}
      >
        <PageTitle
          hasBack
          backUrl="/calendar-holidays"
          pageTitle={id ? "Ubah Hari Libur" : "Tambah Hari Libur Baru"}
        />

        <div className="w-full space-y-5">
          <div className="space-y-2">
            <label className="text-[14px] font-medium">
              Tanggal Libur <span className="text-red-500">*</span>
            </label>
            <input
              type="date"
              className="bg-gray-50 border rounded-[8px] p-[10px] text-[14px] focus:outline-none w-full"
              disabled={seeOnly}
              {...register("holidayDate", {
                required: "Tanggal harus diisi",
              })}
            />
            {errors.holidayDate && (
              <span className="text-sm text-red-500">
                {errors.holidayDate.message as string}
              </span>
            )}
          </div>

          <TextInput
            name="holidayName"
            type="text"
            control={control}
            label="Nama Hari Libur"
            placeholder="Masukkan nama hari libur"
            value={watch("holidayName")}
            rules={{
              validate: (value: string) => {
                if (!value) return "Nama hari libur harus diisi";
                return true;
              },
            }}
            required
            disabled={seeOnly}
          />

          <div className="space-y-2">
            <label className="text-[14px] font-medium">
              Tipe Hari Libur <span className="text-red-500">*</span>
            </label>
            <div className="flex items-center gap-6">
              <label className="flex items-center gap-2 cursor-pointer">
                <input
                  type="radio"
                  value="true"
                  disabled={seeOnly}
                  {...register("isNationalHoliday", {
                    required: "Tipe harus dipilih",
                  })}
                  className="w-4 h-4"
                />
                <span className="text-[14px]">Nasional</span>
              </label>
              <label className="flex items-center gap-2 cursor-pointer">
                <input
                  type="radio"
                  value="false"
                  disabled={seeOnly}
                  {...register("isNationalHoliday", {
                    required: "Tipe harus dipilih",
                  })}
                  className="w-4 h-4"
                />
                <span className="text-[14px]">Regional</span>
              </label>
            </div>
            {errors.isNationalHoliday && (
              <span className="text-sm text-red-500">
                {errors.isNationalHoliday.message as string}
              </span>
            )}
          </div>

          <div className="space-y-2">
            <label className="text-[14px] font-medium">
              Trip Date ID (Opsional)
            </label>
            <input
              type="number"
              className="bg-gray-50 border rounded-[8px] p-[10px] text-[14px] focus:outline-none w-full"
              placeholder="Masukkan Trip Date ID (opsional)"
              disabled={seeOnly}
              {...register("tripDateId")}
            />
            <p className="text-xs text-gray-500">
              Masukkan ID trip date jika hari libur ini terkait dengan trip tertentu
            </p>
          </div>
        </div>

        {!seeOnly && (
          <div className="flex justify-end gap-4 pt-6">
            <Button
              type="button"
              variant="outline"
              onClick={() => navigate("/calendar-holidays")}
            >
              Batal
            </Button>
            <Button type="submit" variant="primary" loading={isSubmitting}>
              Simpan
            </Button>
          </div>
        )}
      </form>
    </>
  );
}
