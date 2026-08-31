import React from "react";

export default function AuthLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div
      className="min-h-screen flex flex-col items-center justify-center p-4 sm:p-6 text-gray-800"
      style={{
        background: "linear-gradient(135deg, #e9f6fc 0%, #f3f4f6 100%)",
        fontFamily: "'Inter', sans-serif",
      }}
    >
      <main className="w-full max-w-md bg-white rounded-3xl shadow-[0_12px_40px_rgb(0,0,0,0.08)] border border-gray-100 p-8 sm:p-10 relative z-10 transition-all duration-300">
        {children}
      </main>
    </div>
  );
}
