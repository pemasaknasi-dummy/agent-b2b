import React, { FC, ReactNode } from "react";
import { useForm, FormProvider, SubmitHandler } from "react-hook-form";
import { z, ZodType } from "zod";
import { zodResolver } from "@hookform/resolvers/zod";

interface FormProps<TSchema extends ZodType<any, any>> {
  schema: any; // Zod schema for validation
  defaultValues?: z.infer<TSchema>;
  onSubmit: SubmitHandler<z.infer<TSchema>>;
  children: ReactNode;
  className?: string;
}

const Form = <TSchema extends ZodType<any, any>>({
  schema,
  defaultValues,
  onSubmit,
  children,
  className,
}: FormProps<TSchema>) => {
  const methods = useForm<z.infer<TSchema>>({
    resolver: zodResolver(schema),
    defaultValues,
  });

  return (
    <FormProvider {...methods}>
      <form
        onSubmit={methods.handleSubmit(onSubmit)}
        className={className || ""}
      >
        {children}
      </form>
    </FormProvider>
  );
};

export default Form;
