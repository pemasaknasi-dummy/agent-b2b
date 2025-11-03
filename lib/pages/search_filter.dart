import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';

class SearchFilter extends StatefulWidget {
  final String? query;
  final String? selectedSection;
  final String? filterSection;
  final String? categoryName;

  const SearchFilter({
    super.key,
    this.query,
    this.selectedSection,
    this.filterSection,
    this.categoryName,
  });

  @override
  State<SearchFilter> createState() => _SearchFilterState();
}

class _SearchFilterState extends State<SearchFilter> {
  String selectedFilter = "";
  List<dynamic> trips = [];
  List<int> selectedDurations = [];
  String? minPrice;
  String? maxPrice;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 1;
  final int limit = 4;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    //* Detect when user reaches bottom for infinite scroll
    _scrollController.addListener(_scrollListener);

    if (widget.filterSection != null && widget.filterSection!.isNotEmpty) {
      _fetchTripsBySection(widget.filterSection!);
    } else if (widget.categoryName != null && widget.categoryName!.isNotEmpty) {
      _fetchTripsByCategory(widget.categoryName!);
    } else {
      _fetchTrips();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchTripsBySection(String section) async {
    setState(() => isLoading = true);

    try {
      final response = await ApiService.get("/trips?page=1&limit=$limit");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> allTrips = data['items'] ?? [];

        //* Filter by section key inside 'sections'
        final filtered = allTrips.where((trip) {
          final sections = (trip["sections"] as List?)?.cast<String>() ?? [];
          return sections.contains(section);
        }).toList();

        setState(() {
          trips = filtered;
          hasMore = false;
        });
      } else {
        debugPrint("Failed to fetch trips: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching filtered trips: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchTripsByCategory(String categoryName) async {
    setState(() => isLoading = true);
    try {
      final response = await ApiService.get("/trips?page=1&limit=$limit");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> allTrips = data['items'] ?? [];

        //* Filter by category name (case-insensitive)
        final filtered = allTrips.where((trip) {
          final categories = (trip["categories"] as List?) ?? [];
          return categories.any((cat) =>
              (cat["name"]?.toString().toLowerCase() ?? "") ==
              categoryName.toLowerCase());
        }).toList();

        setState(() {
          trips = filtered;
          hasMore = false;
        });
      } else {
        debugPrint("Failed to fetch trips: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching category trips: $e");
    } finally {
      setState(() => isLoading = false);
    }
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
      List<Map<String, dynamic>> allTrips = [];

      //* If no duration selected, fetch once without days param
      final durationsToFetch = selectedDurations.isNotEmpty ? selectedDurations : [null];

      for (var days in durationsToFetch) {
        final params = {
          "page": "$currentPage",
          "limit": "$limit",
        };

        if (days != null) {
          params["days"] = days.toString();
        }
        if (minPrice != null && minPrice!.isNotEmpty) {
          params["minPrice"] = minPrice!;
        }
        if (maxPrice != null && maxPrice!.isNotEmpty) {
          params["maxPrice"] = maxPrice!;
        }

        final queryString =
            params.entries.map((e) => "${e.key}=${e.value}").join("&");

        final response = await ApiService.get("/trips?$queryString");

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final List<dynamic> newTrips = data['items'] ?? [];

          allTrips.addAll(List<Map<String, dynamic>>.from(newTrips));
        } else {
          print("Failed to fetch trips: ${response.statusCode}");
        }
      }

      //* Deduplicate trips by id (optional)
      final uniqueTrips = {
        for (var t in allTrips) t["id"]: t,
      }.values.toList();

      setState(() {
        if (loadMore) {
          trips.addAll(uniqueTrips);
        } else {
          trips = uniqueTrips;
        }
        hasMore = uniqueTrips.length == limit;
        currentPage++;
      });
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
    List<int> tempDurations = List.from(selectedDurations);
    final minPriceController = TextEditingController(text: minPrice ?? "");
    final maxPriceController = TextEditingController(text: maxPrice ?? "");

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
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 60,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "Filter",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold
                        ),
                      ),
                      const SizedBox(width: 48), //* Spacer to center title
                    ],
                  ),
                  const SizedBox(height: 8),

                  //* Berdasarkan Durasi
                  const Text(
                    "Berdasarkan Durasi",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Column(
                    children: List.generate(5, (index) {
                      final day = index + 1;
                      return CheckboxListTile(
                        value: tempDurations.contains(day),
                        onChanged: (checked) {
                          setModalState(() {
                            if (checked == true) {
                              tempDurations.add(day);
                            } else {
                              tempDurations.remove(day);
                            }
                          });
                        },
                        title: Text("$day Hari"),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.blue,
                        checkColor: Colors.white,
                        side: const BorderSide(color: Colors.black, width: 1.5),
                        contentPadding: EdgeInsets.zero,
                      );
                    }),
                  ),

                  const SizedBox(height: 12),

                  //* Berdasarkan Harga
                  const Text(
                    "Berdasarkan Harga",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: minPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: "Harga Minimal",
                            hintStyle: TextStyle(color: Colors.black38),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.black),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: maxPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: "Harga Maksimal",
                            hintStyle: TextStyle(color: Colors.black38),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.black),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  //* Apply Button
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              tempDurations.clear();
                              minPriceController.clear();
                              maxPriceController.clear();
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Color(0xFF2F80ED), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Reset Filter",
                            style: TextStyle(
                              color: Color(0xFF2F80ED),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedDurations = tempDurations;
                              minPrice = minPriceController.text;
                              maxPrice = maxPriceController.text;
                            });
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