import React, { useState } from "react";
import { X } from "lucide-react";
import { formatRupiah } from "../../utils/format-rupiah";

interface PriceChange {
  field: string;
  oldPrice: number | null;
  newPrice: number | null;
}

interface PriceChangeReasonModalProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (reason: string) => void;
  priceChanges: PriceChange[];
}

const priceFieldLabels: Record<string, string> = {
  price: "Harga Normal",
  basePrice: "Harga Dasar",
  promoPrice: "Harga Promo",
  otaPrice: "Harga OTA",
  agentPrice: "Harga Agen",
  marketplacePrice: "Harga Marketplace",
};

const PriceChangeReasonModal: React.FC<PriceChangeReasonModalProps> = ({
  isOpen,
  onClose,
  onSubmit,
  priceChanges,
}) => {
  const [reason, setReason] = useState("");
  const [error, setError] = useState("");

  const handleSubmit = () => {
    if (!reason.trim()) {
      setError("Alasan perubahan harga wajib diisi");
      return;
    }

    onSubmit(reason);
    setReason("");
    setError("");
  };

  const handleClose = () => {
    setReason("");
    setError("");
    onClose();
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50">
      <div className="bg-white rounded-lg shadow-xl w-full max-w-2xl mx-4 max-h-[90vh] overflow-y-auto">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b">
          <h2 className="text-xl font-semibold text-gray-800">
            Alasan Perubahan Harga
          </h2>
          <button
            onClick={handleClose}
            className="text-gray-400 hover:text-gray-600 transition-colors"
          >
            <X size={24} />
          </button>
        </div>

        {/* Body */}
        <div className="p-6 space-y-4">
          {/* Show which prices changed */}
          <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
            <h3 className="font-medium text-blue-900 mb-3">
              Perubahan Harga Terdeteksi:
            </h3>
            <div className="space-y-2">
              {priceChanges.map((change, index) => (
                <div key={index} className="flex justify-between items-center text-sm">
                  <span className="text-gray-700 font-medium">
                    {priceFieldLabels[change.field] || change.field}:
                  </span>
                  <span className="text-gray-600">
                    {change.oldPrice ? formatRupiah(change.oldPrice) : "Rp 0"}
                    <span className="mx-2">→</span>
                    {change.newPrice ? formatRupiah(change.newPrice) : "Rp 0"}
                  </span>
                </div>
              ))}
            </div>
          </div>

          {/* Reason input */}
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Alasan Perubahan <span className="text-red-500">*</span>
            </label>
            <textarea
              value={reason}
              onChange={(e) => {
                setReason(e.target.value);
                setError("");
              }}
              placeholder="Contoh: High season Lebaran, Penyesuaian biaya vendor, Promo khusus, dll."
              className={`w-full px-3 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 resize-none ${
                error ? "border-red-500" : "border-gray-300"
              }`}
              rows={4}
            />
            {error && (
              <p className="text-red-500 text-sm mt-1">{error}</p>
            )}
          </div>

          {/* Info box */}
          <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-3">
            <p className="text-sm text-yellow-800">
              <strong>Catatan:</strong> Alasan perubahan harga akan tercatat di
              riwayat dan dapat dilihat oleh tim operasional dan finance.
            </p>
          </div>
        </div>

        {/* Footer */}
        <div className="flex justify-end gap-3 p-6 border-t">
          <button
            onClick={handleClose}
            className="px-4 py-2 text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors"
          >
            Batal
          </button>
          <button
            onClick={handleSubmit}
            className="px-4 py-2 text-white bg-blue-600 hover:bg-blue-700 rounded-lg transition-colors"
          >
            Simpan Perubahan
          </button>
        </div>
      </div>
    </div>
  );
};

export default PriceChangeReasonModal;
