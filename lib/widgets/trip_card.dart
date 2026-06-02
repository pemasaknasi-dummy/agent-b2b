import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/helpers/promo_helper.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';

class TripCard extends StatelessWidget {
  final Map<String, dynamic> trip;
  final bool isAffiliate;

  const TripCard({super.key, required this.trip, this.isAffiliate = false});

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

  String truncate(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    return '${text.substring(0, maxChars)}...';
  }

  //* Build schedule info widget based on availability type
  Widget _buildScheduleInfo(BuildContext context) {
    final availability = trip['availability'] as Map<String, dynamic>?;
    final String type = availability?['type']?.toString() ?? 'unavailable';

    // 1) Trip Tidak Tersedia → "Jadwal Tidak Tersedia"
    if (type == 'unavailable') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEB),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.event_busy, size: 12, color: Color(0xFFD32F2F)),
            SizedBox(width: 4),
            Text(
              "Jadwal Tidak Tersedia",
              style: TextStyle(
                color: Color(0xFFD32F2F),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    // 2) Trip Sudah Penuh → "Cek Jadwal Lainnya >"
    if (type == 'full') {
      return GestureDetector(
        onTap: () {
          final tripId = int.tryParse(trip["id"].toString()) ?? 0;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailTrip(tripId: tripId)),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            "Cek Jadwal Lainnya",
            style: TextStyle(
              color: Colors.black,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    // 3) Available / Limited → calendar icon + date range
    final dateRange = trip['dateRangeThisWeek'] as Map<String, dynamic>?;
    String formattedDate = '';

    if (dateRange != null) {
      try {
        final startDate = DateTime.parse(dateRange['start'].toString());
        final endDate = DateTime.parse(dateRange['end'].toString());
        final startDay = DateFormat('dd').format(startDate);
        final endDay = DateFormat('dd').format(endDate);
        final monthYear = DateFormat('MMM yyyy').format(endDate);

        if (startDate.month == endDate.month &&
            startDate.year == endDate.year) {
          formattedDate = '$startDay - $endDay $monthYear';
        } else {
          final startMonthYear = DateFormat('MMM yyyy').format(startDate);
          formattedDate = '$startDay $startMonthYear - $endDay $monthYear';
        }
      } catch (_) {
        formattedDate = '';
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today, size: 12, color: Colors.black),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              formattedDate,
              style: TextStyle(
                color: Colors.black,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  //* Determine availability status from API fields
  Map<String, dynamic> _getAvailabilityStatus() {
    final bool hasAvailable = trip['hasAvailableDateThisWeek'] == true;

    if (!hasAvailable) {
      return {
        'text': 'Trip Tidak Tersedia',
        'icon': Icons.person_outline,
        'bgColor': Colors.red,
        'textColor': Colors.white,
        'iconColor': Colors.white,
      };
    }

    final int quota =
        int.tryParse(trip['quotaThisWeek']?.toString() ?? '0') ?? 0;

    if (quota <= 0) {
      return {
        'text': 'Trip Sudah Penuh',
        'icon': Icons.person_outline,
        'bgColor': Colors.grey,
        'textColor': Colors.white,
        'iconColor': Colors.white,
      };
    } else if (quota <= 5) {
      return {
        'text': 'Kuota Tinggal $quota',
        'icon': Icons.person_outline,
        'bgColor': const Color(0XFFFFD604),
        'textColor': Colors.black,
        'iconColor': Colors.black,
      };
    } else {
      return {
        'text': 'Trip Tersedia',
        'icon': Icons.person_outline,
        'bgColor': Colors.green,
        'textColor': Colors.white,
        'iconColor': Colors.white,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = trip["title"] ?? "Untitled Trip";
    final subtitle = trip["subtitle"]?.toString() ?? "";
    final imageUrl = trip["image"];
    final views = trip["views"]?.toString() ?? "0";
    final days = trip['days']?.toString() ?? "0";

    final promoPriceStr = trip["promoPrice"]?.toString();
    final priceStr = trip["price"]?.toString();

    final int? promoPrice = promoPriceStr != null
        ? int.tryParse(promoPriceStr)
        : null;
    final int? price = priceStr != null ? int.tryParse(priceStr) : null;

    final promos = trip['promos'] as List<dynamic>?;
    final promoLabel = PromoHelper.buildPromoLabel(promos);

    final availability = _getAvailabilityStatus();

    //* Rating and social proof from API
    final rating = trip['rating'];
    final totalOrdered = trip['buyers'];

    return GestureDetector(
      onTap: () {
        final tripId = int.tryParse(trip["id"].toString()) ?? 0;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailTrip(
              tripId: tripId,
              isAffiliate: isAffiliate,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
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

                //* Views badge (top right)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.visibility_outlined,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${formatViews(views)} Dilihat",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* Promo label
                    if (promoLabel != null) ...[
                      Row(
                        children: [
                          const Text("🔥 ", style: TextStyle(fontSize: 11)),
                          Expanded(
                            child: Text(
                              promoLabel,
                              style: const TextStyle(
                                color: Color(0XFFFE5E00),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                    ],

                    //* Schedule link / info based on availability
                    _buildScheduleInfo(context),

                    const SizedBox(height: 4),

                    //* Availability status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: availability['bgColor'],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            availability['icon'],
                            size: 11,
                            color: availability['iconColor'],
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              availability['text'],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: availability['textColor'],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 5),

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
                      const SizedBox(height: 1),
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
                              color: Color(0xFFFF9A03),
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
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFF9A03),
                              ),
                            ),
                          ],
                          if (rating != null && totalOrdered != null)
                            Text(
                              " • ",
                              style: TextStyle(
                                fontSize: 10,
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
                      const SizedBox(height: 5),
                    ],

                    //* Price section
                    if (promoPrice != null &&
                        price != null &&
                        promoPrice < price) ...[
                      Text(
                        Formatter.formatPrice(promoPrice),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ] else ...[
                      Text(
                        Formatter.formatPrice(price ?? 0),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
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
