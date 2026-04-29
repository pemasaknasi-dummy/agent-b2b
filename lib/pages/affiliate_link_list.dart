// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/affiliate_link_detail.dart';

class AffiliateLinkList extends StatelessWidget {
  final List<dynamic> linkPerformance;

  const AffiliateLinkList({super.key, required this.linkPerformance});

  @override
  Widget build(BuildContext context) {
    //* Sort by bought/purchases descending
    final sorted = List<dynamic>.from(linkPerformance)
      ..sort((a, b) {
        final boughtA = (a['bought'] ?? a['purchases'] ?? 0) as num;
        final boughtB = (b['bought'] ?? b['purchases'] ?? 0) as num;
        return boughtB.compareTo(boughtA);
      });

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Daftar Link Destinasimu",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: sorted.isEmpty
          ? const Center(
              child: Text(
                "Belum ada data performa link.",
                style: TextStyle(color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                return _buildAffiliateLinkCard(context, sorted[index]);
              },
            ),
    );
  }

  Widget _buildAffiliateLinkCard(BuildContext context, dynamic item) {
    final title = item['tripTitle'] ?? '-';
    final estimatedCommission = item['estimatedCommission'] ?? 0;
    final clicks = item['clicks'] ?? 0;
    final bought = item['bought'] ?? item['purchases'] ?? 0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AffiliateLinkDetail(linkData: item)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        "Komisi Kamu",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        Formatter.formatPriceWithDecimal(estimatedCommission),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Image.asset(
                        "assets/icons/icon_cursor.webp",
                        width: 15,
                        height: 15,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "$clicks Klik",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Image.asset(
                        "assets/icons/icon_purchase.webp",
                        width: 15,
                        height: 15,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "$bought Dibeli",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.chevron_right, color: Color(0xFF1B75BC)),
            ),
          ],
        ),
      ),
    );
  }
}
