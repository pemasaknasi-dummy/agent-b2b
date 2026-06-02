import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';

class PrivateTripCard extends StatelessWidget {
  final Map<String, dynamic> trip;

  const PrivateTripCard({super.key, required this.trip});

  String formatViews(dynamic views) {
    int number = (views is int) ? views : int.tryParse(views.toString()) ?? 0;

    String formatNumber(double number, String suffix) {
      String str = number.toStringAsFixed(1);
      if (str.endsWith('.0')) {
        str = str.substring(0, str.length - 2);
      }
      return "$str$suffix";
    }

    if (number >= 1000000) {
      return formatNumber(number / 1000000, "jt");
    } else if (number >= 1000) {
      return formatNumber(number / 1000, "rb");
    } else {
      return number.toString();
    }
  }

  String formatSocialProof(dynamic count) {
    int number = (count is int) ? count : int.tryParse(count.toString()) ?? 0;

    if (number >= 1000000) {
      final val = number / 1000000;
      String str = val.toStringAsFixed(1);
      if (str.endsWith('.0')) str = str.substring(0, str.length - 2);
      return "${str}jt+";
    } else if (number >= 1000) {
      final val = number / 1000;
      String str = val.toStringAsFixed(1);
      if (str.endsWith('.0')) str = str.substring(0, str.length - 2);
      return "${str}rb+";
    } else {
      return number.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = trip["cardTitle"] ?? "Untitled Trip";
    final subtitle = trip["subtitle"]?.toString() ?? "";
    final imageUrl = trip["image"];
    final days = trip['days']?.toString() ?? "0";

    //* Rating and social proof from API
    final rating = trip['rating'];
    final totalOrdered = trip['buyers'];

    //* Price for Private Trip
    final priceStr = trip["privateTripPrice"]?.toString();
    final int price = priceStr != null ? (int.tryParse(priceStr) ?? 0) : 0;

    int minPax = 1;
    int maxPax = 1;
    final tiers = trip['guaranteeTiers'] as List<dynamic>? ?? [];
    if (tiers.isNotEmpty) {
      minPax = tiers
          .map((e) => int.tryParse(e['pax']?.toString() ?? '1') ?? 1)
          .reduce(math.min);
      maxPax = tiers
          .map((e) => int.tryParse(e['pax']?.toString() ?? '1') ?? 1)
          .reduce(math.max);
    }

    String bestPaxRange = "";
    if (maxPax > 2) {
      bestPaxRange = "${maxPax - 2}-$maxPax";
    } else if (maxPax > 1) {
      bestPaxRange = "1-$maxPax";
    } else {
      bestPaxRange = "$maxPax";
    }

    return GestureDetector(
      onTap: () {
        final tripId = int.tryParse(trip["id"].toString()) ?? 0;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DetailTrip(tripId: tripId, isPrivateTrip: true),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Image Section
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: AspectRatio(
                    aspectRatio: 4 / 3.5,
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) => Image.asset(
                              "assets/empty_image.webp",
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            "assets/empty_image.webp",
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                  ),
                ),

                //* Duration badge (bottom right)
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0XFFFE5E00),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          "$days Hari",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            //* Content Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* Trip title
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),

                    //* Subtitle
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],

                    const Spacer(),

                    //* Rating + Social proof
                    if (rating != null || totalOrdered != null) ...[
                      Row(
                        children: [
                          if (rating != null) ...[
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              double.tryParse(
                                    rating.toString(),
                                  )?.toStringAsFixed(1) ??
                                  "0",
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                          if (rating != null && totalOrdered != null)
                            Text(
                              " • ",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          if (totalOrdered != null)
                            Expanded(
                              child: Text(
                                "${formatSocialProof(totalOrdered)} user membeli",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],

                    Divider(color: Colors.grey.shade200, height: 16),

                    //* Price section for Private Trip
                    Text(
                      "MULAI DARI",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatter.formatPrice(price),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0XFFFE5E00), // Orange color
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 2, left: 4),
                          child: Text(
                            "/pax",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    //* Pax Info Box
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.local_offer_outlined,
                            size: 12,
                            color: Color(0XFFFE5E00),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black87,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Harga terbaik untuk ",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  TextSpan(
                                    text: "$bestPaxRange peserta",
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ". Private trip tersedia mulai ",
                                  ),
                                  TextSpan(
                                    text: "$minPax orang",
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
