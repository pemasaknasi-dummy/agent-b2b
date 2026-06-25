// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:readmore/readmore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/detail_order.dart';
import 'package:travel_buddies_apps/pages/gallery.dart';
import 'package:travel_buddies_apps/pages/video_player_page.dart';
import 'package:travel_buddies_apps/widgets/detail_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/flash_promo_card.dart';
import 'package:travel_buddies_apps/widgets/itinerary.dart';
import 'package:travel_buddies_apps/widgets/modals/calendar_modal.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/helpers/smart_link.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:travel_buddies_apps/widgets/guarantee_price_table.dart';

class DetailTrip extends StatefulWidget {
  final int? tripId;
  final String? identifier;
  final String? date;
  final bool isPrivateTrip;
  final bool isAffiliate;

  const DetailTrip({
    super.key,
    this.tripId,
    this.identifier,
    this.date,
    this.isPrivateTrip = false,
    this.isAffiliate = false,
  }) : assert(
         tripId != null || identifier != null,
         'Either tripId or identifier must be provided',
       );

  @override
  State<DetailTrip> createState() => _DetailTripState();
}

class _DetailTripState extends State<DetailTrip> {
  late Future<Trip> _tripFuture;

  int? tripId;
  int? _userId;
  int calculatedPrice = 0;

  Map<String, dynamic>? _cachedPemesanData;
  Map<String, dynamic>? _summaryPriceData;
  List<Map<String, dynamic>>? _cachedParticipants;
  int? _cachedTotalOrder;
  int _currentImageIndex = 0;
  Future<List<Map<String, dynamic>>>? _promosFuture;

  bool _isLoadingSummaryPrice = false;
  bool _isFacilityExpanded = false;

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

  int get serverTotalAmount =>
      (_summaryPriceData?['totalAmount'] as num?)?.toInt() ?? 0;

  int get serverDiscount =>
      (_summaryPriceData?['discountValue'] as num?)?.toInt() ?? 0;

  int get displayTotal =>
      _summaryPriceData != null ? serverTotalAmount : calculatedPrice;

  Future<void> _fetchSummaryPrice(int? tripDateId, {DateTime? date}) async {
    if (tripId == null) return;

    setState(() {
      _isLoadingSummaryPrice = true;
      _summaryPriceData = null;
    });

    final body = <String, dynamic>{
      if (_userId != null) "userId": _userId,
      "sourceId": 1,
      "tripId": tripId,
    };

    if (widget.isPrivateTrip) {
      if (date != null) {
        body["date"] =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      }
    } else {
      if (tripDateId != null) {
        body["tripDateId"] = tripDateId;
      }
    }

    final result = await ApiService.getSummaryPrice(body);

    if (mounted) {
      setState(() {
        final total = (result?['totalAmount'] as num?)?.toInt() ?? 0;
        _summaryPriceData = (result != null && total > 0) ? result : null;
        _isLoadingSummaryPrice = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> fetchApplicablePromos({
    required int tripId,
    DateTime? date,
  }) async {
    try {
      final params = <String, String>{'tripId': tripId.toString()};

      // Add date only if provided
      if (date != null) {
        params['date'] = date.toUtc().toIso8601String();
      }

      final queryString = params.entries
          .map((e) => "${e.key}=${e.value}")
          .join("&");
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

  SeasonalPrice? getActiveSeason(Trip trip, DateTime? date) {
    if (date == null) return null;
    for (var season in trip.seasonalPrices) {
      if (season.startDate != null && season.endDate != null) {
        DateTime start = DateTime.parse(season.startDate!.substring(0, 10));
        DateTime end = DateTime.parse(season.endDate!.substring(0, 10));
        start = DateTime(start.year, start.month, start.day);
        end = DateTime(end.year, end.month, end.day);
        DateTime compareDate = DateTime(date.year, date.month, date.day);

        if ((compareDate.isAfter(start) ||
                compareDate.isAtSameMomentAs(start)) &&
            (compareDate.isBefore(end) || compareDate.isAtSameMomentAs(end))) {
          return season;
        }
      }
    }
    return null;
  }

  AvailableDate? selectedDate; //* store selected AvailableDate directly

  void _onDateSelected(AvailableDate date) {
    setState(() {
      selectedDate = date;
      if (tripId != null) {
        _promosFuture = fetchApplicablePromos(tripId: tripId!, date: date.date);
      }
    });
    _fetchSummaryPrice(date.id, date: date.date);
    AnalyticsService.logClickPilihJadwal();
  }

  @override
  void initState() {
    super.initState();
    //* Initialize once using tripId or identifier (slug)
    final lookupId = widget.identifier ?? widget.tripId.toString();
    _tripFuture = fetchTrip(lookupId);

    _resolveAffiliateClick();
  }

  Future<void> _resolveAffiliateClick() async {
    final prefs = await SharedPreferences.getInstance();
    final slug = prefs.getString("affiliateLinkSlug");

    if (slug != null && slug.isNotEmpty) {
      debugPrint("DetailTrip: Resolving affiliate click for $slug");
      try {
        final res = await ApiService.publicGet("/affiliate/resolve/$slug");
        debugPrint("Resolve API Response: ${res.statusCode} ${res.body}");
      } catch (e) {
        debugPrint("Error resolving referral click: $e");
      }
    }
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
          final trip = Trip.fromJson(data);
          AnalyticsService.logViewDestination(
            destinationId: trip.id,
            destinationName: trip.title,
          );
          return trip;
        } else {
          throw Exception("Unexpected JSON structure: $decoded");
        }
      } else {
        throw Exception(
          "Failed to fetch trip detail: ${response.reasonPhrase}",
        );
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
    //* Check if user is an affiliate
    final prefs = await SharedPreferences.getInstance();
    final isAffiliate = prefs.getBool("isAffiliate") ?? false;

    if (isAffiliate) {
      //* Call affiliate links API to get tracked share link
      await _shareAsAffiliate(trip);
    } else {
      //* Default share for non-affiliates
      final shareableLink = _createShareableLink(trip);
      final shareText =
          "Yuk cek trip ini dari Travel Buddies!\n${trip.title}\n\n$shareableLink";
      final box = context.findRenderObject();
      await Share.share(
        shareText,
        sharePositionOrigin:
            (box as RenderBox).localToGlobal(Offset.zero) & box.size,
      );
      await _incrementShareCount(trip.id);
    }
  }

  Future<void> _shareAsAffiliate(Trip trip) async {
    //* Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFE5E00)),
        ),
      ),
    );

    try {
      final response = await ApiService.post(
        "/affiliate/links",
        body: {"tripId": trip.id},
      );

      //* Close loading dialog
      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        final apiLink =
            data["sharedLink"]?.toString() ?? _createShareableLink(trip);
        final estimatedCommission =
            (data["estimatedCommission"] as num?)?.toInt() ?? 0;
        final tripTitle = data["tripTitle"]?.toString() ?? trip.title;

        //* Transform the affiliate link to use production smart_link_redirect.html
        //* so the deep link works properly. The staging domain (banana.travelbuddies.co.id)
        //* redirects to travelbuddies:// without the path, breaking deep links.
        //* We preserve the affiliate ref code (?r=...) for tracking.
        final shareableLink = _transformAffiliateLink(apiLink);

        if (mounted) {
          _showAffiliateShareSheet(
            trip: trip,
            tripTitle: tripTitle,
            displayLink: apiLink,
            shareableLink: shareableLink,
            estimatedCommission: estimatedCommission,
          );
        }
      } else {
        debugPrint("Affiliate link API failed: ${response.statusCode}");
        //* Fallback to normal share if API fails
        if (mounted) {
          final shareableLink = _createShareableLink(trip);
          final shareText =
              "Yuk cek trip ini dari Travel Buddies!\n${trip.title}\n\n$shareableLink";
          final box = context.findRenderObject();
          await Share.share(
            shareText,
            sharePositionOrigin:
                (box as RenderBox).localToGlobal(Offset.zero) & box.size,
          );
          await _incrementShareCount(trip.id);
        }
      }
    } catch (e) {
      debugPrint("Error creating affiliate link: $e");
      //* Close loading dialog if still showing
      if (mounted) Navigator.pop(context);

      //* Fallback to normal share
      if (mounted) {
        final shareableLink = _createShareableLink(trip);
        final shareText =
            "Yuk cek trip ini dari Travel Buddies!\n${trip.title}\n\n$shareableLink";
        final box = context.findRenderObject();
        await Share.share(
          shareText,
          sharePositionOrigin:
              (box as RenderBox).localToGlobal(Offset.zero) & box.size,
        );
        await _incrementShareCount(trip.id);
      }
    }
  }

  String _transformAffiliateLink(String apiLink) {
    try {
      final uri = Uri.parse(apiLink);

      //* Extract /trip/<slug> path
      final path = uri.path; //* e.g. /trip/ngetrip-ke-dieng-bcd9

      if (path.isEmpty || !path.contains('/trip/')) {
        return apiLink; //* Can't transform, return original
      }

      //* Preserve affiliate ref code and any other query params
      final queryParams = Map<String, String>.from(uri.queryParameters);

      final host = Uri.parse(SmartLink.currentDomain).host;

      //* Build direct URL
      final transformedUri = Uri(
        scheme: 'https',
        host: host,
        path: path,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      return transformedUri.toString();
    } catch (e) {
      debugPrint("Error transforming affiliate link: $e");
      return apiLink; //* Return original if transformation fails
    }
  }

  void _showAffiliateShareSheet({
    required Trip trip,
    required String tripTitle,
    required String displayLink,
    required String shareableLink,
    required int estimatedCommission,
  }) {
    final shareText =
        "Yuk cek trip ini dari Travel Buddies!\n$tripTitle\n\n$shareableLink";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //* Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      size: 24,
                      color: Colors.black,
                    ),
                  ),
                  const Text(
                    "Bagikan aktivitas ini",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 24), //* Spacer for centering
                ],
              ),
              const SizedBox(height: 20),

              //* Trip title
              Text(
                "$tripTitle ${trip.days} Hari",
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),

              //* Commission estimate (only if > 0)
              if (estimatedCommission > 0) ...[
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    children: [
                      const TextSpan(text: "Estimasi komisi yang didapatkan "),
                      TextSpan(
                        text: Formatter.formatPrice(estimatedCommission),
                        style: const TextStyle(
                          color: Color(0xFFFE5E00),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              //* Shareable link box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  displayLink,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
              const SizedBox(height: 20),

              //* Share buttons row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareButton(
                    icon: null,
                    iconWidget: Image.asset(
                      "assets/icons/icon_whatsapp.webp",
                      width: 32,
                      height: 32,
                    ),
                    label: "Whatsapp",
                    onTap: () async {
                      Navigator.pop(context);
                      final text = Uri.encodeComponent(shareText);
                      final whatsappUri = Uri.parse(
                        "whatsapp://send?text=$text",
                      );
                      final webUri = Uri.parse(
                        "https://api.whatsapp.com/send?text=$text",
                      );

                      try {
                        if (await canLaunchUrl(whatsappUri)) {
                          await launchUrl(whatsappUri);
                        } else {
                          await launchUrl(
                            webUri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      } catch (e) {
                        debugPrint("Error launching WhatsApp: $e");
                      }
                      await _incrementShareCount(trip.id);
                    },
                  ),
                  _buildShareButton(
                    icon: null,
                    iconWidget: const Icon(
                      Icons.facebook,
                      size: 24,
                      color: Color(0xFF1877F2),
                    ),
                    label: "Facebook",
                    onTap: () async {
                      Navigator.pop(context);
                      final url =
                          "https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(shareableLink)}";
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(
                          Uri.parse(url),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                      await _incrementShareCount(trip.id);
                    },
                  ),
                  _buildShareButton(
                    icon: null,
                    iconWidget: Image.asset(
                      "assets/icons/icon_x.webp",
                      width: 18,
                      height: 18,
                    ),
                    label: "X",
                    onTap: () async {
                      Navigator.pop(context);
                      final url =
                          "https://twitter.com/intent/tweet?text=${Uri.encodeComponent(shareText)}";
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(
                          Uri.parse(url),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                      await _incrementShareCount(trip.id);
                    },
                  ),
                  _buildShareButton(
                    icon: null,
                    iconWidget: const Icon(
                      Icons.link,
                      size: 24,
                      color: Colors.black54,
                    ),
                    label: "Salin Tautan",
                    onTap: () async {
                      Navigator.pop(context);
                      await Clipboard.setData(ClipboardData(text: displayLink));
                      _showMessage("Link berhasil disalin!", success: true);
                      await _incrementShareCount(trip.id);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 25),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareButton({
    String? icon,
    Widget? iconWidget,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child:
                  iconWidget ??
                  (icon != null
                      ? Image.asset(icon, width: 26, height: 26)
                      : const SizedBox()),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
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
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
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

          if (tripId != trip.id) {
            tripId = trip.id;
            if (trip.promoTrips.isNotEmpty) {
              _promosFuture = fetchApplicablePromos(
                tripId: trip.id,
                date: selectedDate?.date,
              );
            }
          }

          if (widget.isPrivateTrip) {
            SeasonalPrice? activeSeason = getActiveSeason(
              trip,
              selectedDate?.date,
            );
            if (activeSeason != null && activeSeason.tiers.isNotEmpty) {
              calculatedPrice = activeSeason.tiers
                  .firstWhere(
                    (t) => t.pax == 1,
                    orElse: () => activeSeason.tiers.first,
                  )
                  .price;
            } else if (trip.guaranteeTiers.isNotEmpty) {
              calculatedPrice = trip.guaranteeTiers
                  .firstWhere(
                    (t) => t.pax == 1,
                    orElse: () => trip.guaranteeTiers.first,
                  )
                  .price;
            } else {
              calculatedPrice = trip.privateTripPrice ?? trip.price;
            }
          } else {
            calculatedPrice =
                (selectedDate?.price != null && selectedDate!.price! > 0)
                ? selectedDate!.price!
                : (trip.promoPrice != null &&
                          trip.promoPrice! > 0 &&
                          trip.promoPrice! < trip.price
                      ? trip.promoPrice!
                      : trip.price);
          }

          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: Padding(
                padding: const EdgeInsets.only(
                  left: 8.0,
                  top: 4.0,
                  bottom: 4.0,
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(
                    right: 16.0,
                    top: 4.0,
                    bottom: 4.0,
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.share_outlined,
                        color: Colors.black,
                      ),
                      onPressed: () => _shareTrip(trip),
                    ),
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Top Image Banner
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.45,
                    child: Stack(
                      children: [
                        //* Banner Image Slider
                        Positioned.fill(
                          child: trip.images.isNotEmpty
                              ? PageView.builder(
                                  itemCount: trip.images.length,
                                  onPageChanged: (index) {
                                    setState(() {
                                      _currentImageIndex = index;
                                    });
                                  },
                                  itemBuilder: (context, index) {
                                    return Image.network(
                                      trip.images[index].url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Image.asset(
                                        "assets/empty_image.webp",
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    );
                                  },
                                )
                              : Image.asset(
                                  "assets/empty_image.webp",
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                        ),

                        //* Gradient for better visibility of icons (optional, adding a slight top gradient)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: 100,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.4),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),

                        //* Dots Indicator
                        if (trip.images.length > 1)
                          Positioned(
                            bottom: 20,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                trip.images.length,
                                (index) => Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  width: _currentImageIndex == index ? 8 : 6,
                                  height: _currentImageIndex == index ? 8 : 6,
                                  decoration: BoxDecoration(
                                    color: _currentImageIndex == index
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.5),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),

                        //* Gallery Button
                        Positioned(
                          bottom: 20,
                          right: 16,
                          child: InkWell(
                            onTap: () {
                              if (trip.images.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Tidak ada foto tersedia."),
                                  ),
                                );
                                return;
                              }

                              final allImages = trip.images
                                  .map((img) => img.url)
                                  .toList();
                              final allTitles = trip.images
                                  .map((img) => img.title)
                                  .toList();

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
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.image_outlined,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    "Gallery",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  //* Title & Subtitle Container (No overlap, natural flow)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${trip.title} ${trip.days} Hari",
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          trip.subtitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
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

                  //* Pricing & DP Section
                  if (trip.dpEnabled) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        foregroundDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1.0,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //* Top Part: Trip Price
                            Container(
                              width: double.infinity,
                              color: Colors.white,
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "HARGA TRIP",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueGrey.shade400,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        _summaryPriceData != null
                                            ? Formatter.formatPrice(
                                                serverTotalAmount,
                                              )
                                            : Formatter.formatPrice(
                                                calculatedPrice,
                                              ),
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4.0,
                                          left: 4.0,
                                        ),
                                        child: Text(
                                          "/ pax",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blueGrey.shade400,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            //* Bottom Part: Flexible Payment Options
                            Container(
                              width: double.infinity,
                              color: const Color(0xFFF4F9FD),
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_wallet,
                                          color: Color(0xFF0EA5E9),
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        "Opsi Pembayaran Fleksibel",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  //* Booking Card
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.blue.shade100,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFE0F2FE),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.request_quote_rounded,
                                            color: Color(0xFF0EA5E9),
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                  children: [
                                                    const TextSpan(
                                                      text:
                                                          "Booking dengan DP ",
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text:
                                                          trip.dpMinimumAmount !=
                                                              null
                                                          ? Formatter.formatPrice(
                                                              trip.dpMinimumAmount!,
                                                            )
                                                          : "Rp -",
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Color(
                                                          0xFF0EA5E9,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "Sisa tagihan otomatis jadi pelunasan berikutnya.",
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color:
                                                      Colors.blueGrey.shade500,
                                                  height: 1.3,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  //* Chips
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(
                                              Icons.check,
                                              color: Color(0xFF22C55E),
                                              size: 16,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              "Full Payment",
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF334155),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(
                                              Icons.check,
                                              color: Color(0xFF22C55E),
                                              size: 16,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              "DP + Pelunasan",
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF334155),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],

                  //* Promo Card (only after date selected)
                  if (trip.promoTrips.isNotEmpty) ...[
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _promosFuture,
                      builder: (context, snapshot) {
                        // Show loading indicator
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }

                        // Handle errors
                        if (snapshot.hasError) {
                          debugPrint("Error loading promos: ${snapshot.error}");
                          return const SizedBox.shrink();
                        }

                        // Get all promos from response
                        final allPromos = snapshot.data ?? [];

                        // Show ALL promos (both applicable and non-applicable)
                        // The backend handles filtering by date
                        final promosToShow = allPromos;

                        // Hide if no promos at all
                        if (promosToShow.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        // Build promo cards
                        final promoCards = promosToShow.map((promo) {
                          final promoName = promo['name'] ?? '';
                          final usagePeriodFrom = promo['usagePeriodFrom'];
                          final usagePeriodTo = promo['usagePeriodTo'];

                          // Use Formatter methods
                          final discountLabel =
                              Formatter.formatApiPromoDiscount(promo);
                          final promoPeriod = Formatter.formatPromoPeriodShort(
                            usagePeriodFrom,
                            usagePeriodTo,
                          );

                          return PromoCard(
                            promoName: promoName,
                            title: Text(
                              promoName,
                              style: TextStyle(color: Colors.black),
                            ),
                            description: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(text: "Periode Promo: "),
                                  TextSpan(text: promoPeriod),
                                  const TextSpan(text: "\nMaksimum Diskon: "),
                                  TextSpan(text: discountLabel),
                                ],
                              ),
                            ),
                          );
                        }).toList();

                        return Column(
                          children: [
                            Divider(
                              color: Colors.grey.shade200,
                              thickness: 5,
                              height: 1,
                            ),

                            const SizedBox(height: 16),
                            FlashPromoSlider(promos: promoCards),
                          ],
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),
                  const SizedBox(height: 16),

                  //* Private Trip Pricing Tables
                  if (widget.isPrivateTrip) ...[
                    Builder(
                      builder: (context) {
                        SeasonalPrice? activeSeason = getActiveSeason(
                          trip,
                          selectedDate?.date,
                        );

                        if (activeSeason != null &&
                            activeSeason.tiers.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: GuaranteePriceTable(
                              tiers: activeSeason.tiers,
                              isHighSeason: true,
                              title: "Daftar Harga High Season",
                              subtitle: activeSeason.label != null
                                  ? "Harga khusus untuk periode ${activeSeason.label}."
                                  : (activeSeason.startDate != null
                                        ? "Harga khusus untuk keberangkatan periode high season."
                                        : null),
                            ),
                          );
                        } else if (trip.guaranteeTiers.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: GuaranteePriceTable(
                              tiers: trip.guaranteeTiers,
                              isHighSeason: false,
                              title: "Daftar Harga Private Trip",
                              subtitle:
                                  "Makin rame makin murah! Harga akan otomatis menyesuaikan jumlah peserta saat Anda melakukan booking.",
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),

                    if (trip.guaranteeTiers.isNotEmpty ||
                        trip.seasonalPrices.isNotEmpty) ...[
                      Divider(
                        color: Colors.grey.shade200,
                        thickness: 5,
                        height: 1,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],

                  //* Deskripsi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF25A6DD),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.article_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "Deskripsi",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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
                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),
                  const SizedBox(height: 16),

                  //* Schedule
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF25A6DD),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "Ketersediaan Jadwal",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        Builder(
                          builder: (_) {
                            if (selectedDate == null) {
                              return Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  border: Border.all(
                                    color: Colors.blue.shade50,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Silakan Pilih Tanggal",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              );
                            }

                            //* Get remaining and quota (nullable for Private Trip)
                            final remaining = selectedDate!.remaining ?? 0;

                            //* Condition logic
                            String statusText;
                            Color textColor;
                            Color bgColor;
                            Color borderColor;

                            if (widget.isPrivateTrip) {
                              statusText = "Tanggal Tersedia";
                              textColor = Colors.black;
                              bgColor = const Color(0xffE0F3FF);
                              borderColor = Colors.blue.shade50;
                            } else if (remaining <= 0) {
                              //* Red background when no quota
                              statusText = "Kuota Tidak Tersedia";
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
                              statusText = "Kuota Tersedia";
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

                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 5,
                          children: [
                            ...(() {
                              if (widget.isPrivateTrip) {
                                if (selectedDate != null) {
                                  final formattedDate = formatTripDateRange(
                                    selectedDate!.date,
                                    trip.days,
                                  );
                                  return [
                                    ChoiceChip(
                                      label: Text(
                                        formattedDate,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      selected: true,
                                      showCheckmark: false,
                                      onSelected: (_) {},
                                      backgroundColor: Colors.blue.shade50,
                                      selectedColor: Colors.blue.shade50,
                                    ),
                                  ];
                                }
                                return <Widget>[];
                              }

                              final now = DateTime.now();
                              final upcomingDates =
                                  trip.availableDates
                                      .where(
                                        (d) =>
                                            !d.isGuarantee &&
                                            !d.date.isBefore(
                                              DateTime(
                                                now.year,
                                                now.month,
                                                now.day,
                                              ),
                                            ),
                                      )
                                      .toList()
                                    ..sort((a, b) => a.date.compareTo(b.date));

                              final visibleDates = upcomingDates
                                  .take(3)
                                  .toList();

                              if (selectedDate != null &&
                                  !visibleDates.any(
                                    (d) =>
                                        d.date.year ==
                                            selectedDate!.date.year &&
                                        d.date.month ==
                                            selectedDate!.date.month &&
                                        d.date.day == selectedDate!.date.day,
                                  )) {
                                visibleDates.add(selectedDate!);
                              }

                              return visibleDates.map((date) {
                                final parsedDate = date.date;
                                final remaining = date.remaining ?? 0;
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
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
                              avatar: const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Colors.black,
                              ),
                              onPressed: () async {
                                final picked = await openCalendarModal(
                                  context,
                                  trip,
                                  isPrivateTrip: widget.isPrivateTrip,
                                );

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
                                    fontWeight: FontWeight.bold,
                                  ),
                                ],
                              ),
                              backgroundColor: Colors.grey.shade100,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),
                  const SizedBox(height: 16),

                  //* Video Keseruan Trip
                  if (trip.videos.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF25A6DD),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.videocam_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Video Keseruan Trip",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 200,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: trip.videos.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final video = trip.videos[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => VideoPlayerPage(
                                          videoUrl: video.videoFile,
                                          title: video.videoTitle,
                                        ),
                                      ),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 150,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          //* Thumbnail or fallback
                                          (video.thumbnail != null &&
                                                  video.thumbnail!.isNotEmpty)
                                              ? Image.network(
                                                  video.thumbnail!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      Container(
                                                        color: Colors
                                                            .grey
                                                            .shade800,
                                                      ),
                                                )
                                              : Container(
                                                  color: Colors.grey.shade800,
                                                ),
                                          //* Dark gradient overlay at bottom
                                          Positioned(
                                            bottom: 0,
                                            left: 0,
                                            right: 0,
                                            child: Container(
                                              height: 80,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.bottomCenter,
                                                  end: Alignment.topCenter,
                                                  colors: [
                                                    Colors.black.withValues(
                                                      alpha: 0.75,
                                                    ),
                                                    Colors.transparent,
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          //* Play button
                                          Center(
                                            child: Container(
                                              width: 48,
                                              height: 48,
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.play_arrow_rounded,
                                                color: Colors.white,
                                                size: 30,
                                              ),
                                            ),
                                          ),
                                          //* Title at bottom
                                          Positioned(
                                            bottom: 8,
                                            left: 8,
                                            right: 8,
                                            child: Text(
                                              video.videoTitle,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                shadows: [
                                                  Shadow(
                                                    blurRadius: 4,
                                                    color: Colors.black,
                                                  ),
                                                ],
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    Divider(
                      color: Colors.grey.shade200,
                      thickness: 5,
                      height: 1,
                    ),
                    const SizedBox(height: 16),
                  ],

                  //* Foto Fasilitas
                  if (trip.facilityImages.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF25A6DD),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.photo_library_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Foto Fasilitas",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 1.1,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                            itemCount: _isFacilityExpanded
                                ? trip.facilityImages.length
                                : (trip.facilityImages.length > 4
                                    ? 4
                                    : trip.facilityImages.length),
                            itemBuilder: (context, index) {
                              final facility = trip.facilityImages[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => Gallery(
                                        images: trip.facilityImages
                                            .map((f) => f.image)
                                            .toList(),
                                        titles: trip.facilityImages
                                            .map((f) => f.name)
                                            .toList(),
                                        initialIndex: index,
                                      ),
                                    ),
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                  children: [
                                    Image.network(
                                      facility.image,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey.shade300,
                                        child: const Icon(
                                          Icons.image_not_supported_outlined,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    //* Gradient at bottom
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                            colors: [
                                              Colors.black.withValues(
                                                alpha: 0.7,
                                              ),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                        child: Text(
                                          facility.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            shadows: [
                                              Shadow(
                                                blurRadius: 4,
                                                color: Colors.black,
                                              ),
                                            ],
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          ),
                          if (trip.facilityImages.length > 4) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _isFacilityExpanded = !_isFacilityExpanded;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  side: BorderSide(
                                    color: Colors.blue.shade200,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  _isFacilityExpanded
                                      ? "Sembunyikan Foto"
                                      : "Lihat Semua Foto",
                                  style: const TextStyle(
                                    color: Color(0xFF25A6DD),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(
                      color: Colors.grey.shade200,
                      thickness: 5,
                      height: 1,
                    ),
                    const SizedBox(height: 16),
                  ],

                  //* Additional Item
                  if (trip.additionals.isNotEmpty &&
                      trip.additionalPrices.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF25A6DD),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Image.asset(
                                  "assets/icons/icon_additional.webp",
                                  height: 20,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Additional Item",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Item yang tersedia di destinasi ini, bisa dibeli di halaman pembayaran",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 1.6,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                            itemCount: trip.additionals.length,
                            itemBuilder: (context, index) {
                              final additional = trip.additionals[index];
                              final additionalPrice = trip.additionalPrices
                                  .firstWhere(
                                    (p) => p.additionalId == additional.id,
                                    orElse: () => AdditionalPrice(
                                      additionalId: additional.id,
                                      price: 0,
                                      basePrice: 0,
                                    ),
                                  );

                              final displayPrice =
                                  additionalPrice.promoPrice != null &&
                                      additionalPrice.promoPrice! > 0
                                  ? additionalPrice.promoPrice!
                                  : additionalPrice.price;

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F8FD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        additional.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "Harga mulai dari",
                                      style: TextStyle(
                                        color: Colors.black87,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      Formatter.formatPrice(displayPrice),
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(
                      color: Colors.grey.shade200,
                      thickness: 5,
                      height: 1,
                    ),
                  ],

                  const SizedBox(height: 16),

                  //* Facilities Included
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF25A6DD),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.asset(
                            "assets/icons/icon_include_exclude.webp",
                            height: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Include (Sudah Termasuk)",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: trip.inclusions.map((facility) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                facility,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),
                  const SizedBox(height: 16),

                  //* Facilities Excluded
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF25A6DD),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.asset(
                            "assets/icons/icon_include_exclude.webp",
                            height: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Exclude (Belum Termasuk)",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: trip.exclusions.map((facility) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.close,
                              color: Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                facility,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),
                  const SizedBox(height: 16),

                  //* Meeting Point
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF25A6DD),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Meeting Point",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children:
                          trip.destinations.isNotEmpty &&
                              trip
                                  .destinations[0]
                                  .destinationMeetingPoints
                                  .isNotEmpty
                          ? trip.destinations[0].destinationMeetingPoints.map((
                              meepo,
                            ) {
                              //* Check if time exists and is not empty
                              final hasTime = meepo.time.isNotEmpty;
                              final location =
                                  meepo.meetingPoint?.location ?? '';

                              return Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 6.0),
                                      child: Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        hasTime
                                            ? "${meepo.time} WIB - $location"
                                            : location,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList()
                          : [
                              const Text(
                                "No meeting points available",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 5, height: 1),
                  const SizedBox(height: 16),

                  ItinerarySection(itineraries: trip.itineraries),

                  const SizedBox(height: 15),
                ],
              ),
            ),

            bottomNavigationBar: _isLoadingSummaryPrice
                ? _buildLoadingBottomBar()
                : DetailBottomBar(
                    title: "Harga",
                    price: _summaryPriceData != null
                        ? Formatter.formatPrice(serverTotalAmount)
                        : Formatter.formatPrice(calculatedPrice),
                    promoPrice: null,
                    paxText: "/Pax",
                    buttonText: "Selanjutnya",
                    onNext:
                        (selectedDate != null &&
                            (widget.isPrivateTrip ||
                                (selectedDate!.remaining ?? 0) > 0))
                        ? () async {
                            final result =
                                await Navigator.push<Map<String, dynamic>>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetailOrder(
                                      trip: trip,
                                      selectedDate: selectedDate,
                                      cachedPemesanData: _cachedPemesanData,
                                      cachedParticipants: _cachedParticipants,
                                      cachedTotalOrder: _cachedTotalOrder,
                                      isPrivateTrip: widget.isPrivateTrip,
                                    ),
                                  ),
                                );

                            // Save returned cache when user navigates back
                            if (result != null) {
                              setState(() {
                                _cachedPemesanData = result['pemesanData'];
                                _cachedParticipants =
                                    result['participants'] != null
                                    ? List<Map<String, dynamic>>.from(
                                        result['participants'],
                                      )
                                    : null;
                                _cachedTotalOrder = result['totalOrder'];
                              });
                            }
                          }
                        : () {
                            selectedDate == null
                                ? _showMessage(
                                    "Silakan pilih tanggal terlebih dahulu",
                                  )
                                : _showMessage("Kuota habis untuk tanggal ini");
                          },
                  ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Price skeleton
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 130,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            // Button skeleton
            Container(
              width: 130,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                  ),
                ),
              ),
            ),
          ],
        ),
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
      child: Text(text),
    );
  }
}
