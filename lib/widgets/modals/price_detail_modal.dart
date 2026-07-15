import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';

class PriceDetailModal extends StatelessWidget {
  final Map<String, dynamic>? summaryPriceData;
  final String? paymentOption;

  const PriceDetailModal({
    super.key,
    required this.summaryPriceData,
    this.paymentOption,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasItemDetails =
        summaryPriceData != null && summaryPriceData!["item_details"] is List;
    final bool hasRepaymentData =
        summaryPriceData != null && summaryPriceData!["baseAmount"] != null;

    if (!hasItemDetails && !hasRepaymentData) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.47,
        minChildSize: 0.4,
        maxChildSize: 0.5,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, size: 26),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Detail Harga",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  "Tidak ada data harga tersedia",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      );
    }

    if (hasRepaymentData && !hasItemDetails) {
      final int baseAmount =
          (summaryPriceData!["baseAmount"] as num?)?.toInt() ?? 0;
      final int additionalAmount =
          (summaryPriceData!["additionalAmount"] as num?)?.toInt() ?? 0;
      final int totalAmount =
          (summaryPriceData!["totalAmount"] as num?)?.toInt() ?? 0;

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.35,
        minChildSize: 0.3,
        maxChildSize: 0.5,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, size: 26),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Detail Harga Pelunasan",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Sisa Tagihan Utama"),
                          Text(
                            Formatter.formatPrice(baseAmount),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      if (additionalAmount > 0) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Tambahan Aktivitas"),
                            Text(
                              Formatter.formatPrice(additionalAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Tagihan",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            Formatter.formatPrice(totalAmount),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    final items = summaryPriceData!["item_details"] as List<dynamic>? ?? [];
    final totalAmount =
        (summaryPriceData!["totalAmount"] as num?)?.toInt() ?? 0;

    // Categorize items
    final List<Map<String, dynamic>> tripItems = [];
    final List<Map<String, dynamic>> additionalItems = [];
    final List<Map<String, dynamic>> promoDiscountItems = [];
    final List<Map<String, dynamic>> cashbackDiscountItems = [];
    final List<Map<String, dynamic>> voucherCashbackItems = [];
    final List<Map<String, dynamic>> adminFeeItems = [];

    for (var item in items) {
      final map = Map<String, dynamic>.from(item as Map);
      final id = (map["id"]?.toString() ?? "").toLowerCase();
      final name = (map["name"]?.toString() ?? "").toLowerCase();
      final price = (map["price"] as num?)?.toInt() ?? 0;

      // Biaya Layanan Transaksi (admin-fee-dp) - only shown when paymentOption == "dp"
      if (id.contains("admin-fee")) {
        if (paymentOption == "dp") {
          adminFeeItems.add(map);
        }
        // Skip admin fee if not dp payment
      } else if (id.contains("cashback")) {
        // Cashback items (immediate discount - show as "Cashback Potongan")
        cashbackDiscountItems.add(map);
      } else if (id.contains("voucher")) {
        // Voucher items (future reward - show as "Cashback yang akan didapatkan" with yellow box)
        voucherCashbackItems.add(map);
      } else if (id.contains("promo")) {
        // Promo discount items
        promoDiscountItems.add(map);
      } else if (price < 0 ||
          name.contains("diskon") ||
          name.contains("promo")) {
        // Fallback: check name and price for discounts
        promoDiscountItems.add(map);
      } else if (id.contains("trip-") ||
          name.contains("snorkeling di peucang") ||
          name.contains("open trip") ||
          name.contains("pulau") ||
          items.indexOf(item) == 0) {
        tripItems.add(map);
      } else {
        additionalItems.add(map);
      }
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.47,
      minChildSize: 0.4,
      maxChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* Header row with close button + title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, size: 26),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Detail Harga",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 12),

                //* Main price box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //* Harga Trip Section
                      if (tripItems.isNotEmpty) ...[
                        const Text(
                          "Harga Trip",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...tripItems.map((item) {
                          final name = item["name"]?.toString() ?? "-";
                          final price = (item["price"] as num?)?.toInt() ?? 0;
                          final quantity =
                              (item["quantity"] as num?)?.toInt() ?? 1;
                          final lineTotal = price * quantity;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(text: name),
                                        if (quantity > 0)
                                          TextSpan(
                                            text: " (x$quantity)",
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                      ],
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  Formatter.formatPrice(lineTotal),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],

                      //* Harga Additional Section
                      const Text(
                        "Harga Additional",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (additionalItems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            "Tidak ada harga additional",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        )
                      else
                        ...additionalItems.map((item) {
                          final name = item["name"]?.toString() ?? "-";
                          final price = (item["price"] as num?)?.toInt() ?? 0;
                          final quantity =
                              (item["quantity"] as num?)?.toInt() ?? 1;
                          final lineTotal = price * quantity;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(text: name),
                                        if (quantity > 0)
                                          TextSpan(
                                            text: " (x$quantity)",
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                      ],
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  Formatter.formatPrice(lineTotal),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                      //* Biaya Layanan Transaksi Section (only for DP payment)
                      if (adminFeeItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Biaya Admin",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...adminFeeItems.map((item) {
                              final name = item["name"]?.toString() ?? "-";
                              final price =
                                  (item["price"] as num?)?.toInt() ?? 0;
                              final quantity =
                                  (item["quantity"] as num?)?.toInt() ?? 1;
                              final adminFees = price * quantity;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text.rich(
                                        TextSpan(
                                          children: [TextSpan(text: name)],
                                        ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      Formatter.formatPrice(adminFees),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ],

                      //* Diskon Promo Section
                      if (promoDiscountItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Diskon Promo",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...promoDiscountItems.map((item) {
                                final name = item["name"]?.toString() ?? "-";
                                final price =
                                    (item["price"] as num?)?.toInt() ?? 0;
                                final quantity =
                                    (item["quantity"] as num?)?.toInt() ?? 1;
                                final lineTotal = (price * quantity).abs();

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          quantity > 1
                                              ? "$name (x$quantity)"
                                              : name,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        Formatter.formatPrice(lineTotal),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.green.shade800,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],

                      //* Diskon Voucher Section
                      if (voucherCashbackItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Cashback Potongan",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...voucherCashbackItems.map((item) {
                                final name = item["name"]?.toString() ?? "-";
                                final price =
                                    (item["price"] as num?)?.toInt() ?? 0;
                                final quantity =
                                    (item["quantity"] as num?)?.toInt() ?? 1;
                                final lineTotal = price * quantity;
                                // Backend sends discount as negative; show as positive amount
                                final displayAmount = lineTotal.abs();

                                // Extract cashback name (remove "Cashback: " prefix if present)
                                final displayName = name.replaceFirst(
                                  RegExp(
                                    r'^Cashback:\s*',
                                    caseSensitive: false,
                                  ),
                                  '',
                                );

                                // Extract percentage if present in name (e.g., "10%")
                                String displayText = displayName;
                                final percentMatch = RegExp(
                                  r'(\d+)%',
                                ).firstMatch(displayName);
                                if (percentMatch != null) {
                                  percentMatch.group(1);
                                  displayText = displayName;
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          quantity > 1
                                              ? "$displayText untuk (x$quantity) Peserta"
                                              : "$displayText untuk (x$quantity) Peserta",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        Formatter.formatPrice(displayAmount),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.green.shade800,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],

                      //* Diskon Cashback Section
                      if (cashbackDiscountItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Cashback yang akan didapatkan",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...cashbackDiscountItems.map((item) {
                                final name = item["name"]?.toString() ?? "-";
                                final price =
                                    (item["price"] as num?)?.toInt() ?? 0;
                                final quantity =
                                    (item["quantity"] as num?)?.toInt() ?? 1;
                                final lineTotal = price * quantity;
                                // Backend sends voucher as negative (discount); show as positive "cashback akan didapatkan"
                                final displayAmount = lineTotal.abs();

                                // Extract cashback name (remove "Cashback: " prefix if present)
                                final displayName = name.replaceFirst(
                                  RegExp(
                                    r'^Cashback:\s*',
                                    caseSensitive: false,
                                  ),
                                  '',
                                );

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          quantity > 1
                                              ? "$displayName untuk (x$quantity) Peserta"
                                              : "$displayName untuk (x$quantity) Peserta",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        Formatter.formatPrice(displayAmount),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.green.shade800,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        //* Yellow info box (only for voucher-xxx)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD604),
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(8),
                            ),
                          ),
                          child: const Text(
                            "Penggunaan cashback hanya bisa digunakan untuk pembelian selanjutnya.",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      //* Total Harga
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Harga",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            Formatter.formatPrice(totalAmount),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50),
              ],
            ),
          ),
        );
      },
    );
  }
}
