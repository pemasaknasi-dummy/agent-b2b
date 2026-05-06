import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:travel_buddies_apps/helpers/responsive_helper.dart';
import 'package:travel_buddies_apps/widgets/trip_card.dart';

class TopTripsSection extends StatefulWidget {
  const TopTripsSection({super.key});

  @override
  State<TopTripsSection> createState() => _TopTripsSectionState();
}

class _TopTripsSectionState extends State<TopTripsSection> {
  late Future<List<dynamic>> _topTripsFuture;

  Future<List<dynamic>> fetchTopTrips() async {
    final apiUrl = dotenv.env['API_BASE_URL'];
    final url = Uri.parse("$apiUrl/trips/top-10?section=recommended");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map && decoded.containsKey("items")) {
        return decoded["items"];
      }
      throw Exception("Unexpected JSON structure: $decoded");
    } else {
      throw Exception("Failed to load top trips: ${response.reasonPhrase}");
    }
  }

  @override
  void initState() {
    super.initState();
    _topTripsFuture = fetchTopTrips();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          //* Section title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Trip Pilihan Minggu Ini",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          const SizedBox(height: 16),

          //* Horizontal scrollable trip cards
          FutureBuilder<List<dynamic>>(
            future: _topTripsFuture,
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

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: ResponsiveHelper.getCrossAxisCount(context),
                  childAspectRatio: ResponsiveHelper.getChildAspectRatio(
                    context,
                  ),
                  crossAxisSpacing: ResponsiveHelper.getSpacing(context),
                  mainAxisSpacing: ResponsiveHelper.getSpacing(context),
                ),
                itemCount: trips.length,
                itemBuilder: (context, index) {
                  final trip = trips[index];
                  return TripCard(trip: trip);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
