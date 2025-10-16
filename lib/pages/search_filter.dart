import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';

class SearchFilter extends StatefulWidget {
  final String? query;
  final String? selectedSection;

  const SearchFilter({super.key, this.query, this.selectedSection});

  @override
  State<SearchFilter> createState() => _SearchFilterState();
}

class _SearchFilterState extends State<SearchFilter> {
  String selectedFilter = "";

  List<dynamic> trips = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 1;
  final int limit = 4;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchTrips();

    //* Detect when user reaches bottom for infinite scroll
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchTrips({bool loadMore = false}) async {
    if (isLoading || (loadMore && isLoadingMore)) return;

    setState(() {
      if (loadMore) {
        isLoadingMore = true;
      } else {
        isLoading = true;
        currentPage = 1;
        hasMore = true;
      }
    });

    try {
      final response = await ApiService.get(
        "/trips?page=$currentPage&limit=$limit",
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        //* Parse correctly based on your backend payload
        final List<dynamic> newTrips = data['items'] ?? [];

        List<Map<String, dynamic>> loadedTrips =
          List<Map<String, dynamic>>.from(newTrips);

        //* Apply filtering logic
        if (selectedFilter == "Populer") {
          loadedTrips = loadedTrips
              .where((trip) =>
                  (trip['sections'] as List?)?.contains('popular') ?? false)
              .toList();
        } else if (selectedFilter == "Rekomendasi") {
          loadedTrips = loadedTrips
              .where((trip) =>
                  (trip['sections'] as List?)?.contains('recommended') ?? false)
              .toList();
        } else if (selectedFilter == "Semua") {
          loadedTrips = loadedTrips
              .where((trip) =>
                  (trip['sections'] as List?)?.contains('popular') == true ||
                  (trip['sections'] as List?)?.contains('recommended') == true)
              .toList();
        } else if (selectedFilter == "Durasi") {
          //* Sort ascending by number of days (shortest → longest)
          loadedTrips.sort((a, b) {
            final aDays = int.tryParse(a['days']?.toString() ?? "0") ?? 0;
            final bDays = int.tryParse(b['days']?.toString() ?? "0") ?? 0;
            return aDays.compareTo(bDays);
          });
        }

        setState(() {
          if (loadMore) {
            trips.addAll(loadedTrips);
          } else {
            trips = loadedTrips;
          }
          hasMore = loadedTrips.length == limit;
          currentPage++;
        });
      } else {
        print("Fetch failed: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching trips: $e");
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (hasMore && !isLoadingMore) {
        _fetchTrips(loadMore: true);
      }
    }
  }

  void _openFilterModal() {
    bool filterPopular = false;
    bool filterRecommended = false;
    bool filterDuration = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Filter",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  //* Durasi (radio)
                  RadioListTile<bool>(
                    value: true,
                    groupValue: filterDuration,
                    onChanged: (_) {
                      setModalState(() {
                        filterDuration = true;
                        filterPopular = false;
                        filterRecommended = false;
                      });
                    },
                    title: const Text("Durasi"),
                    activeColor: Colors.black,
                  ),

                  const Divider(height: 24),
                  const Text(
                    "Pilih Kategori",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  //* Checkbox: Populer
                  CheckboxListTile(
                    value: filterPopular,
                    onChanged: (val) {
                      setModalState(() {
                        filterPopular = val ?? false;
                      });
                    },
                    title: const Text("Perjalanan Terpopuler"),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Colors.blue,
                    checkColor: Colors.white,
                    side: const BorderSide(color: Colors.black),
                  ),

                  //* Checkbox: Rekomendasi
                  CheckboxListTile(
                    value: filterRecommended,
                    onChanged: (val) {
                      setModalState(() {
                        filterRecommended = val ?? false;
                      });
                    },
                    title: const Text("Trip Rekomendasi Terbaru"),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Colors.blue,
                    checkColor: Colors.white,
                    side: const BorderSide(color: Colors.black),
                  ),

                  const SizedBox(height: 16),

                  //* Apply Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        //* Determine which filter to apply
                        if (filterDuration) {
                          selectedFilter = "Durasi";
                        } else if (filterPopular && filterRecommended) {
                          selectedFilter = "Semua"; //* both
                        } else if (filterPopular) {
                          selectedFilter = "Populer";
                        } else if (filterRecommended) {
                          selectedFilter = "Rekomendasi";
                        } else {
                          selectedFilter = "";
                        }

                        Navigator.pop(context);
                        _fetchTrips();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F80ED),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Terapkan",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTrips = trips.where((trip) {
      if (selectedFilter == "Durasi") {
        final days = int.tryParse(trip["days"]?.toString() ?? "0") ?? 0;
        return days > 0;
      }
      return true;
    }).toList();

    if (selectedFilter == "Durasi") {
      filteredTrips.sort((a, b) {
        final daysA = int.tryParse(a["days"]?.toString() ?? "0") ?? 0;
        final daysB = int.tryParse(b["days"]?.toString() ?? "0") ?? 0;
        return daysA.compareTo(daysB); //* sort ascending (shortest first)
      });
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: NavBar(title: "Paket Wisata"),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          children: [
            //* Search Bar + Filter
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, "searchResults"),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.search, size: 25, color: Color(0xff828282)),
                            SizedBox(width: 5),
                            Text(
                              "Temukan tempat liburanmu",
                              style: TextStyle(color: Color(0xff828282)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _openFilterModal,
                    icon: const Icon(Icons.filter_list, color: Colors.black),
                    label: const Text(
                      "Filter",
                      style: TextStyle(color: Colors.black),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: BorderSide(color: Colors.white),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            //* Main Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : trips.isEmpty
                      ? const Center(child: Text("Tidak ada paket wisata ditemukan."))
                      : RefreshIndicator(
                          onRefresh: () => _fetchTrips(),
                          child: GridView.builder(
                            controller: _scrollController,
                            itemCount: filteredTrips.length + (isLoadingMore ? 1 : 0),
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.67,
                            ),
                            itemBuilder: (_, index) {
                              if (index == filteredTrips.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                );
                              }
                              final trip = filteredTrips[index];
                              return _buildTripCard(trip);
                            },
                          ),
                        ),
            ),
          ],
        ),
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

  Widget _buildTripCard(dynamic trip) {
    final title = trip["title"] ?? "Untitled Trip";
    final imageUrl = trip['image'] is Map ? trip['image'] : trip['image'];
    final category = (trip["categories"] as List?)?.isNotEmpty == true
                        ? (trip["categories"]?[0]?["name"] ?? "General")
                        : "General";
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                imageUrl,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 120,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, size: 14, color: Colors.amber),
                            Text(
                            rating,
                            style: TextStyle(fontSize: 12),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            "• ${formatViews(views)} kali dilihat",
                            style: TextStyle(
                              fontSize: 12,
                            ),
                          ),
                          ],
                        ),
                      ],
                    ),
                    
                    //* Price (with promo handling)
                    Container(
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
          ],
        ),
      ),
    );
  }
}