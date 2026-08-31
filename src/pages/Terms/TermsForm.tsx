import PageMeta from "../../components/common/PageMeta";
import PageTitle from "../../components/common/PageTitle";
import { TextInput } from "../../components/form-input/text-input";
import { useEffect, useState, useMemo } from "react";
import { useNavigate, useParams } from "react-router";
import { useForm } from "react-hook-form";
import Button from "../../components/ui/button/Button";
import { useTermsById } from "../../services/terms/use-terms-detail";
import { useCreateTerms } from "../../services/terms/use-terms-create";
import { useUpdateTerms } from "../../services/terms/use-terms-update";
import { useStoredPermissions } from "../../hooks/use-stored-permissions";
import { Term } from "./type";
import ReactQuill from "react-quill-new";
import "react-quill-new/dist/quill.snow.css";

const STATUS_OPTIONS = [
  { value: "draft", label: "Draft" },
  { value: "published", label: "Published" },
];

export default function TermsForm() {
  const { id } = useParams();
  const isEditMode = !!id;
  const { data } = isEditMode
    ? useTermsById(Number(id))
    : { data: undefined as Term | undefined };
  const navigate = useNavigate();
  const { permissions } = useStoredPermissions();

  const {
    handleSubmit,
    control,
    watch,
    register,
    setValue,
    formState: { errors },
  } = useForm<Term>({
    mode: "onChange",
  });

  const [isSubmitting, setIsSubmitting] = useState(false);
  const [content, setContent] = useState("");

  const { mutate: createTerms } = useCreateTerms();
  const { mutate: updateTerms } = useUpdateTerms();

  const seeOnly = !permissions?.includes("terms.create");

  useEffect(() => {
    if (!data) return;

    setValue("title", data.title);
    setValue("statusPublish", data.statusPublish);
    setValue("version", data.version || "");
    setContent(data.content || "");
  }, [data, setValue]);

  const modules = useMemo(
    () => ({
      toolbar: [
        [{ header: [1, 2, 3, 4, 5, 6, false] }],
        ["bold", "italic", "underline", "strike"],
        [{ list: "ordered" }, { list: "bullet" }],
        [{ indent: "-1" }, { indent: "+1" }],
        [{ align: [] }],
        ["link", "image"],
        ["clean"],
      ],
    }),
    []
  );

  const formats = [
    "header",
    "bold",
    "italic",
    "underline",
    "strike",
    "list",
    "bullet",
    "indent",
    "align",
    "link",
    "image",
  ];

  const onSubmit = async (values: Term) => {
    setIsSubmitting(true);

    const payload = {
      title: values.title,
      content: content,
      statusPublish: values.statusPublish,
      version: values.version || undefined,
    };

    if (isEditMode) {
      updateTerms(
        { id: Number(id), payload },
        {
          onSuccess: () => {
            setIsSubmitting(false);
            setTimeout(() => {
              navigate("/terms");
            }, 1000);
          },
          onError: () => {
            setIsSubmitting(false);
          },
        }
      );
    } else {
      createTerms(payload, {
        onSuccess: () => {
          setIsSubmitting(false);
          setTimeout(() => {
            navigate("/terms");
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
      <PageMeta title="Terms Form" description="Create or edit terms and conditions" />

      <form
        className="bg-white p-4 w-full space-y-6"
        onSubmit={handleSubmit(onSubmit)}
      >
        <PageTitle
          hasBack
          backUrl="/terms"
          pageTitle={id ? "Ubah Syarat dan Kondisi" : "Tambah Syarat dan Kondisi Baru"}
        />

        <div className="w-full space-y-5">
          <TextInput
            name="title"
            type="text"
            control={control}
            label="Judul"
            placeholder="Masukkan judul syarat dan kondisi"
            value={watch("title")}
            rules={{
              validate: (value: string) => {
                if (!value) return "Judul harus diisi";
                return true;
              },
            }}
            required
            disabled={seeOnly}
          />

          <div className="space-y-2">
            <label className="text-[14px] font-medium">
              Konten <span className="text-red-500">*</span>
            </label>
            <ReactQuill
              theme="snow"
              value={content}
              onChange={setContent}
              modules={modules}
              formats={formats}
              placeholder="Masukkan konten syarat dan kondisi..."
              readOnly={seeOnly}
              className="bg-white"
            />
            {!content && (
              <span className="text-sm text-red-500">Konten harus diisi</span>
            )}
          </div>

          <div className="space-y-2">
            <label className="text-[14px] font-medium">Versi</label>
            <input
              type="text"
              className="bg-gray-50 border rounded-[8px] p-[10px] text-[14px] resize-none focus:outline-none placeholder:text-[#9A9A9A] w-full"
              placeholder="Masukkan versi (opsional)"
              disabled={seeOnly}
              {...register("version")}
            />
          </div>

          <div className="space-y-2">
            <label className="text-[14px] font-medium">
              Status Publikasi <span className="text-red-500">*</span>
            </label>
            <select
              className="bg-gray-50 border rounded-[8px] p-[10px] text-[14px] focus:outline-none w-full"
              disabled={seeOnly}
              {...register("statusPublish", {
                required: "Status harus dipilih",
              })}
            >
              <option value="">Pilih Status</option>
              {STATUS_OPTIONS.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
            {errors.statusPublish && (
              <span className="text-sm text-red-500">
                {errors.statusPublish.message as string}
              </span>
            )}
          </div>
        </div>

        {!seeOnly && (
          <div className="flex justify-end gap-4 pt-6">
            <Button
              type="button"
              variant="outline"
              onClick={() => navigate("/terms")}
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
