import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/pages/search_filter.dart';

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

  Future<List<dynamic>> fetchTrips() async {
    final apiUrl = dotenv.env['API_BASE_URL'];
    final url = Uri.parse("$apiUrl/trips");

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

  @override
  void initState() {
    super.initState();
    _tripsFuture = fetchTrips();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      height: 360,
      decoration: BoxDecoration(
        gradient: widget.backgroundGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Heading Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: widget.textColor,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SearchFilter(
                          filterSection: widget.filterSection,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_ios, size: 16),
                  color: widget.textColor,
                ),
              ],
            ),
          ),

          //* Horizontal List with API
          SizedBox(
            height: 270,
            child: FutureBuilder<List<dynamic>>(
              future: _tripsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No trips available"));
                }

                final trips = snapshot.data!;

                //* filter by section if provided
                final filteredTrips = widget.filterSection == null
                    ? trips
                    : trips.where((trip) {
                        final sections = (trip["sections"] as List?)?.cast<String>() ?? [];
                        return sections.contains(widget.filterSection);
                      }).toList();

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredTrips.length,
                  itemBuilder: (context, index) {
                    final trip = filteredTrips[index];

                    final category = (trip["categories"] as List?)?.isNotEmpty == true
                        ? (trip["categories"]?[0]?["name"] ?? "General")
                        : "General";
                    
                    final String? imageUrl = trip["image"];
                    final title = trip["title"] ?? "Untitled Trip";
                    final rating = trip["rating"]?.toString() ?? "0";
                    final views = trip["views"]?.toString() ?? "0";

                    final promoPriceStr = trip["promoPrice"]?.toString();
                    final priceStr = trip["price"]?.toString();

                    //* Convert safely to int
                    final int? promoPrice = promoPriceStr != null ? int.tryParse(promoPriceStr) : null;
                    final int? price = priceStr != null ? int.tryParse(priceStr) : null;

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
                        width: 180,
                        padding:const EdgeInsets.only(bottom: 5),
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300)
                        ),
                        child: SizedBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      //* Image
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                        child: imageUrl != null && imageUrl.isNotEmpty
                                            ? Image.network(
                                                imageUrl,
                                                height: 120,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Image.asset(
                                                  "assets/empty_image.webp",
                                                  height: 120,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                ),
                                              )
                                            : Image.asset(
                                                "assets/empty_image.webp",
                                                height: 120,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                              ),
                                      ),

                                      //* Duration yellow badge
                                      Positioned(
                                        bottom: 1,
                                        right: 1,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFEB3B),
                                            borderRadius: BorderRadius.circular(3),
                                            border: Border.all(color: Colors.white, width: 1),
                                          ),
                                          child: Text(
                                            "${trip['days'] ?? 0} Hari",
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  //* Category
                                  Container(
                                    margin: EdgeInsets.symmetric(horizontal: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      category,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  //* Title
                                  Container(
                                    margin: EdgeInsets.symmetric(horizontal: 8),
                                    child: Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  //* Rating + Views
                                  Container(
                                    margin: EdgeInsets.symmetric(horizontal: 8),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.star,
                                          size: 16, color: Colors.amber),
                                        Text(
                                          rating.toString(),
                                          style: TextStyle(fontSize: 12),
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          "•${formatViews(views)} kali dilihat",
                                          style: TextStyle(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              //* Price (with promo handling)
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                child: (promoPrice != null && price != null && promoPrice < price)
                                    ? Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            Formatter.formatPrice(price),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                              decoration: TextDecoration.lineThrough,
                                            ),
                                          ),
                                          Text(
                                            Formatter.formatPrice(promoPrice),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        Formatter.formatPrice(price ?? 0),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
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
}
