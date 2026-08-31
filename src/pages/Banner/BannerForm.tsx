import PageMeta from "../../components/common/PageMeta";
import PageTitle from "../../components/common/PageTitle";
import { TextInput } from "../../components/form-input/text-input";
import { API_URL } from "../../constants/constants";
import { useEffect, useState } from "react";
import { getSession } from "../../utils/session";
import toast from "react-hot-toast";
import { useNavigate, useParams } from "react-router";
import { useForm } from "react-hook-form";
import Button from "../../components/ui/button/Button";
import { useBannerById } from "../../services/banners/use-banner-detail";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Banner } from "./type";

export default function BannerForm() {
  const { id } = useParams();
  const isEditMode = !!id;
  const { data } = isEditMode ? useBannerById(Number(id)) : { data: undefined as Banner | undefined };
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();

  const {
    handleSubmit,
    control,
    watch,
    register,
    setValue,
    formState: { errors },
  } = useForm<Banner>({
    mode: "onChange",
  });

  const [isSubmitting, setIsSubmitting] = useState(false);
  const [imageFile, setImageFile] = useState<string | File>("");

  const seeOnly = !permissions?.includes("banner.create");

  useEffect(() => {
    if (!data) return;

    setValue("name", data.name);
    setValue("position", data.position);
    setValue("url", data.url || "");
    setImageFile(data.imageUrl);
  }, [data, setValue]);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setImageFile(file);
    }
  };

  const uploadImage = async (img: string | File): Promise<string> => {
    if (typeof img === "string" && img) return img;

    const formData = new FormData();
    formData.append("file", img as File);

    const res = await fetch(`${API_URL}/upload`, {
      method: "POST",
      body: formData,
    });

    if (!res.ok) throw new Error("Upload failed");

    const data = await res.json();
    return data.url;
  };

  const onSubmit = async (values: Banner) => {
    setIsSubmitting(true);

    try {
      const url = isEditMode ? `${API_URL}/banners/${id}` : `${API_URL}/banners`;
      const method = isEditMode ? "PUT" : "POST";

      const imageUrl = imageFile ? await uploadImage(imageFile) : data?.url;

      const payload = {
        name: values.name,
        url: values.url,
        position: Number(values.position),
        imageUrl: imageUrl ?? "",
      };

      const res = await fetch(url, {
        method,
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${getSession()}`,
        },
        body: JSON.stringify(payload),
      });

      const body = await res.json();

      if (res.ok) {
        toast.success(`Berhasil ${isEditMode ? "mengupdate" : "membuat"} banner`, { position: "top-center" });

        setTimeout(() => {
          navigate("/banner");
        }, 1000);
      } else {
        toast.error(body?.error ?? "Gagal menyimpan banner", {
          position: "top-center",
        });
      }
    } catch (error) {
      console.error("onSubmit Banner error: ", error);
      toast.error("Gagal mengupload gambar atau menyimpan data", {
        position: "top-center",
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <>
      <PageMeta title="Banner Form" description="Banner Form" />

      <form className="bg-white p-4 sm:p-4 w-full space-y-6" onSubmit={handleSubmit(onSubmit)}>
        <PageTitle hasBack backUrl="/banner" pageTitle={id ? "Ubah Banner" : "Tambah Banner Baru"} />

        {/* Form Container - Full width on mobile */}
        <div className="w-full sm:w-1/2 space-y-5">
          {/* Nama Banner */}
          <TextInput
            name="name"
            type="text"
            control={control}
            label="Nama Banner"
            placeholder="Masukkan nama banner"
            value={watch("name")}
            // rules={{
            //   validate: (value: string) => {
            //     if (!value) return "Nama banner harus diisi";
            //     return true;
            //   },
            // }}
            // required
            disabled={seeOnly}
          />

          {/* URL Banner */}
          <TextInput
            name="url"
            type="text"
            control={control}
            label="URL Banner"
            placeholder="Masukkan URL banner"
            value={watch("url")}
            // rules={{
            //   validate: (value: string) => {
            //     if (!value) return "URL harus diisi";
            //     return true;
            //   },
            // }}
            // required
            disabled={seeOnly}
          />

          {/* Posisi */}
          <div className="space-y-2">
            <label className="text-[14px] font-medium">Posisi</label>
            <input
              type="number"
              className="bg-gray-50 border rounded-[8px] p-2.5 sm:p-[10px] text-[14px] resize-none focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent placeholder:text-[#9A9A9A] w-full"
              placeholder="Masukkan posisi (angka)"
              disabled={seeOnly}
              {...register("position", {
                // required: "Posisi harus diisi",
                // valueAsNumber: true,
              })}
            />
            {errors.position && <span className="text-xs sm:text-sm text-red-500">{errors.position.message as string}</span>}
          </div>

          {/* Upload Gambar Banner */}
          <div className="space-y-3">
            <p className="text-sm sm:text-base font-medium">Upload gambar banner</p>

            {/* Image Preview */}
            {imageFile ? (
              <div className="relative w-full sm:w-[300px]">
                <img src={typeof imageFile === "string" ? imageFile : URL.createObjectURL(imageFile)} alt="banner" className="w-full h-full rounded-lg object-cover max-h-[200px] sm:max-h-none" />
              </div>
            ) : null}

            {/* Upload Button */}
            {!seeOnly && (
              <div className="flex items-center gap-3">
                <label className="cursor-pointer text-sm font-medium text-[#0097D8] border border-[#0097D8] px-4 py-2.5 sm:py-2 rounded-lg hover:bg-blue-50 transition-colors inline-block">
                  Pilih Gambar
                  <input type="file" accept="image/*" className="hidden" onChange={handleFileChange} />
                </label>
              </div>
            )}
          </div>
        </div>

        {/* Action Buttons */}
        {!seeOnly && (
          <div className="flex flex-col-reverse sm:flex-row justify-center sm:justify-end gap-3 sm:gap-4 pt-6">
            <Button type="button" variant="outline" onClick={() => navigate("/banner")} className="w-full sm:w-auto justify-center">
              Batal
            </Button>
            <Button type="submit" variant="primary" loading={isSubmitting} className="w-full sm:w-auto justify-center">
              Simpan
            </Button>
          </div>
        )}
      </form>
    </>
  );
}
