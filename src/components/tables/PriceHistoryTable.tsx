import React from "react";
import { formatRupiah } from "../../utils/format-rupiah";

interface PriceChangeLog {
  id: number;
  priceField: string;
  oldPrice: number | null;
  newPrice: number | null;
  reason: string;
  createdAt: string;
  changedByUser: {
    id: number;
    name: string;
    email: string;
  };
}

interface PriceHistoryTableProps {
  logs: PriceChangeLog[];
}

const priceFieldLabels: Record<string, string> = {
  price: "Harga Normal",
  basePrice: "Harga Dasar",
  promoPrice: "Harga Promo",
  otaPrice: "Harga OTA",
  agentPrice: "Harga Agen",
  marketplacePrice: "Harga Marketplace",
};

const PriceHistoryTable: React.FC<PriceHistoryTableProps> = ({ logs }) => {
  if (!logs || logs.length === 0) {
    return (
      <div className="text-center py-8 text-gray-500">
        Belum ada perubahan harga
      </div>
    );
  }

  const calculateDifference = (oldPrice: number | null, newPrice: number | null) => {
    const old = oldPrice || 0;
    const newP = newPrice || 0;
    return newP - old;
  };

  const formatDate = (dateString: string) => {
    const date = new Date(dateString);
    return date.toLocaleDateString("id-ID", {
      year: "numeric",
      month: "long",
      day: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  return (
    <div className="overflow-x-auto">
      <table className="min-w-full divide-y divide-gray-200">
        <thead className="bg-gray-50">
          <tr>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Tanggal
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Jenis Harga
            </th>
            <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
              Harga Lama
            </th>
            <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
              Harga Baru
            </th>
            <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
              Selisih
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Alasan
            </th>
            <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Diubah Oleh
            </th>
          </tr>
        </thead>
        <tbody className="bg-white divide-y divide-gray-200">
          {logs.map((log) => {
            const difference = calculateDifference(log.oldPrice, log.newPrice);
            const isIncrease = difference > 0;
            const isDecrease = difference < 0;

            return (
              <tr key={log.id} className="hover:bg-gray-50">
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {formatDate(log.createdAt)}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                  {priceFieldLabels[log.priceField] || log.priceField}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-right text-gray-600">
                  {log.oldPrice ? formatRupiah(log.oldPrice) : "Rp 0"}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-right text-gray-900 font-medium">
                  {log.newPrice ? formatRupiah(log.newPrice) : "Rp 0"}
                </td>
                <td
                  className={`px-6 py-4 whitespace-nowrap text-sm text-right font-medium ${
                    isIncrease
                      ? "text-green-600"
                      : isDecrease
                      ? "text-red-600"
                      : "text-gray-600"
                  }`}
                >
                  {isIncrease && "+"}
                  {difference !== 0 ? formatRupiah(Math.abs(difference)) : "Rp 0"}
                </td>
                <td className="px-6 py-4 text-sm text-gray-600 max-w-xs">
                  <div className="line-clamp-2" title={log.reason}>
                    {log.reason}
                  </div>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  <div>{log.changedByUser.name}</div>
                  <div className="text-xs text-gray-500">
                    {log.changedByUser.email}
                  </div>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
};

export default PriceHistoryTable;
