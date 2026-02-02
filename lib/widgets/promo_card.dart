import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';

class PromoCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String description;
  final int discountAmount;
  final DateTime usageFrom;
  final DateTime usageTo;
  final int quotaMinimum;
  final String terms;
  final VoidCallback onClaim;

  const PromoCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.discountAmount,
    required this.usageFrom,
    required this.usageTo,
    required this.quotaMinimum,
    required this.terms,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMM yyyy', 'id_ID');

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Banner
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              imageUrl,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                //* Description
                Html(
                  data: description,
                  style: {
                    "body": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      fontSize: FontSize(13),
                      color: Colors.grey.shade600,
                    ),
                    "p": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                  },
                ),

                const SizedBox(height: 20),

                //* Info Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _infoRow(
                        "Diskon",
                        "Up to ${Formatter.formatPrice(discountAmount)}",
                        bold: true,
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        "Periode Promo",
                        "${dateFmt.format(usageFrom)} – ${dateFmt.format(usageTo)}",
                      ),
                      const SizedBox(height: 8),
                      _infoRow(
                        "Periode Pemakaian",
                        "${dateFmt.format(usageFrom)} – ${dateFmt.format(usageTo)}",
                      ),
                      const SizedBox(height: 8),
                      _infoRow("Platform", "Mobile"),
                      const SizedBox(height: 8),
                      _infoRow(
                        "Peserta Minimum",
                        "$quotaMinimum Peserta",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                //* Terms
                const Text(
                  "Syarat & Ketentuan",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Html(
                  data: terms,
                  style: {
                    "body": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      fontSize: FontSize(13),
                      color: Colors.grey.shade600,
                    ),
                    "p": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                  },
                ),
                //* Claim Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFBD101), // Yellow color from image
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      onPressed: onClaim,
                      child: const Text(
                        "Klaim",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}