// components/SelectTags.tsx
import { useState, useRef, useEffect } from "react";
import { Combobox } from "@headlessui/react";
import { Tag, SelectTagsProps } from "./types";
import { CheckIcon, ChevronsUpDownIcon, XIcon } from "lucide-react";

function classNames(...classes: (string | boolean | undefined | null)[]) {
  return classes.filter(Boolean).join(" ");
}

export default function SelectTags({
  tags,
  onTagsChange,
  title = "Kategori",
}: SelectTagsProps) {
  const [query, setQuery] = useState("");
  const [isFocused, setIsFocused] = useState(false);
  const inputRef = useRef<HTMLInputElement>(null);

  const selectedTags = tags.filter((tag) => tag.selected);

  // Only show filtered tags when query is not empty
  const filteredTags =
    query === ""
      ? []
      : tags.filter(
          (tag) =>
            tag.title.toLowerCase().includes(query.toLowerCase()) &&
            !tag.selected
        );

  const handleTagToggle = (tagId: string) => {
    const updatedTags = tags.map((tag) =>
      tag.id === tagId ? { ...tag, selected: !tag.selected } : tag
    );
    onTagsChange(updatedTags);
    setQuery(""); // Clear query after selection
  };

  const removeTag = (tagId: string, event: React.MouseEvent) => {
    event.stopPropagation();
    const updatedTags = tags.map((tag) =>
      tag.id === tagId ? { ...tag, selected: false } : tag
    );
    onTagsChange(updatedTags);
  };

  const handleInputFocus = () => {
    setIsFocused(true);
  };

  const handleInputBlur = () => {
    // Delay hiding to allow for click events
    setTimeout(() => setIsFocused(false), 200);
  };

  const handleKeyDown = (event: React.KeyboardEvent) => {
    if (event.key === "Backspace" && query === "" && selectedTags.length > 0) {
      // Remove the last selected tag when backspace is pressed on empty input
      const lastTag = selectedTags[selectedTags.length - 1];
      const updatedTags = tags.map((tag) =>
        tag.id === lastTag.id ? { ...tag, selected: false } : tag
      );
      onTagsChange(updatedTags);
    }
  };

  const focusInput = () => {
    inputRef.current?.focus();
  };

  return (
    <Combobox as="div" value={null} onChange={() => {}}>
      {/* Header */}
      <div className="mb-1">
        <Combobox.Label className="text-[14px] font-medium">
          {title}
        </Combobox.Label>
      </div>

      {/* Input with Chips */}
      <div className="relative mb-4">
        <div
          className="w-full min-h-12 bg-gray-50 border border-gray-200 rounded-[8px] p-[10px] focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500 sm:text-sm cursor-text flex flex-wrap gap-2"
          onClick={focusInput}
        >
          {/* Selected Tag Chips */}
          {selectedTags.map((tag) => (
            <div
              key={tag.id}
              className="inline-flex items-center gap-1 bg-blue-100 text-blue-800 px-2 py-1 rounded-full text-sm font-medium"
            >
              <span>{tag.title}</span>
              <button
                type="button"
                onClick={(e) => removeTag(tag.id, e)}
                className="hover:bg-blue-200 rounded-full p-0.5"
              >
                <XIcon className="w-3 h-3" />
              </button>
            </div>
          ))}

          {/* Input Field */}
          <Combobox.Input
            ref={inputRef}
            className="flex-1 min-w-[120px] border-0 p-0 focus:ring-0 outline-none bg-transparent"
            onChange={(event) => setQuery(event.target.value)}
            onFocus={handleInputFocus}
            onBlur={handleInputBlur}
            onKeyDown={handleKeyDown}
            displayValue={() => query}
            placeholder={selectedTags.length === 0 ? "Cari Kategori" : ""}
          />
        </div>

        {/* <Combobox.Button
          className="absolute inset-y-0 right-0 flex items-center rounded-r-md px-2 focus:outline-none"
          onClick={focusInput}
        >
          <ChevronsUpDownIcon
            className="h-5 w-5 text-gray-400"
            aria-hidden="true"
          />
        </Combobox.Button> */}
      </div>

      {/* Suggestions Dropdown (only show when typing) */}
      {/* {query && isFocused && (
        <Combobox.Options
          static
          className="absolute z-10 mt-1 max-h-60 w-full overflow-auto rounded-md bg-white py-1 text-base shadow-lg ring-1 ring-black ring-opacity-5 focus:outline-none sm:text-sm"
        >
          {filteredTags.length === 0 && query !== "" ? (
            <div className="relative cursor-default select-none py-2 px-4 text-gray-700">
              Nothing found.
            </div>
          ) : (
            filteredTags.map((tag) => (
              <Combobox.Option
                key={tag.id}
                value={tag}
                className={({ active }) =>
                  classNames(
                    "relative cursor-default select-none py-2 pl-3 pr-9",
                    active ? "bg-blue-600 text-white" : "text-gray-900"
                  )
                }
                onClick={() => handleTagToggle(tag.id)}
              >
                {({ active, selected }) => (
                  <div className="flex items-center">
                    <span
                      className={classNames(
                        "block truncate",
                        selected && "font-semibold"
                      )}
                    >
                      {tag.title}
                    </span>
                  </div>
                )}
              </Combobox.Option>
            ))
          )}
        </Combobox.Options>
      )} */}

      {/* Tags List (show when not searching) */}
      {query && (
        <div className="space-y-2 max-h-60 overflow-auto">
          {filteredTags.length === 0 && query !== "" ? (
            <div className="flex items-center justify-between p-3 rounded-lg border cursor-pointer transition-colors">
              Tidak ditemukan
            </div>
          ) : (
            filteredTags.map((tag) => (
              <div
                key={tag.id}
                className={classNames(
                  "flex items-center justify-between p-3 rounded-lg border cursor-pointer transition-colors",
                  tag.selected
                    ? "bg-blue-50 border-blue-200"
                    : "bg-white border-gray-200 hover:bg-gray-50"
                )}
                onClick={() => handleTagToggle(tag.id)}
              >
                {/* Left side: Checkbox and Title */}
                <div className="flex items-center space-x-3 flex-1 min-w-0">
                  {/* <div
                    className={classNames(
                      "flex-shrink-0 w-5 h-5 rounded border flex items-center justify-center transition-colors",
                      tag.selected
                        ? "bg-blue-600 border-blue-600"
                        : "bg-white border-gray-300"
                    )}
                  >
                    {tag.selected && (
                      <CheckIcon className="w-4 h-4 text-white" />
                    )}
                  </div> */}

                  <span
                    className={classNames(
                      "text-sm font-medium truncate flex-1",
                      tag.selected ? "text-blue-900" : "text-gray-900"
                    )}
                  >
                    {tag.title}
                  </span>
                </div>
              </div>
            ))
          )}
        </div>
      )}
    </Combobox>
  );
}
