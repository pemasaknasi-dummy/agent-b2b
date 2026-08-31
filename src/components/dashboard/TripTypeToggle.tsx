import { twMerge } from 'tailwind-merge';

interface TripTypeToggleProps {
  value: string;
  onChange: (value: string) => void;
}

const options: { value: string; label: string }[] = [
  { value: 'open', label: 'Open Trip' },
  { value: 'private', label: 'Private Trip' },
  { value: 'all', label: 'All' },
];

export function TripTypeToggle({ value, onChange }: TripTypeToggleProps) {
  return (
    <div className="flex items-center gap-1 bg-secondary/50 rounded-lg p-1">
      {options.map((option) => (
        <button
          key={option.value}
          onClick={() => onChange(option.value)}
          className={twMerge(
            "px-4 py-1.5 rounded-md text-sm font-medium transition-all duration-200",
            value === option.value
              ? "bg-accent text-accent-foreground shadow-sm"
              : "text-muted-foreground hover:text-foreground"
          )}
        >
          {option.label}
        </button>
      ))}
    </div>
  );
}