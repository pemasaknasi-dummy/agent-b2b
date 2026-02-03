import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/helpers/responsive_helper.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/search_results.dart';

class TravelCards extends StatefulWidget {
  final String title;
  final String? filterSection;
  final Gradient? backgroundGradient;
  final Color textColor;

  const TravelCards({
    super.key,
    required this.title,
    required this.filterSection,
    this.backgroundGradient,
    this.textColor = Colors.black,
  });

  @override
  State<TravelCards> createState() => _TravelCardsState();
}

class _TravelCardsState extends State<TravelCards> {
  bool isLoading = true;

  final String? baseUrl = dotenv.env['API_BASE_URL'];

  late Future<List<dynamic>>? _tripsFuture;

  String? buildPromoLabel(List<dynamic>? promos) {
    if (promos == null || promos.isEmpty) return null;

    final firstName = promos.first['name'] as String?;
    if (firstName == null || firstName.isEmpty) return null;

    final extraCount = promos.length - 1;

    return extraCount > 0
        ? '$firstName ($extraCount+)'
        : firstName;
  }


  Future<List<dynamic>> fetchTrips() async {
    final apiUrl = dotenv.env['API_BASE_URL'];

    //* Build URL based on filterSection
    final query = widget.filterSection != null
        ? "?section=${widget.filterSection}&page=1&pageSize=4"
        : "?page=1&pageSize=4";

    final url = Uri.parse("$apiUrl/trips$query");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map && decoded.containsKey("items")) {
        return decoded["items"]; //* trips array
      }
      throw Exception("Unexpected JSON structure: $decoded");
    } else {
      throw Exception("Failed to load trips: ${response.reasonPhrase}");
    }
  }

  String truncate(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    return '${text.substring(0, maxChars)}...';
  }

  @override
  void initState() {
    super.initState();
    _tripsFuture = fetchTrips();
  }

  @override
  Widget build(BuildContext context) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(
      gradient: widget.backgroundGradient,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        //* Heading Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            widget.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: widget.textColor,
            ),
          ),
        ),

        const SizedBox(height: 16),

        //* Grid with API
        FutureBuilder<List<dynamic>>(
          future: _tripsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 300,
                child: Center(child: CircularProgressIndicator()),
              );
            } else if (snapshot.hasError) {
              return SizedBox(
                height: 300,
                child: Center(child: Text("Error: Koneksi bermasalah")),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const SizedBox(
                height: 300,
                child: Center(child: Text("No trips available")),
              );
            }

            final trips = snapshot.data!;
            final filteredTrips = trips;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveHelper.getCrossAxisCount(context),
                childAspectRatio: ResponsiveHelper.getChildAspectRatio(context),
                crossAxisSpacing: ResponsiveHelper.getSpacing(context),
                mainAxisSpacing: ResponsiveHelper.getSpacing(context),
              ),
              itemCount: filteredTrips.length,
              itemBuilder: (context, index) {
                final trip = filteredTrips[index];

                final categories = (trip["categories"] as List?)
                    ?.map((cat) => cat?["name"]?.toString() ?? "")
                    .where((name) => name.isNotEmpty)
                    .toList() ?? [];
                
                final String? imageUrl = trip["image"];
                final title = trip["title"] ?? "Untitled Trip";
                // final rating = trip["rating"]?.toString() ?? "0";
                final views = trip["views"]?.toString() ?? "0";

                final promoPriceStr = trip["promoPrice"]?.toString();
                final priceStr = trip["price"]?.toString();

                final int? promoPrice = promoPriceStr != null ? int.tryParse(promoPriceStr) : null;
                final int? price = priceStr != null ? int.tryParse(priceStr) : null;

                final promos = trip['promos'] as List<dynamic>?;
                final promoLabel = buildPromoLabel(promos);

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
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //* Image with duration badge
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              child: AspectRatio(
                                aspectRatio: 4 / 4,
                                child: imageUrl != null && imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Image.asset(
                                        "assets/empty_image.webp",
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Image.asset(
                                      "assets/empty_image.webp",
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                              ),
                            ),

                            //* Promo red badge
                            if (promoLabel != null)
                              Positioned(
                                top: 8,
                                left: 8,
                                child: _buildPromoBadge(promoLabel),
                              ),

                            //* Duration orange badge
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0XFFFE5E00),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  "${trip['days'] ?? 0} Hari",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        //* Content section
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                //* Category badge
                                if (categories.isNotEmpty)
                                  categories.length >= 2
                                      ? SizedBox(
                                          height: 22,
                                          child: ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: categories.length,
                                            separatorBuilder: (context, index) => const SizedBox(width: 4),
                                            itemBuilder: (context, catIndex) {
                                              return Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade200,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  categories[catIndex],
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        )
                                      : Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            categories[0],
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),

                                const SizedBox(height: 6),

                                //* Title
                                Text(
                                  truncate(title, 20),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                //* Rating with stars
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        "${formatViews(views)} kali dilihat",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),

                                const Spacer(),

                                //* Price
                                (promoPrice != null && price != null && promoPrice < price)
                                    ? Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            Formatter.formatPrice(price),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                              decoration: TextDecoration.lineThrough,
                                              decorationColor: Colors.redAccent,
                                            ),
                                          ),
                                          Text(
                                            Formatter.formatPrice(promoPrice),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        Formatter.formatPrice(price ?? 0),
                                        style: const TextStyle(
                                          fontSize: 16,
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
              },
            );
          },
        ),

        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchResults(
                    filterSection: widget.filterSection,
                  ),
                ),
              );
            },
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F3FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Lihat Semua Paket Trip",
                    style: TextStyle(
                      color: Color(0XFF1B75BC),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Color(0XFF1B75BC),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

      ],
    ),
  );
}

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

  Widget _buildPromoBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B5C),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_offer,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
