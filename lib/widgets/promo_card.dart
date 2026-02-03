import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';

class PromoCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String description;
  final int discountAmount;
  final String discountMode;
  final DateTime? purchaseFrom;
  final DateTime? purchaseTo;
  final DateTime? usageFrom;
  final DateTime? usageTo;
  final int quotaMinimum;
  final String terms;
  final VoidCallback onClaim;

  const PromoCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.discountAmount,
    required this.discountMode,
    this.purchaseFrom,
    this.purchaseTo,
    this.usageFrom,
    this.usageTo,
    required this.quotaMinimum,
    required this.terms,
    required this.onClaim,
  });

  String get _discountText {
    if (discountMode == 'percentage') {
      return "Diskon up to $discountAmount%";
    } else {
      return "Diskon up to ${Formatter.formatPrice(discountAmount)}";
    }
  }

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
          //* Banner Image
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholderImage();
                },
              ),
            )
          else
            _buildPlaceholderImage(),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 16),

                //* Description Section Header
                const Text(
                  "Deskripsi Promo",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),

                //* Description Content
                Html(
                  data: description.isEmpty ? "<p>Tidak ada deskripsi</p>" : description,
                  style: {
                    "body": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      fontSize: FontSize(14),
                      color: Colors.black87,
                      lineHeight: const LineHeight(1.5),
                    ),
                    "p": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                  },
                ),

                const SizedBox(height: 24),

                //* Info Box
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //* Discount
                      Text(
                        _discountText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      //* Two Column Layout
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //* Left Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Periode Pembelian",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDateRange(purchaseFrom, purchaseTo, dateFmt),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "Platform",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Mobile",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(width: 20),
                          
                          //* Right Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Periode Pemakaian",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDateRange(usageFrom, usageTo, dateFmt),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "Peserta Minimum",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "$quotaMinimum Peserta",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                //* Terms & Conditions
                const Text(
                  "Syarat & Ketentuan",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Html(
                  data: terms.isEmpty ? "<p>Tidak ada syarat dan ketentuan</p>" : terms,
                  style: {
                    "body": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      fontSize: FontSize(14),
                      color: Colors.black87,
                      lineHeight: const LineHeight(1.6),
                    ),
                    "p": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                    "ol": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.only(left: 20),
                    ),
                    "ul": Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.only(left: 20),
                    ),
                    "li": Style(
                      margin: Margins.only(bottom: 8),
                    ),
                  },
                ),

                const SizedBox(height: 24),

                //* Claim Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFBD101),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildPlaceholderImage() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: Container(
        height: 180,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: Icon(
          Icons.local_offer,
          size: 64,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }

  String _formatDateRange(DateTime? from, DateTime? to, DateFormat format) {
    if (from == null || to == null) {
      return "Tidak terbatas";
    }
    
    final fromStr = format.format(from).replaceAll(' ', ' ');
    final toStr = format.format(to).replaceAll(' ', ' ');
    
    return "$fromStr–$toStr";
  }
}