import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:travel_buddies_apps/helpers/responsive_helper.dart';
import 'package:travel_buddies_apps/pages/search_results.dart';
import 'package:travel_buddies_apps/widgets/trip_card.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class TravelCards extends StatefulWidget {
  final String title;
  final String? filterSection;
  final Gradient? backgroundGradient;
  final Color textColor;
  final bool isAffiliate;

  const TravelCards({
    super.key,
    required this.title,
    required this.filterSection,
    this.backgroundGradient,
    this.textColor = Colors.black,
    this.isAffiliate = false,
  });

  @override
  State<TravelCards> createState() => _TravelCardsState();
}

class _TravelCardsState extends State<TravelCards> {
  final String? baseUrl = dotenv.env['API_BASE_URL'];

  late Future<List<dynamic>>? _tripsFuture;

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

  @override
  void initState() {
    super.initState();
    _tripsFuture = fetchTrips();
    
    if (widget.filterSection == "popular") {
      AnalyticsService.logViewPopularDestination();
    } else if (widget.filterSection == "recommended") {
      AnalyticsService.logViewRecommendationDestination();
    }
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
                  return TripCard(
                    trip: trip,
                    isAffiliate: widget.isAffiliate,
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
}