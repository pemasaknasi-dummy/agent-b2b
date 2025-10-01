import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/api_service.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';
import 'package:travel_buddies_apps/pages/gallery.dart';
import 'package:travel_buddies_apps/widgets/detail_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/itinerary.dart';
import 'package:travel_buddies_apps/widgets/modals/calendar_modal.dart';

class DetailTrip extends StatefulWidget {
  const DetailTrip({super.key});

  @override
  State<DetailTrip> createState() => _DetailTripState();
}

class _DetailTripState extends State<DetailTrip> {
  late int tripId;
  late Future<Trip> _tripFuture;

  final NumberFormat _currencyFormatter =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  
  String formatIndoDate(DateTime date) {
    return DateFormat("d MMM", "id_ID").format(date);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    tripId = ModalRoute.of(context)!.settings.arguments as int;
    _tripFuture = fetchTrip(tripId);
  }

  Future<Trip> fetchTrip(int id) async {
    try {
      final response = await ApiService.get("/trips/$id");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          return Trip.fromJson(decoded);
        } else {
          throw Exception("Unexpected JSON structure: $decoded");
        }
      } else {
        throw Exception("Failed to fetch trip detail: ${response.reasonPhrase}");
      }
    } catch (e) {
      throw Exception("Error fetching trip: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Trip>(
        future: _tripFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData) {
            return const Center(child: Text("No trip detail found"));
          }

          final trip = snapshot.data!;

          return Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Image Banner
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        child: Image.network(
                          trip.images.isNotEmpty
                              ? trip.images.first.url
                              : "https://picsum.photos/600/300",
                          width: double.infinity,
                          height: 400,
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Back Button
                      Positioned(
                        top: 70,
                        left: 16,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),

                      // Gallery Button
                      Positioned(
                        top: 180,
                        right: 16,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Gallery(
                                  images: [
                                    "https://picsum.photos/800/600",
                                    "https://picsum.photos/801/600",
                                    "https://picsum.photos/802/600",
                                    "https://picsum.photos/803/600",
                                    "https://picsum.photos/804/600",
                                  ],
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            "Galeri",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      // Title & Subtitle
                      Positioned(
                        bottom: -20,
                        left: 0,
                        right: 0,
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30),
                            ),
                          ),
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Text(
                                "${trip.title} ${trip.days}D${trip.nights}N",
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                trip.subtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                trip.location,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  const Divider(height: 30),

                  // Deskripsi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Deskripsi",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(trip.description),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Schedule
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Ketersediaan Jadwal",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 5,
                          children: [
                            ...trip.availableDates.take(3).map((date) {
                              final parsedDate = DateTime.parse(date.date);
                              final remaining = date.remaining;
                              final isAvailable = remaining > 0;
                              final formattedDate = formatIndoDate(parsedDate);
                              
                              return Chip(
                                label: Text(
                                  "$formattedDate",
                                  style: TextStyle(
                                    color: isAvailable ? Colors.black : Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                backgroundColor:
                                    isAvailable ? Colors.grey.shade100 : Colors.red.shade50,
                              );
                            }).toList(),

                            // "Tanggal Lainnya" chip
                            ActionChip(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              avatar: const Icon(
                                Icons.calendar_today,
                                size: 12,
                                color: Colors.black,
                              ),
                              onPressed: () => openCalendarModal(context, trip.availableDates),
                              label: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("Tanggal Lainnya"),
                                  SizedBox(width: 2),
                                  Icon(
                                    CupertinoIcons.right_chevron,
                                    size: 14,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                              backgroundColor: Colors.grey.shade100,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),

                  // Quota
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Sisa Kuota",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xffE0F3FF),
                            foregroundColor: Colors.black,
                            side: BorderSide(color: Colors.lightBlue.shade100),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text("10 dari 10 peserta"),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Facilities
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: const Text(
                      "Fasilitas yang didapatkan",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: trip.facilities.map((facility) {
                        return meetingPointItem("• ${facility}");
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Meeting Point
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: const Text(
                      "Meeting Point",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: trip.meetingPoints.isNotEmpty
                      ? trip.meetingPoints.map((meepo) {
                          return meetingPointItem("• ${meepo.time} WIB - ${meepo.location}");
                        }).toList()
                      : [
                          const Text(
                            "No meeting points available",
                            style: TextStyle(color: Colors.grey),
                          )
                        ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  ItinerarySection(itineraries: trip.itineraries),
                  const SizedBox(height: 15),
                ],
              ),
            ),
            bottomNavigationBar: DetailBottomBar(
              title: "Harga",
              price: _currencyFormatter.format(trip.price),
              promoPrice: trip.promoPrice != null && trip.promoPrice! < trip.price
                      ? _currencyFormatter.format(trip.promoPrice)
                      : null,
              paxText: "/Pax",
              buttonText: "Selanjutnya",
              onNext: () {
                // final selectedDate = trip.availableDates.first;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailOrder(trip: trip),
                  ),
                );
              }
            ),
          );
        },
      ),
    );
  }
}

// Widget for Meeting Point Item
class meetingPointItem extends StatelessWidget {
  final String text;
  const meetingPointItem(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
      ),
      child: Text(text),
    );
  }
}
