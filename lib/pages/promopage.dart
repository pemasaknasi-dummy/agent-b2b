import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/promo_card.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class PromoPage extends StatefulWidget {
  final bool showAppBar;

  const PromoPage({
    super.key,
    this.showAppBar = false, //* Default to false (no back button) for MainScreen navigation
  });

  @override
  State<PromoPage> createState() => _PromoPageState();
}

class _PromoPageState extends State<PromoPage> {
  bool _isLoading = true;
  bool promoApplied = false;
  String? _promoError;
  int discountAmount = 0;

  List<Map<String, dynamic>> _allPromos = [];
  List<Map<String, dynamic>> _filteredPromos = [];
  final TextEditingController _promoCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPromos();
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadPromos() async {
    try {
      setState(() => _isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("userId");

      if (userId == null) {
        debugPrint("No userId found in SharedPreferences!");
        setState(() {
          _allPromos = [];
          _filteredPromos = [];
          _isLoading = false;
        });
        return;
      }

      final response = await ApiService.get("/promos/by-user/$userId");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> promosList = [];

        //* Handle different response formats
        if (decoded is List) {
          promosList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          final data = decoded["data"];
          if (data is List) {
            promosList = data;
          } else if (data is Map<String, dynamic>) {
            final items = data["items"];
            if (items is List) {
              promosList = items;
            }
          }
          //* Fallback when API returns a single promo object
          if (promosList.isEmpty && decoded.containsKey("id")) {
            promosList = [decoded];
          }
        }

        //* Filter only usable promos
        final usablePromos = promosList.where((promo) {
          final isUsable = promo["isUsable"];
          if (isUsable is bool) return isUsable;
          if (isUsable is num) return isUsable != 0;
          return true;
        }).map((promo) => promo as Map<String, dynamic>).toList();

        setState(() {
          _allPromos = usablePromos;
          _filteredPromos = []; //* Initially show no promos (empty state)
          _isLoading = false;
        });

        debugPrint("Loaded ${_allPromos.length} promos");
      } else {
        debugPrint("Failed to load promos: ${response.statusCode}");
        setState(() {
          _allPromos = [];
          _filteredPromos = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching promos");
      setState(() {
        _allPromos = [];
        _filteredPromos = [];
        _isLoading = false;
      });
    }
  }

  void _applyPromo() {
    final code = _promoCodeController.text.trim();

    if (code.isEmpty) {
      //* If search is empty, show empty state (no promos)
      setState(() {
        _filteredPromos = [];
        _promoError = null;
      });
      return;
    }

    //* Filter promos by exact code match (case-insensitive)
    final matchedPromos = _allPromos.where((promo) {
      final promoCode = (promo["code"] ?? "").toString();
      return promoCode == code; //* Exact match only, not partial
    }).toList();

    setState(() {
      if (matchedPromos.isEmpty) {
        _filteredPromos = [];
        _promoError = "Kode voucher tidak valid";
      } else {
        _filteredPromos = matchedPromos;
        _promoError = null;
      }
    });

    debugPrint("Searching for code '$code': found ${matchedPromos.length} promos");
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ));

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: widget.showAppBar
            ? AppBar(
                scrolledUnderElevation: 0,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                title: const Text(
                  "Promo",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
                systemOverlayStyle: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                ),
              )
            : AppBar(
                backgroundColor: Colors.white,
                automaticallyImplyLeading: false, //* No back button when used in MainScreen
                title: const Text(
                  "Promo",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(
                    color: Colors.grey.shade300,
                    height: 1,
                  ),
                ),
                centerTitle: true,
              ),

        body: _isLoading
            ? const SkeletonPromoPage()
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* Always Visible — Input Kode Promo
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Kode Promo",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoCodeController,
                                  decoration: InputDecoration(
                                    hintText: "Masukan kode vouchermu",
                                    errorText: _promoError,
                                    hintStyle: TextStyle(color: Colors.grey.shade400),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: Colors.blue,
                                        width: 1.5,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: _applyPromo,
                                child: const Text(
                                  "Cari",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    //* Content — Either Empty State or Promo list
                    Expanded(
                      child: _filteredPromos.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              physics: const ClampingScrollPhysics(),
                              itemCount: _filteredPromos.length,
                              itemBuilder: (context, index) {
                                final promo = _filteredPromos[index];
                                final expiryStr = promo["expiry"]?.toString() ?? "";
                                final expiryDate = expiryStr.isNotEmpty
                                    ? DateTime.tryParse(expiryStr)
                                    : null;
                                
                                return PromoCard(
                                  imageUrl: promo["image"]?.toString() ?? "",
                                  discountAmount: (promo["discount"] as num?)?.toInt() ?? 0,
                                  title: promo["name"]?.toString() ?? "",
                                  description: promo["description"]?.toString() ?? "",
                                  promoCode: promo["code"]?.toString() ?? "",
                                  expiryDate: expiryDate ?? DateTime.now(),
                                  onClaim: () {
                                    //* Navigate back to OrderSummary with selected promo
                                    debugPrint("Claiming promo: ${promo["code"]}");
                                    Navigator.pop(context, promo);
                                  },
                                );
                              },
                            )
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                "assets/icons/icon_empty_promo.webp",
                height: 180,
              ),
              const SizedBox(height: 16),
              const Text(
                "Belum Ada Promo Seru Saat Ini",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Tunggu sebentar, tim kami sedang menyiapkan penawaran perjalanan terbaik untukmu!",
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
