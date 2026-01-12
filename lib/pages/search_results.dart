import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/responsive_helper.dart';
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
  final List<Map<String, dynamic>> priceOptions = [
    {
      "label": "Rp 0 - Rp 500.000",
      "min": 0,
      "max": 500000,
    },
    {
      "label": "Rp 500.000 - Rp 1.000.000",
      "min": 500000,
      "max": 1000000,
    },
    {
      "label": "> Rp 1.000.000",
      "min": 1000000,
      "max": null,
    },
  ];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final int pageSize = 14;
  List<Map<String, dynamic>> trips = [];
  List<int> selectedDurations = [];
  List<dynamic> searchResults = [];
  int currentPage = 1;
  int? selectedPriceRanges;
  String selectedFilter = "";
  String? error;
  bool isFocused = false;
  bool isSearching = false;
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  bool get isFilterActive => selectedDurations.isNotEmpty || selectedPriceRanges != null;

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
      final response = await ApiService.get("/trips?section=$section&page=$currentPage&pageSize=$pageSize");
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
      final categorySlug = categoryName.toLowerCase().replaceAll(' ', '-');
      final sortBy = "price_asc";

      //* Build query parameters
      final params = {
        "page": "$currentPage",
        "pageSize": "$pageSize",
        "category": categorySlug,
        "sortBy": sortBy,
      };

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get("/trips?$queryString");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Map<String, dynamic>> pageTrips =
            List<Map<String, dynamic>>.from(data['items'] ?? []);

        setState(() {
          if (loadMore) {
            trips.addAll(pageTrips);
          } else {
            trips = pageTrips;
          }

          hasMore = pageTrips.length == pageSize;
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
      //* Convert durations to comma string, example: "1,3,5"
      String? daysParam = selectedDurations.isNotEmpty ? selectedDurations.join(",") : null;
      int? minPrice;
      int? maxPrice;

      if (selectedPriceRanges != null) {
        final selected = priceOptions[selectedPriceRanges!];
        minPrice = selected["min"];
        maxPrice = selected["max"];
      }

      final params = {
        "page": "$currentPage",
        "pageSize": "$pageSize",
        if (minPrice != null) "minPrice": "$minPrice",
        if (maxPrice != null) "maxPrice": "$maxPrice",
        if (daysParam != null) "days": daysParam,
      };

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get("/trips?$queryString");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Map<String, dynamic>> newTrips = 
            List<Map<String, dynamic>>.from(data['items'] ?? []);
        
        //* Sort by days ascending
        newTrips.sort((a, b) {
          final da = (a["days"] ?? 0) as int;
          final db = (b["days"] ?? 0) as int;
          return da.compareTo(db);
        });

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
    int? tempPriceRanges = selectedPriceRanges;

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

                  Column(
                    children: List.generate(priceOptions.length, (index) {
                      final option = priceOptions[index];
                      return RadioListTile<int>(
                        value: index,
                        groupValue: tempPriceRanges,
                        onChanged: (value) {
                          setModalState(() {
                            tempPriceRanges = value;
                          });
                        },
                        title: Text(option["label"]),
                        activeColor: Colors.blue,
                        contentPadding: EdgeInsets.zero,
                      );
                    }),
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
                              tempPriceRanges = null;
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
                              selectedPriceRanges = tempPriceRanges;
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
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Colors.grey,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Colors.blue,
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
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveHelper.getCrossAxisCount(context),
                                    childAspectRatio: ResponsiveHelper.getChildAspectRatio(context),
                                    crossAxisSpacing: ResponsiveHelper.getSpacing(context),
                                    mainAxisSpacing: ResponsiveHelper.getSpacing(context),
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
                                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: ResponsiveHelper.getCrossAxisCount(context),
                                                childAspectRatio: ResponsiveHelper.getChildAspectRatio(context),
                                                crossAxisSpacing: ResponsiveHelper.getSpacing(context),
                                                mainAxisSpacing: ResponsiveHelper.getSpacing(context),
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
    final categories = (trip["categories"] as List?)
                    ?.map((cat) => cat?["name"]?.toString() ?? "")
                    .where((name) => name.isNotEmpty)
                    .toList() ?? [];
    // final rating = trip["rating"]?.toString() ?? "0";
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
          border: Border.all(
            color: Colors.black26,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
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

                //* Duration orange badge
                Positioned(
                  bottom: 1,
                  right: 1,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Color(0XFFFE5E00),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      "${trip['days'] ?? 0} Hari",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (categories.isNotEmpty)
                      categories.length >= 2
                          ? SizedBox(
                              height: 28,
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
                    const SizedBox(height: 4),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        // Text(
                        //   rating,
                        //   style: const TextStyle(
                        //     fontSize: 13,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
                        // const SizedBox(width: 4),
                        // ...List.generate(5, (starIndex) {
                        //   final ratingValue = double.tryParse(rating) ?? 0.0;
                        //   return Icon(
                        //     starIndex < ratingValue.floor()
                        //         ? Icons.star
                        //         : Icons.star_border,
                        //     size: 14,
                        //     color: Colors.amber,
                        //   );
                        // }),
                        const SizedBox(width: 4),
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
                    
                    const SizedBox(height: 8),
                    
                    //* Price (with promo handling)
                    (promoPrice != null && price != null && promoPrice < price)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                Formatter.formatPrice(price),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                Formatter.formatPrice(promoPrice),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          )
                        : Text(
                            Formatter.formatPrice(price ?? 0),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ],
                ),
              ),
          ],
        ),
      )
    );
  }
}