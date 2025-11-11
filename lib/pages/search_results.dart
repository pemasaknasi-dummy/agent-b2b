import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';

class SearchResults extends StatefulWidget {
  final String? query;
  final String? selectedSection;
  final String? filterSection;
  final String? categoryName;

  const SearchResults({
    super.key,
    this.query,
    this.selectedSection,
    this.filterSection,
    this.categoryName,
  });

  @override
  State<SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends State<SearchResults> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final int pageSize = 10;
  List<Map<String, dynamic>> trips = [];
  List<int> selectedDurations = [];
  List<dynamic> searchResults = [];
  int currentPage = 1;
  String selectedFilter = "";
  String? minPrice;
  String? maxPrice;
  String? error;
  bool isFocused = false;
  bool isSearching = false;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  bool get isFilterActive {
    final hasDuration = selectedDurations.isNotEmpty;
    final hasMin = (minPrice != null && minPrice!.trim().isNotEmpty);
    final hasMax = (maxPrice != null && maxPrice!.trim().isNotEmpty);
    return hasDuration || hasMin || hasMax;
  }

  @override
  void initState() {
    super.initState();
    //* Detect when user reaches bottom for infinite scroll
    _scrollController.addListener(_scrollListener);
    _focusNode.addListener(() {
      setState(() => isFocused = _focusNode.hasFocus);
    });

    if (widget.filterSection != null && widget.filterSection!.isNotEmpty) {
      _fetchTripsBySection(widget.filterSection!, loadMore: false);
    } else if (widget.categoryName != null && widget.categoryName!.isNotEmpty) {
      _fetchTripsByCategory(widget.categoryName!, loadMore: false);
    } else {
      _fetchTrips(loadMore: false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textEditingController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (!hasMore || isLoadingMore || isLoading) return;

    final threshold = 200.0;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - threshold) {
      //* call the correct fetch with loadMore:true
      if (widget.categoryName != null && widget.categoryName!.isNotEmpty) {
        _fetchTripsByCategory(widget.categoryName!, loadMore: true);
      } else if (widget.filterSection != null && widget.filterSection!.isNotEmpty) {
        _fetchTripsBySection(widget.filterSection!, loadMore: true);
      } else {
        _fetchTrips(loadMore: true);
      }
    }
  }

  Future<void> _fetchSearchResults(String query) async {
    if (query.length < 3) {
      setState(() {
        searchResults = [];
        error = null;
      });
      return;
    }

    setState(() {
      isSearching = true;
      error = null;
    });

    try {
      final response = await ApiService.get("/trips?q=$query");

      if (response.statusCode == 200) {
        dynamic data = jsonDecode(response.body);
        final results = data is Map && data["items"] != null
            ? data["items"]
            : (data is List ? data : []);

        setState(() {
          searchResults = results;
          isSearching = false;
        });
      } else {
        setState(() {
          error = "Terjadi kesalahan (Status ${response.statusCode})";
          isSearching = false;
        });
      }
    } catch (e) {
      setState(() {
        error = "Gagal memuat hasil: ${e.toString()}";
        isSearching = false;
      });
    }
  }

  Future<void> _fetchTripsBySection(String section, {bool loadMore = false}) async {
    if ((loadMore && isLoadingMore) || (!loadMore && isLoading) || !hasMore) return;

    setState(() {
      if (loadMore) {
        isLoadingMore = true;
      } else {
        isLoading = true;
        currentPage = 1;
        hasMore = true;
        trips.clear();
      }
    });

    try {
      final response = await ApiService.get("/trips?page=$currentPage&pageSize=$pageSize");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Map<String, dynamic>> pageTrips =
            List<Map<String, dynamic>>.from(data['items'] ?? []);

        final filteredPage = pageTrips.where((trip) {
          final sections = (trip["sections"] as List?)?.cast<String>() ?? [];
          return sections.contains(section);
        }).toList();

        setState(() {
          if (loadMore) {
            trips.addAll(filteredPage);
          } else {
            trips = filteredPage;
          }

          hasMore = filteredPage.length == pageSize;
          if (hasMore) currentPage++;
        });
      } else {
        debugPrint("Failed to fetch trips by section: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching filtered trips: $e");
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _fetchTripsByCategory(String categoryName, {bool loadMore = false}) async {
    if ((loadMore && isLoadingMore) || (!loadMore && isLoading)) return;

    setState(() {
      if (loadMore) {
        isLoadingMore = true;
      } else {
        isLoading = true;
        currentPage = 1;
        hasMore = true;
        trips.clear();
      }
    });

    try {
      final response = await ApiService.get("/trips?page=$currentPage&pageSize=$pageSize");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Map<String, dynamic>> pageTrips =
            List<Map<String, dynamic>>.from(data['items'] ?? []);

        final filteredPage = pageTrips.where((trip) {
          final categories = (trip["categories"] as List?) ?? [];
          return categories.any((cat) =>
              (cat?["name"]?.toString().toLowerCase() ?? "") ==
              categoryName.toLowerCase());
        }).toList();

        setState(() {
          if (loadMore) {
            trips.addAll(filteredPage);
          } else {
            trips = filteredPage;
          }

          hasMore = filteredPage.length == pageSize;
          if (hasMore) currentPage++;
        });
      } else {
        debugPrint("Failed to fetch category trips: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching category trips: $e");
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _fetchTrips({bool loadMore = false}) async {
    if ((loadMore && isLoadingMore) || (!loadMore && isLoading)) return;

    setState(() {
      if (loadMore) {
        isLoadingMore = true;
      } else {
        isLoading = true;
        currentPage = 1;
        hasMore = true;
        trips.clear();
      }
    });

    try {
      final params = {
        "page": "$currentPage",
        "pageSize": "$pageSize",
      };

      //* Optional filters
      if (minPrice?.isNotEmpty == true) params["minPrice"] = minPrice!;
      if (maxPrice?.isNotEmpty == true) params["maxPrice"] = maxPrice!;
      if (selectedDurations.isNotEmpty) {
        params["days"] = selectedDurations.first.toString();
      }

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get("/trips?$queryString");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Map<String, dynamic>> newTrips = 
            List<Map<String, dynamic>>.from(data['items'] ?? []);

        setState(() {
          if (loadMore) {
            trips.addAll(newTrips);
          } else {
            trips = newTrips;
          }

          hasMore = newTrips.length == pageSize;
          if (hasMore) currentPage++;
        });
      } else {
        debugPrint("Failed to fetch trips: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching trips: $e");
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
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

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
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
                      child: TextField(
                        controller: _textEditingController,
                        focusNode: _focusNode,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          _focusNode.requestFocus();
                        },
                        onChanged: (value) => _fetchSearchResults(value),
                        decoration: InputDecoration(
                          hintText: "Temukan tempat liburanmu",
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          prefixIcon: const Icon(Icons.search, size: 25, color: Color(0xff828282)),
                          suffixIcon: _textEditingController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, color: Colors.black),
                                  onPressed: () {
                                    _textEditingController.clear();
                                    setState(() => searchResults = []);
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.all(10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: isFocused ? Colors.blue : Colors.grey,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    _buildFilterButton(),
                  ],
                ),
              ),

              //* Main Content
              Expanded(
                child: isSearching
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                        ? Center(child: Text(error!))
                        : (_textEditingController.text.isNotEmpty && searchResults.isNotEmpty)
                            ? RefreshIndicator(
                                onRefresh: () async {
                                  await _fetchSearchResults(_textEditingController.text);
                                },
                                child: GridView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 20,
                                    childAspectRatio: 0.67,
                                  ),
                                  itemCount: searchResults.length,
                                  itemBuilder: (context, index) {
                                    final trip = searchResults[index];
                                    return _buildTripCard(trip);
                                  },
                                ),
                              )
                            : (_textEditingController.text.isNotEmpty && searchResults.isEmpty)
                                ? const Center(child: Text("Tidak ada hasil ditemukan."))
                                : isLoading
                                    ? const Center(child: CircularProgressIndicator())
                                    : trips.isEmpty
                                        ? const Center(
                                            child:
                                                Text("Tidak ada paket wisata ditemukan."),
                                          )
                                        : RefreshIndicator(
                                            onRefresh: () async {
                                              if (widget.categoryName != null &&
                                                  widget.categoryName!.isNotEmpty) {
                                                await _fetchTripsByCategory(
                                                    widget.categoryName!,
                                                    loadMore: false);
                                              } else if (widget.filterSection != null &&
                                                  widget.filterSection!.isNotEmpty) {
                                                await _fetchTripsBySection(
                                                    widget.filterSection!,
                                                    loadMore: false);
                                              } else {
                                                await _fetchTrips(loadMore: false);
                                              }
                                            },
                                            child: GridView.builder(
                                              controller: _scrollController,
                                              padding:
                                                  const EdgeInsets.symmetric(horizontal: 16),
                                              gridDelegate:
                                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 12,
                                                mainAxisSpacing: 20,
                                                childAspectRatio: 0.67,
                                              ),
                                              itemCount:
                                                  trips.length + (isLoadingMore ? 1 : 0),
                                              itemBuilder: (context, index) {
                                                if (index == trips.length) {
                                                  return const Padding(
                                                    padding: EdgeInsets.all(16.0),
                                                    child: Center(
                                                      child: CircularProgressIndicator(
                                                          strokeWidth: 2),
                                                    ),
                                                  );
                                                }
                                                final trip = trips[index];
                                                return _buildTripCard(trip);
                                              },
                                            ),
                                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    final active = isFilterActive;

    return OutlinedButton.icon(
      onPressed: _openFilterModal,
      icon: Icon(
        Icons.filter_list,
        color: active ? Colors.blue : Colors.black,
      ),
      label: Text(
        "Filter",
        style: TextStyle(
          color: active ? Colors.blue : Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: active ? Colors.blue.shade50 : Colors.white,
        side: BorderSide(
          color: active ? Colors.blue.shade300 : Colors.black87,
          width: active ? 1 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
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
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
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