import { ButtonHTMLAttributes, ReactNode } from "react";

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  children: ReactNode; // Button text or content
  size?: "sm" | "md"; // Button size
  variant?: "black" | "primary" | "outline" | "red" | "orange" | "outline-blue"; // Button variant
  startIcon?: ReactNode; // Icon before the text
  endIcon?: ReactNode; // Icon after the text
  onClick?: (...args: any[]) => void;
  disabled?: boolean; // Disabled state
  className?: string; // Disabled state
  loading?: boolean; // Show loading spinner and disable
  loadingText?: string; // Optional text during loading
}

const Button: React.FC<ButtonProps> = ({
  children,
  size = "md",
  variant = "primary",
  startIcon,
  endIcon,
  onClick,
  className = "",
  disabled = false,
  loading = false,
  loadingText,
  ...props
}) => {
  // Size Classes
  const sizeClasses = {
    sm: "px-4 py-3 text-sm",
    md: "px-5 py-3.5 text-sm",
  };

  // Variant Classes
  const variantClasses = {
    orange: "bg-[#F98500] text-white shadow-theme-xs",
    red: "bg-[#FF0000] text-white shadow-theme-xs",
    black: "bg-black text-white shadow-theme-xs disabled:bg-black",
    primary:
      "bg-brand-500 text-white shadow-theme-xs hover:bg-brand-600 disabled:bg-brand-300",
    outline:
      "bg-white text-gray-700 ring-1 ring-inset ring-gray-300 hover:bg-gray-50 dark:bg-gray-800 dark:text-gray-400 dark:ring-gray-700 dark:hover:bg-white/[0.03] dark:hover:text-gray-300",
    "outline-blue":
      "bg-white text-[#0097D8] ring-1 ring-inset ring-[#0097D8] hover:bg-gray-50 dark:bg-gray-800 dark:text-gray-400 dark:ring-gray-700 dark:hover:bg-white/[0.03] dark:hover:text-gray-300",
  };
  // text-[#0097D8] border border-[#0097D8]
  return (
    <button
      className={`inline-flex items-center justify-center gap-2 rounded-lg transition ${className} ${
        sizeClasses[size]
      } ${variantClasses[variant]} ${
        disabled || loading ? "cursor-not-allowed opacity-50" : ""
      }`}
      onClick={onClick}
      disabled={disabled || loading}
      {...props}
    >
      {loading && (
        <span className="inline-flex h-4 w-4 animate-spin rounded-full border-2 border-white/50 border-t-white" />
      )}
      {startIcon && !loading && (
        <span className="flex items-center">{startIcon}</span>
      )}
      {loading && loadingText ? loadingText : children}
      {endIcon && !loading && (
        <span className="flex items-center">{endIcon}</span>
      )}
    </button>
  );
};

export default Button;
