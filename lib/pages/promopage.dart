import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/promo_card.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PromoPage extends StatefulWidget {
  final bool showAppBar;
  final int? tripId;

  const PromoPage({
    super.key,
    this.showAppBar = false, //* Default to false (no back button) for MainScreen navigation
    this.tripId,
  });

  @override
  State<PromoPage> createState() => _PromoPageState();
}

class _PromoPageState extends State<PromoPage> {
  // ignore: unused_field
  bool _isSearching = false;
  int? _userId;
  String? _promoError;
  
  List<Map<String, dynamic>> _filteredPromos = [];
  final TextEditingController _promoCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("userId");

      setState(() {
        _userId = userId;
      });

      if (userId == null) {
        debugPrint("No userId found in SharedPreferences!");
      } else {
        debugPrint("Loaded userId: $userId");
      }
    } catch (e) {
      debugPrint("Error loading userId: $e");
    }
  }

  void _applyPromo() async {
    final code = _promoCodeController.text.trim();

    if (code.isEmpty) {
      //* If search is empty, show empty state (no promos)
      setState(() {
        _filteredPromos = [];
        _promoError = null;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _promoError = null;
      _filteredPromos = [];
    });

    try {
      // Get userId from SharedPreferences
      if (_userId == null) {
        setState(() {
          _filteredPromos = [];
          _promoError = "User tidak ditemukan. Silakan login kembali.";
          _isSearching = false;
        });
        return;
      }

      final params = {'q': code};

      final queryParams = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get('/promos/by-user/$_userId?$queryParams&tripId=${widget.tripId}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Handle different response structures
        List<dynamic> promosList = [];

        if (data is List) {
          promosList = data;
        } else if (data is Map) {
          if (data['promos'] != null) {
            promosList = data['promos'];
          } else if (data['data'] != null) {
            if (data['data'] is List) {
              promosList = data['data'];
            } else if (data['data'] is Map && data['data']['items'] != null) {
              promosList = data['data']['items'];
            }
          }
          // Fallback when API returns a single promo object
          if (promosList.isEmpty && data.containsKey('id')) {
            promosList = [data];
          }
        }

        if (promosList.isEmpty) {
          setState(() {
            _filteredPromos = [];
            _promoError = "Kode voucher tidak valid atau sudah tidak berlaku";
            _isSearching = false;
          });
        } else {
          // Filter only usable promos
          final usablePromos = promosList.where((promo) {
            final isUsable = promo["isUsable"];
            if (isUsable is bool) return isUsable;
            if (isUsable is num) return isUsable != 0;
            return true;
          }).toList();

          setState(() {
            _filteredPromos = usablePromos
                .map((p) => Map<String, dynamic>.from(p))
                .toList();
            _promoError = usablePromos.isEmpty 
                ? "Kode voucher tidak dapat digunakan"
                : null;
            _isSearching = false;
          });
        }
      } else if (response.statusCode == 404) {
        setState(() {
          _filteredPromos = [];
          _promoError = "Kode voucher tidak ditemukan";
          _isSearching = false;
        });
      } else {
        try {
          final data = json.decode(response.body);
          final errorMessage = data['message'] ?? 'Terjadi kesalahan saat mencari voucher';
          setState(() {
            _filteredPromos = [];
            _promoError = errorMessage;
            _isSearching = false;
          });
        } catch (e) {
          setState(() {
            _filteredPromos = [];
            _promoError = "Terjadi kesalahan. Silakan coba lagi.";
            _isSearching = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _filteredPromos = [];
        _promoError = "Terjadi kesalahan. Silakan coba lagi.";
        _isSearching = false;
      });
    }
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
                backgroundColor: Colors.grey.shade100,
                automaticallyImplyLeading: false, //* No back button when used in MainScreen
                // title: const Text(
                //   "Promo",
                //   style: TextStyle(
                //     color: Colors.black,
                //     fontSize: 18,
                //     fontWeight: FontWeight.bold,
                //   ),
                // ),
                // bottom: PreferredSize(
                //   preferredSize: const Size.fromHeight(1.0),
                //   child: Container(
                //     color: Colors.grey.shade300,
                //     height: 1,
                //   ),
                // ),
                // centerTitle: true,
              ),

        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.showAppBar)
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
                                hintStyle: TextStyle(color: Colors.grey.shade400),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Colors.blue,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _applyPromo(),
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
                            onPressed: _isSearching ? null : _applyPromo,
                            child: _isSearching
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    "Cari",
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),
                        ],
                      ),
                      
                      //* Error message
                      if (_promoError != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade700,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _promoError!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              //* Content — Either Empty State or Promo list
              Expanded(
                child: _filteredPromos.isEmpty
                    ? widget.showAppBar
                        ? _buildEmptyState()
                        : _buildMaintenanceState()
                    : ListView.builder(
                        physics: const ClampingScrollPhysics(),
                        itemCount: _filteredPromos.length,
                        itemBuilder: (context, index) {
                          final promo = _filteredPromos[index];

                          // Parse dates safely
                          final purchaseFromStr = promo["purchasePeriodFrom"]?.toString() ?? "";
                          final purchaseToStr = promo["purchasePeriodTo"]?.toString() ?? "";
                          final usageFromStr = promo["usagePeriodFrom"]?.toString() ?? "";
                          final usageToStr = promo["usagePeriodTo"]?.toString() ?? "";
                          
                          final purchaseFrom = purchaseFromStr.isNotEmpty
                              ? DateTime.tryParse(purchaseFromStr)
                              : null;
                          final purchaseTo = purchaseToStr.isNotEmpty
                              ? DateTime.tryParse(purchaseToStr)
                              : null;
                          final usageFrom = usageFromStr.isNotEmpty
                              ? DateTime.tryParse(usageFromStr)
                              : null;
                          final usageTo = usageToStr.isNotEmpty
                              ? DateTime.tryParse(usageToStr)
                              : null;
                          
                          return PromoCard(
                            imageUrl: promo["image"]?.toString() ?? "",
                            discountValue: (promo["discountValue"] as num?)?.toInt() ?? 0,
                            discountMode: promo["discountMode"]?.toString() ?? "fix-amount",
                            title: promo["name"]?.toString() ?? "",
                            description: promo["description"]?.toString() ?? "",
                            purchaseFrom: purchaseFrom,
                            purchaseTo: purchaseTo,
                            usageFrom: usageFrom,
                            usageTo: usageTo,
                            quotaMinimum: (promo["quotaMinimum"] as num?)?.toInt() ?? 0,
                            terms: promo["terms"]?.toString() ?? "",
                            onClaim: () {
                              //* Navigate back to OrderSummary with selected promo
                              debugPrint("Claiming promo: ${promo["code"]}");
                              Navigator.pop(context, promo);
                            },
                          );
                        },
                      ),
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

  Widget _buildMaintenanceState() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                "assets/icons/icon_maintenance.webp",
                height: 150,
              ),
              const SizedBox(height: 16),
              const Text(
                "Halaman masih dalam perbaikan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Untuk sementara klaim voucher bisa dilakukan di halaman checkout. atau informasi promosi bisa diakses di website travelbuddies.co.id",
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const _InAppWebViewPage(
                        title: "Promo",
                        url: "https://travelbuddies.co.id/promo",
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Lihat Informasi Promo",
                  style: TextStyle(
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InAppWebViewPage extends StatefulWidget {
  final String title;
  final String url;

  const _InAppWebViewPage({
    required this.title,
    required this.url,
  });

  @override
  State<_InAppWebViewPage> createState() => _InAppWebViewPageState();
}

class _InAppWebViewPageState extends State<_InAppWebViewPage> {
  bool _isLoading = true;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}