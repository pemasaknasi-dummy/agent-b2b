import { User, Shield, Wallet, Megaphone, ChevronDown } from "lucide-react";
import { useState } from "react";

function ViewSelector() {
  const [isOpen, setIsOpen] = useState(false);
  const [selected, setSelected] = useState({
    icon: User,
    label: "Ops",
    value: "ops",
    action: "Create & Edit RAB",
  });

  const options = [
    { icon: User, label: "Ops", value: "ops", action: "Create & Edit RAB" },
    { icon: Shield, label: "Ops Lead", value: "ops-lead", action: "Approve RAB" },
    { icon: Wallet, label: "Finance", value: "finance", action: "Approve RAB" },
    { icon: Megaphone, label: "Marketing", value: "marketing", action: "View Only" },
  ];

  const handleSelect = (option) => {
    setSelected(option);
    setIsOpen(false);
  };

  return (
    <div className="flex items-center gap-3 w-full sm:w-auto">
      {/* Label */}
      <span className="text-sm font-medium text-gray-700 whitespace-nowrap">View as:</span>

      {/* Custom Select Container */}
      <div className="relative flex-1 sm:flex-initial">
        {/* Custom Select Button */}
        <button
          onClick={() => setIsOpen(!isOpen)}
          className="relative w-full sm:w-64 bg-white border border-gray-300 rounded-lg px-4 py-2.5 
                     flex items-center justify-between gap-3 hover:border-gray-400 
                     focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent
                     transition-all duration-200 shadow-sm hover:shadow"
        >
          <div className="flex items-center gap-2.5 min-w-0">
            <selected.icon className="w-4 h-4 text-gray-600 flex-shrink-0" />
            <div className="flex flex-col items-start min-w-0">
              <span className="text-sm font-medium text-gray-900">{selected.label}</span>
              <span className="text-xs text-gray-500 truncate w-full">{selected.action}</span>
            </div>
          </div>
          <ChevronDown
            className={`w-4 h-4 text-gray-500 transition-transform duration-200 flex-shrink-0
                       ${isOpen ? "rotate-180" : ""}`}
          />
        </button>

        {/* Dropdown Menu */}
        {isOpen && (
          <>
            {/* Overlay untuk mobile */}
            <div className="fixed inset-0 z-10 sm:hidden" onClick={() => setIsOpen(false)} />

            {/* Options List */}
            <div
              className="absolute z-20 w-full sm:w-64 mt-2 bg-white border border-gray-200 
                           rounded-lg shadow-lg overflow-hidden animate-slideDown"
            >
              {options.map((option) => {
                const Icon = option.icon;
                const isSelected = selected.value === option.value;

                return (
                  <button
                    key={option.value}
                    onClick={() => handleSelect(option)}
                    className={`w-full px-4 py-3 flex items-center gap-3 
                               hover:bg-blue-50 transition-colors duration-150
                               ${isSelected ? "bg-blue-50 text-blue-700" : "text-gray-700"}`}
                  >
                    <Icon className={`w-5 h-5 flex-shrink-0 ${isSelected ? "text-blue-600" : "text-gray-500"}`} />

                    <div className="flex flex-col items-start flex-1 min-w-0">
                      <span className={`text-sm font-medium ${isSelected ? "text-blue-700" : "text-gray-900"}`}>{option.label}</span>
                      <span className={`text-xs ${isSelected ? "text-blue-600" : "text-gray-500"}`}>{option.action}</span>
                    </div>

                    {isSelected && (
                      <svg className="w-4 h-4 flex-shrink-0 text-blue-600" fill="currentColor" viewBox="0 0 20 20">
                        <path
                          fillRule="evenodd"
                          d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z"
                          clipRule="evenodd"
                        />
                      </svg>
                    )}
                  </button>
                );
              })}
            </div>
          </>
        )}
      </div>
    </div>
  );
}

export default ViewSelector;
