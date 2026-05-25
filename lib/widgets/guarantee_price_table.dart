import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class GuaranteePriceTable extends StatelessWidget {
  final List<GuaranteeTier> tiers;
  final bool isHighSeason;
  final String title;
  final String? subtitle;

  const GuaranteePriceTable({
    super.key,
    required this.tiers,
    this.isHighSeason = false,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (tiers.isEmpty) return const SizedBox.shrink();

    //* Sort tiers by pax ascending
    final sortedTiers = List<GuaranteeTier>.from(tiers)
      ..sort((a, b) => a.pax.compareTo(b.pax));

    //* Color scheme based on season type
    final Color primaryColor = isHighSeason
        ? const Color(0xFF2563EB) //* Blue
        : const Color(0xFFF97316); //* Orange
    final Color lightBg = isHighSeason
        ? const Color(0xFFEFF6FF) //* Light blue
        : const Color(0xFFFFF7ED); //* Light orange
    final Color dotColor = isHighSeason
        ? const Color(0xFF3B82F6)
        : const Color(0xFFF97316);
    final Color priceColor = isHighSeason
        ? const Color(0xFF2563EB)
        : const Color(0xFFF97316);
    final String iconEmoji = isHighSeason ? "💧" : "🔥";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: lightBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(iconEmoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),

          //* Subtitle
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                subtitle!,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ),

          const SizedBox(height: 16),

          //* Table Header
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    "JUMLAH PESERTA",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "HARGA PER PAX",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          //* Table Rows
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: sortedTiers.asMap().entries.map((entry) {
                final index = entry.key;
                final tier = entry.value;
                final isLast = index == sortedTiers.length - 1;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(color: Colors.grey.shade100),
                          ),
                  ),
                  child: Row(
                    children: [
                      //* Pax indicator
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "${tier.pax} Pax",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),

                      //* Price
                      Expanded(
                        flex: 2,
                        child: Text(
                          Formatter.formatPrice(tier.price),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: priceColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          //* Footer note for high season
          if (isHighSeason)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Berlaku khusus periode high season",
                    style: TextStyle(
                      fontSize: 12,
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 16),
        ],
      ),
    );
  }
}
