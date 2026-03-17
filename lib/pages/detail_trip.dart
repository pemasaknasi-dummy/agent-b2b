import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:readmore/readmore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';
import 'package:travel_buddies_apps/pages/gallery.dart';
import 'package:travel_buddies_apps/widgets/detail_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/flash_promo_card.dart';
import 'package:travel_buddies_apps/widgets/itinerary.dart';
import 'package:travel_buddies_apps/widgets/modals/calendar_modal.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/helpers/smart_link.dart';

class DetailTrip extends StatefulWidget {
  final int? tripId;
  final String? identifier;
  final String? date;

  const DetailTrip({super.key, this.tripId, this.identifier, this.date})
      : assert(tripId != null || identifier != null, 'Either tripId or identifier must be provided');

  @override
  State<DetailTrip> createState() => _DetailTripState();
}

class _DetailTripState extends State<DetailTrip> {
  late int tripId;
  late Future<Trip> _tripFuture;

  bool isExceptionDate(PromoTrip promoTrip, AvailableDate? selectedDate) {
    if (selectedDate == null) return false;

    final exceptions = promoTrip.promo.exceptionDates;
    if (exceptions.isEmpty) return false;

    for (final ex in exceptions) {
      final exDate = DateTime.parse(ex).toLocal();

      if (exDate.year == selectedDate.date.year &&
          exDate.month == selectedDate.date.month &&
          exDate.day == selectedDate.date.day) {
        return true;
      }
    }

    return false;
  }

  Future<List<Map<String, dynamic>>> fetchApplicablePromos({
    required int tripId,
    required int participantCount,
  }) async {
    try {
      final params = {
        'tripId': widget.tripId.toString(),
        'date': widget.date!,
      };

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get('/promos/applicable?$queryString');
  
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final promos = decoded['promos'] as List<dynamic>;
        return promos.cast<Map<String, dynamic>>();
      } else {
        debugPrint("Failed to fetch promos: ${response.reasonPhrase}");
        return [];
      }
    } catch (e) {
      debugPrint("Error fetching applicable promos: $e");
      return [];
    }
  }

  PromoTrip? getPromoName(Trip trip) {
    if (trip.promoTrips.isEmpty) return null;

    for (final promoTrip in trip.promoTrips) {
      return promoTrip;
    }
    return null;
  }

  int? getPromoRemaining(Trip trip, AvailableDate? selectedDate) {
    if (selectedDate == null) return null;

    for (final promoTrip in trip.promoTrips) {
      if (promoTrip.dailyUsages.isEmpty) {
        // Promo exists but no usage yet
        return null;
      }

      for (final usage in promoTrip.dailyUsages) {
        if (usage.tripDateId == selectedDate.id) {
          return usage.remaining;
        }
      }
    }

    return null;
  }

  AvailableDate? selectedDate; //* store selected AvailableDate directly

  void _onDateSelected(AvailableDate date) {
    setState(() {
      selectedDate = date;
    });
  }

  @override
  void initState() {
    super.initState();
    //* Initialize once using tripId or identifier (slug)
    final lookupId = widget.identifier ?? widget.tripId.toString();
    _tripFuture = fetchTrip(lookupId);
  }
  
  String formatIndoDate(DateTime date) {
    return DateFormat("d MMM", "id_ID").format(date);
  }

  //* Accepts either a numeric ID or a slug string
  Future<Trip> fetchTrip(String identifier) async {
    try {
      final response = await ApiService.get("/trips/$identifier");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        //* Handle different response structures safely
        final data = (decoded is Map<String, dynamic>)
            ? (decoded["data"] ?? decoded["item"] ?? decoded)
            : null;

        if (data is Map<String, dynamic>) {
          return Trip.fromJson(data);
        } else {
          throw Exception("Unexpected JSON structure: $decoded");
        }
      } else {
        throw Exception("Failed to fetch trip detail: ${response.reasonPhrase}");
      }
    } catch (e) {
      debugPrint("exception $e");
      throw Exception("Error fetching trip");
    }
  }

  Future<void> _incrementShareCount(int id) async {
    try {
      final response = await ApiService.post("/trips/$id/share");
      if (response.statusCode == 200) {
        setState(() {
          _tripFuture = fetchTrip(id as String);
        });
      }
    } catch (e) {
      debugPrint("Failed to increment share count");
    }
  }

  //* Creates a shareable link — uses slug when available, falls back to numeric ID
  String _createShareableLink(Trip trip) {
    final deepLinkPath = (trip.slug != null && trip.slug!.isNotEmpty)
        ? "/trip/${trip.slug}"
        : "/trip/${trip.id}";
    return SmartLink.createShareableLink(deepLinkPath);
  }

  Future<void> _shareTrip(Trip trip) async {
    final box = context.findRenderObject();

    //* Use web URL for sharing - most compatible across messaging apps
    final shareableLink = _createShareableLink(trip);

    await Share.share(
      "Yuk cek trip ini dari Travel Buddies!\n${trip.title}\n\n$shareableLink",
      sharePositionOrigin: (box as RenderBox).localToGlobal(Offset.zero) & box.size,
    );

    await _incrementShareCount(trip.id);
  }

  String formatTripDateRange(DateTime startDate, int durationDays) {
    final endDate = startDate.add(Duration(days: durationDays - 1));

    if (startDate.month == endDate.month) {
      //* Same month → "30–31 Jan"
      return "${startDate.day}–${endDate.day} ${formatMonth(startDate)}";
    }

    //* Cross-month → "30 Jan – 1 Feb"
    return "${startDate.day} ${formatMonth(startDate)} – ${endDate.day} ${formatMonth(endDate)}";
  }

  String formatMonth(DateTime date) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"
    ];
    return months[date.month - 1];
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Trip>(
        future: _tripFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: SkeletonDetailTrip());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: Koneksi bermasalah"));
          } else if (!snapshot.hasData) {
            return const Center(child: Text("No trip detail found"));
          }

          final trip = snapshot.data!;

          //* Calculate price based on selected date
          int displayPrice = trip.price;
          int? displayPromoPrice = trip.promoPrice;
          // ignore: unused_local_variable
          bool hasSpecialPrice = false;

          if (selectedDate != null && selectedDate!.price != null && selectedDate!.price! > 0) {
            //* Date has special price - use it
            displayPrice = selectedDate!.price!;
            displayPromoPrice = null; //* No promo when using special price
            hasSpecialPrice = true;
          } else if (trip.promoPrice != null && trip.promoPrice! > 0 && trip.promoPrice! < trip.price) {
            //* Use promo price
            displayPrice = trip.promoPrice!;
            displayPromoPrice = trip.promoPrice;
            hasSpecialPrice = false;
          } else {
            //* Use default price
            displayPrice = trip.price;
            displayPromoPrice = null;
            hasSpecialPrice = false;
          }

          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              scrolledUnderElevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => _shareTrip(trip),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Top Image Banner
                  SizedBox(
                    height: 300,
                    child: Stack(
                      children: [
                        //* Banner Image
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(0),
                              bottomRight: Radius.circular(0),
                            ),
                            child: trip.images.isNotEmpty
                                ? Image.network(
                                    trip.images.first.url,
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

                        //* Gallery Button
                        Positioned(
                          bottom: 40,
                          right: 16,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0XFFFE5E00),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              if (trip.images.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Tidak ada foto tersedia.")),
                                );
                                return;
                              }

                              //* Extract flattened URLs and titles
                              final allImages = trip.images.map((img) => img.url).toList();
                              final allTitles = trip.images.map((img) => img.title).toList();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Gallery(
                                    images: allImages,
                                    titles: allTitles,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "Semua Foto",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  //* Title & Subtitle Container (No overlap, natural flow)
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 6,
                            offset: Offset(0, -2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            "${trip.title} ${trip.days} Hari",
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            trip.subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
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

                  //* Promo Card (only after date selected)
                  if (trip.promoTrips.isNotEmpty) ...[
                    Builder(
                      builder: (context) {
                        // Filter out exception dates and build promo cards
                        final validPromos = trip.promoTrips
                            .where((promoTrip) => !isExceptionDate(promoTrip, selectedDate))
                            .map((promoTrip) {
                              final promoName = promoTrip.promo.name;
                              final discountLabel = Formatter.formatDiscountLabel(promoTrip);
                              final promoRemaining = getPromoRemaining(trip, selectedDate);
                              final isExhausted = selectedDate != null && 
                                                  promoRemaining != null && 
                                                  promoRemaining <= 0;
                              final isDefaultState = selectedDate == null || promoRemaining == null;
                  
                              return PromoCard(
                                promoName: promoName,
                                isDisabled: isExhausted,
                                title: isDefaultState
                                    ? RichText(
                                        text: const TextSpan(
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFFF1744),
                                          ),
                                          children: [
                                            TextSpan(text: "Jadilah peserta pertama"),
                                          ],
                                        ),
                                      )
                                    : isExhausted
                                        ? const Text("Kuota promo sudah habis")
                                        : RichText(
                                            text: const TextSpan(
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFFF1744),
                                              ),
                                              children: [
                                                TextSpan(text: "Yuk Buruan!"),
                                              ],
                                            ),
                                          ),
                                description: isDefaultState
                                    ? RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            height: 1.4,
                                          ),
                                          children: [
                                            const TextSpan(text: "Periode Promo: "),
                                            TextSpan(
                                              text: discountLabel,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      )
                                    : isExhausted
                                        ? const Text("Untuk destinasi ini kuota promo sudah habis")
                                        : RichText(
                                            text: TextSpan(
                                              style: const TextStyle(
                                                color: Colors.black87,
                                                height: 1.4,
                                              ),
                                              children: [
                                                const TextSpan(text: "Kuota promo terbatas hanya untuk "),
                                                TextSpan(
                                                  text: "$promoRemaining ",
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                const TextSpan(text: "peserta pertama up to "),
                                                TextSpan(
                                                  text: discountLabel,
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ),
                              );
                            })
                            .toList();
                  
                        if (validPromos.isEmpty) return const SizedBox.shrink();
                  
                        return FlashPromoSlider(
                          promos: validPromos,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  //* Deskripsi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Deskripsi",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ReadMoreText(
                          trip.description,
                          trimLines: 5,
                          trimMode: TrimMode.Line,
                          trimCollapsedText: "Selengkapnya",
                          trimExpandedText: "Lebih Sedikit",
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: Color(0xff4F4F4F),
                          ),
                          moreStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                          lessStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  //* Schedule
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Ketersediaan Jadwal",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 5,
                          children: [
                            ...(() {
                              final now = DateTime.now();
                              final upcomingDates = trip.availableDates
                                  .where((d) => !d.date.isBefore(DateTime(now.year, now.month, now.day)))
                                  .toList()
                                ..sort((a, b) => a.date.compareTo(b.date));

                              final visibleDates = upcomingDates.take(3).toList();

                              if (selectedDate != null &&
                                  !visibleDates.any((d) =>
                                      d.date.year == selectedDate!.date.year &&
                                      d.date.month == selectedDate!.date.month &&
                                      d.date.day == selectedDate!.date.day)) {
                                visibleDates.add(selectedDate!);
                              }

                              return visibleDates.map((date) {
                                final parsedDate = date.date;
                                final remaining = date.remaining;
                                final isAvailable = remaining > 0;
                                final formattedDate = formatTripDateRange(
                                  parsedDate,
                                  trip.days,
                                );

                                return ChoiceChip(
                                  label: Text(
                                    formattedDate,
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 2),
                                  selected: selectedDate?.date == date.date,
                                  showCheckmark: false,
                                  onSelected: (_) => _onDateSelected(date),
                                  backgroundColor: isAvailable
                                      ? Colors.grey.shade100
                                      : Colors.red.shade50,
                                  selectedColor: isAvailable
                                      ? Colors.blue.shade50
                                      : Colors.red.shade100,
                                );
                              }).toList();
                            })(),

                            ActionChip(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              avatar: const Icon(
                                Icons.calendar_today,
                                size: 12,
                                color: Colors.black,
                              ),
                              onPressed: () async {
                                final picked = await openCalendarModal(context, trip);

                                if (picked != null) {
                                  _onDateSelected(picked);
                                }
                              },
                              label: const Row(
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

                  //* Quota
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
                        const SizedBox(height: 8),
                        Builder(
                          builder: (_) {
                            if (selectedDate == null) {
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  border: Border.all(color: Colors.blue.shade50),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Silahkan pilih tanggal",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              );
                            }

                            //* Get remaining and quota
                            final remaining = selectedDate!.remaining;

                            //* Condition logic
                            String statusText;
                            Color textColor;
                            Color bgColor;
                            Color borderColor;

                            if (remaining <= 0) {
                              //* Red background when no quota
                              statusText = "Tidak Tersedia";
                              textColor = Colors.red;
                              bgColor = Colors.red.shade100;
                              borderColor = Colors.red.shade50;
                            } else if (remaining <= 5) {
                              //* Light blue when low quota
                              statusText = "$remaining Peserta Tersisa";
                              textColor = Colors.black;
                              bgColor = const Color(0xffE0F3FF);
                              borderColor = Colors.blue.shade50;
                            } else {
                              //* Blue tone when normal
                              statusText = "Tersedia";
                              textColor = Colors.black;
                              bgColor = const Color(0xffE0F3FF);
                              borderColor = Colors.blue.shade50;
                            }

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: bgColor,
                                border: Border.all(color: borderColor),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  //* Facilities Included
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: const Text(
                      "Fasilitas Include",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: trip.inclusions.map((facility) {
                        return ListItem("• $facility");
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  //* Facilities Excluded
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: const Text(
                      "Fasilitas Exclude",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: trip.exclusions.map((facility) {
                        return ListItem("• $facility");
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  //* Meeting Point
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
                      children: trip.destinations.isNotEmpty &&
                                trip.destinations[0].destinationMeetingPoints.isNotEmpty
                            ? trip.destinations[0].destinationMeetingPoints.map((meepo) {
                                //* Check if time exists and is not empty
                                final hasTime = meepo.time.isNotEmpty;
                                final location = meepo.meetingPoint?.location ?? '';
                                
                                return ListItem(
                                  hasTime 
                                    ? "• ${meepo.time} WIB - $location"
                                    : "• $location"
                                );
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
              price: Formatter.formatPrice(displayPrice),
              promoPrice: displayPromoPrice != null && displayPromoPrice != displayPrice
                  ? Formatter.formatPrice(displayPromoPrice)
                  : null,
              paxText: "/Pax",
              buttonText: "Selanjutnya",
              onNext: (selectedDate != null && selectedDate!.remaining > 0)
                  ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailOrder(
                          trip: trip,
                          selectedDate: selectedDate,
                        ),
                      ),
                    );
                  }
                  : () {
                    selectedDate == null
                        ? _showMessage("Silahkan pilih tanggal terlebih dahulu")
                        : _showMessage("Kuota habis untuk tanggal ini");
                  },
            ),
          );
        },
      ),
    );
  }
}

//* Widget for Meeting Point Item
class ListItem extends StatelessWidget {
  final String text;
  const ListItem(this.text, {super.key});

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
