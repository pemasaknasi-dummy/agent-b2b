import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/helpers/promo_helper.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';

class TripCard extends StatelessWidget {
  final Map<String, dynamic> trip;

  const TripCard({
    super.key,
    required this.trip,
  });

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
      return formatNumber(number / 1000000, "M");
    } else if (number >= 1000) {
      return formatNumber(number / 1000, "K");
    } else {
      return number.toString();
    }
  }

  String truncate(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    return '${text.substring(0, maxChars)}...';
  }

  String? buildPromoLabel(List<dynamic>? promos) {
    if (promos == null || promos.isEmpty) return null;

    final firstName = promos.first['name'] as String?;
    if (firstName == null || firstName.isEmpty) return null;

    final extraCount = promos.length - 1;
    return extraCount > 0 ? '$firstName (+$extraCount)' : firstName;
  }

  @override
  Widget build(BuildContext context) {
    final title = trip["title"] ?? "Untitled Trip";
    final imageUrl = trip["image"];
    final categories = (trip["categories"] as List?)
            ?.map((cat) => cat?["name"]?.toString() ?? "")
            .where((name) => name.isNotEmpty)
            .toList() ??
        [];
    final views = trip["views"]?.toString() ?? "0";

    final promoPriceStr = trip["promoPrice"]?.toString();
    final priceStr = trip["price"]?.toString();

    final int? promoPrice =
        promoPriceStr != null ? int.tryParse(promoPriceStr) : null;
    final int? price = priceStr != null ? int.tryParse(priceStr) : null;

    final promos = trip['promos'] as List<dynamic>?;
    final promoLabel = PromoHelper.buildPromoLabel(promos);

    return GestureDetector(
      onTap: () {
        final tripId = int.tryParse(trip["id"].toString()) ?? 0;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailTrip(tripId: tripId),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(12)),
                  child: AspectRatio(
                    aspectRatio: 4 / 4,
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

                //* Promo badge
                if (promoLabel != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3B5C),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        promoLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                //* Duration
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0XFFFE5E00),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "${trip['days'] ?? 0} Hari",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            //* Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (categories.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          categories.first,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),

                    const SizedBox(height: 4),

                    Text(
                      truncate(title, 20),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      "${formatViews(views)} kali dilihat",
                      style:
                          TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),

                    const Spacer(),

                    if (promoPrice != null &&
                        price != null &&
                        promoPrice < price)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Formatter.formatPrice(price),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            Formatter.formatPrice(promoPrice),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        Formatter.formatPrice(price ?? 0),
                        style: const TextStyle(
                          fontSize: 15,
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
    );
  }
}
