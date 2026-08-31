import { Dispatch, SetStateAction } from "react";
import { ArrowRight, FileText, X } from "lucide-react";
import dayjs from "dayjs";

interface InvoiceHistoryModalProps {
  setIsInvoiceHistoryModalOpen: Dispatch<SetStateAction<boolean>>;
  allInvoices: any[];
  id: number | string;
}

export function InvoiceHistoryModal({
  setIsInvoiceHistoryModalOpen,
  allInvoices,
  id,
}: InvoiceHistoryModalProps) {
  return (
    <div className="fixed inset-0 z-[9999] flex items-center justify-center bg-black/50 backdrop-blur-sm p-4">
      <div className="bg-white rounded-2xl shadow-xl w-full max-w-md overflow-hidden animate-in fade-in zoom-in-95 duration-200">
        <div className="p-5 border-b border-gray-100 flex justify-between items-center bg-gray-50">
          <h3 className="font-bold text-gray-800 flex items-center gap-2 text-sm">
            <FileText className="w-5 h-5 text-blue-500" /> Riwayat Invoice
          </h3>
          <button
            type="button"
            onClick={() => setIsInvoiceHistoryModalOpen(false)}
            className="text-gray-400 hover:text-gray-600 transition-colors p-1 border-0 bg-transparent cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>
        <div className="p-2 max-h-[60vh] overflow-y-auto">
          {allInvoices.map((inv: any, index: number) => {
            const isLatest = index === 0;
            return (
              <button
                type="button"
                key={inv.id || index}
                onClick={() => {
                  window.open(
                    `/booking/${id}/invoice?inv=${inv.invoiceNumber || inv.orderId}`,
                    "_blank"
                  );
                  setIsInvoiceHistoryModalOpen(false);
                }}
                className="w-full flex items-center justify-between p-4 hover:bg-gray-50 rounded-xl transition-colors border-b border-gray-100 last:border-0 cursor-pointer text-left"
              >
                <div>
                  <p className="font-bold text-gray-800 text-sm flex items-center gap-2">
                    {inv.invoiceNumber || inv.orderId}
                    {isLatest && (
                      <span className="text-[10px] bg-blue-100 text-blue-700 px-2 py-0.5 rounded-full font-semibold">
                        TERBARU
                      </span>
                    )}
                  </p>
                  <p className="text-xs text-gray-500 mt-1 font-mono">
                    {inv.createdAt
                      ? `${dayjs(inv.createdAt).format("D MMM YYYY, HH:mm")} WIB`
                      : "-"}
                  </p>
                </div>
                <ArrowRight className="w-4 h-4 text-gray-300" />
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
