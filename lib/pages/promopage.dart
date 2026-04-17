import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class PromoPage extends StatefulWidget {
  final bool showAppBar;
  final int? tripId;
  final int? participantCount;
  final String? date;
  final int? tripDateId;

  const PromoPage({
    super.key,
    this.showAppBar = false, //* Default to false (no back button) for MainScreen navigation
    this.tripId,
    this.date,
    this.participantCount,
    this.tripDateId
  });

  @override
  State<PromoPage> createState() => _PromoPageState();
}

class _PromoPageState extends State<PromoPage> with SingleTickerProviderStateMixin {
  bool _isSearching = false;
  bool _isLoadingPromos = false;
  // ignore: unused_field
  bool _isLoadingVouchers = false;
  String? _promoError;
  int? _userId;
  // ignore: unused_field
  int _voucherDiscount = 0;
  // ignore: unused_field
  DiscountType _voucherDiscountType = DiscountType.fixed;
  
  List<Map<String, dynamic>> _filteredPromos = [];
  List<Map<String, dynamic>> _allPromos = [];
  List<Map<String, dynamic>> _myVouchers = [];

  final TextEditingController _promoCodeController = TextEditingController();
  late TabController _tabController;
  // ignore: unused_field
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserId();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    
    AnalyticsService.logViewPromo();

    if (widget.showAppBar && widget.tripId != null && widget.date != null) {
      _loadAllPromosWithParams(); // For search view
    } else {
      _loadAllPromosWithoutParams(); // For main view
    }

    _loadMyVouchers();
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  String formatIndoDate(String dateString) {
    final dateTime = DateTime.parse(dateString);
    return DateFormat('dd MMM yyyy', 'id_ID').format(dateTime);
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
        _loadMyVouchers();
      }
    } catch (e) {
      debugPrint("Error loading userId: $e");
    }
  }

  Future<Map<String, dynamic>?> _applyApplicablePromo(int promoId) async {
    try {
      if (_userId == null) {
        debugPrint('userId is null, cannot apply promo');
        return null;
      }
 
      if (widget.tripDateId == null) {
        debugPrint('tripDateId is null, cannot apply promo');
        return null;
      }
 
      if (widget.tripId == null) {
        debugPrint('tripId is null, cannot apply promo');
        return null;
      }
 
      if (widget.participantCount == null) {
        debugPrint('participantCount is null, cannot apply promo');
        return null;
      }
 
      final body = {
        "promoId": promoId,
        "tripId": widget.tripId,
        "tripDateId": widget.tripDateId,
        "userId": _userId,
        "participantCount": widget.participantCount,
      };
 
      final response = await ApiService.post('/promos/apply', body: body);
 
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data;
      } else {
        final errorData = json.decode(response.body);
        
        // Extract error message from "error" or "message" field
        final errorMessage = errorData['error'] ?? 
                            errorData['message'] ?? 
                            'Gagal menerapkan promo';
        
        return {
          'error': true,
          'message': errorMessage
        };
      }
    } catch (e) {
      debugPrint('Error applying promo: $e');
      return {
        'error': true,
        'message': 'Terjadi kesalahan saat menerapkan promo'
      };
    }
  }

  Future<void> _loadAllPromosWithoutParams() async {
    setState(() {
      _isLoadingPromos = true;
    });

    try {
      final response = await ApiService.get('/promos/applicable');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> promosList = [];
        if (data is List) {
          promosList = data;
        } else if (data is Map) {
          if (data['promos'] != null) {
            promosList = data['promos'];
          } else if (data['data'] != null) {
            promosList = data['data'] is List ? data['data'] : [data['data']];
          }
        }

        setState(() {
          _allPromos = promosList
              .map((p) => Map<String, dynamic>.from(p))
              .toList();
          _isLoadingPromos = false;
        });
      } else {
        setState(() {
          _allPromos = [];
          _isLoadingPromos = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading promos: $e");
      setState(() {
        _allPromos = [];
        _isLoadingPromos = false;
      });
    }
  }

  Future<void> _loadAllPromosWithParams() async {
    setState(() {
      _isLoadingPromos = true;
    });

    try {
      final params = {
        'tripId': widget.tripId.toString(),
        'date': widget.date!,
        'participantCount': widget.participantCount.toString(),
      };

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get('/promos/applicable?$queryString');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> promosList = [];
        if (data is List) {
          promosList = data;
        } else if (data is Map) {
          if (data['promos'] != null) {
            promosList = data['promos'];
          } else if (data['data'] != null) {
            promosList = data['data'] is List ? data['data'] : [data['data']];
          }
        }

        setState(() {
          _allPromos = promosList
              .map((p) => Map<String, dynamic>.from(p))
              .toList();
          _isLoadingPromos = false;
        });
      } else {
        setState(() {
          _allPromos = [];
          _isLoadingPromos = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading promos: $e");
      setState(() {
        _allPromos = [];
        _isLoadingPromos = false;
      });
    }
  }

  Future<void> _loadMyVouchers() async {
    setState(() {
      _isLoadingVouchers = true;
    });

    if (_userId == null) return;

    try {
      final response = await ApiService.get('/promos/vouchers/$_userId');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<dynamic> vouchersList = [];
        if (data is List) {
          vouchersList = data;
        } else if (data is Map) {
          if (data['vouchers'] != null) {
            vouchersList = data['vouchers'];
          } else if (data['data'] != null) {
            vouchersList = data['data'] is List ? data['data'] : [data['data']];
          }
        }

        setState(() {
          _myVouchers = vouchersList
              .map((v) => Map<String, dynamic>.from(v))
              .toList();
          _isLoadingVouchers = false;
        });
      } else {
        setState(() {
          _myVouchers = [];
          _isLoadingVouchers = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading my vouchers: $e");
      setState(() {
        _myVouchers = [];
        _isLoadingVouchers = false;
      });
    }
  }

  String buildPromoText(Map<String, dynamic> promo) {
    final value = (promo['discountValue'] as num?)?.toInt() ?? 0;
    final isPercentage = promo['discountMode'] == 'percentage';
    final isCashback = promo['rewardType'] == 'cashback_voucher';

    if (isCashback) {
      return isPercentage
          ? 'Cashback up to $value%'
          : 'Cashback up to ${Formatter.formatPrice(value)}';
    }

    return isPercentage
        ? 'Diskon up to $value%'
        : 'Diskon up to ${Formatter.formatPrice(value)}';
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
      
      // Only include tripId if it's not null
      if (widget.tripId != null) {
        params['tripId'] = widget.tripId.toString();
      }

      final queryParams = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get('/promos/by-user/$_userId?$queryParams');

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

            // Accept ONLY explicit true values
            if (isUsable == true) return true;
            if (isUsable is num && isUsable == 1) return true;

            return false;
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
      debugPrint("Error in _applyPromo: $e");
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(
                    color: Colors.grey.shade300,
                    height: 1,
                  ),
                ),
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
                centerTitle: true,
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(
                    color: Colors.grey.shade300,
                    height: 1,
                  ),
                ),
              ),

        body: widget.showAppBar
            ? _buildSearchView()
            : _buildMainView(),
      ),
    );
  }

  Widget _buildSearchView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 10),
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
                        hintText: "Masukkan kode voucher",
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

        Expanded(
          child: _buildSearchResultsContent(),
        ),
      ],
    );
  }

  Widget _buildSearchResultsContent() {
    //* If user has searched and we have results
    if (_filteredPromos.isNotEmpty) {
      return _buildPromoList(_filteredPromos, simpleView: false);
    }
    
    //* If user has searched but no results (and there's an error)
    if (_promoError != null && _promoCodeController.text.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                _promoError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return _buildPromoList(_allPromos, simpleView: false);
  }

  Widget _buildMainView() {
    return Column(
      children: [
        //* Tab Bar
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
            tabs: const [
              Tab(text: "Voucherku"),
              Tab(text: "Daftar Promo"),
            ],
          ),
        ),

        //* Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Voucherku Tab
              _buildMyVouchersTab(),
              
              // Daftar Promo Tab
              _buildPromoListTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMyVouchersTab() {
    if (_userId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.login, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                "Silakan login untuk melihat voucher Anda",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (_myVouchers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Belum ada voucher",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Klaim voucher dari daftar promo untuk mendapatkan diskon menarik!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return _buildVoucherList(_myVouchers, simpleView: true);
  }

  Widget _buildPromoListTab() {
    if (_isLoadingPromos) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allPromos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Belum ada promo tersedia",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Tunggu promo menarik dari kami!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return _buildPromoList(_allPromos, simpleView: true);
  }

  Widget _buildPromoList(
    List<Map<String, dynamic>> promos, {
    bool simpleView = false,
  }) {
    final bool isFromSearch = (promos == _filteredPromos && _filteredPromos.isNotEmpty);

    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      itemCount: promos.length,
      itemBuilder: (context, index) {
        final promo = promos[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _buildPromoItem(
            promo,
            simpleView: simpleView,
            isFromSearch: isFromSearch,
          ),
        );
      },
    );
  }

  Widget _buildPromoItem(
    Map<String, dynamic> promo, {
    bool simpleView = false,
    bool isFromSearch = false,
  }) {
    final name = promo['name'] ?? '';
    final imageUrl = promo['image'];
    final discountValue = promo['discountValue'] ?? promo['estimatedDiscount'];
    final discount = (discountValue as num?)?.toInt() ?? 0;
    final discountMode = promo['discountMode']?.toString();

    _voucherDiscount = discount;
    _voucherDiscountType = discountMode == 'percentage'
        ? DiscountType.percentage
        : DiscountType.fixed;

    String discountText;
    if (discountMode == 'percentage') {
      discountText = "Diskon $discount%";
    } else {
      discountText = "Diskon ${Formatter.formatPrice(discount)}";
    }

    return GestureDetector(
      onTap: () => _showPromoDetailModal(promo, isFromSearch: isFromSearch, simpleView: simpleView),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //* Promo Image
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.local_offer,
                              color: Colors.grey.shade400,
                              size: 40,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.local_offer,
                          color: Colors.grey.shade400,
                          size: 40,
                        ),
                      ),
              ),
            
            const SizedBox(width: 8),

            //* Promo Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Discount Badge
                  if (!simpleView)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Text(
                        discountText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                  
                  // Lihat Detail button
                  GestureDetector(
                    onTap: () => _showPromoDetailModal(promo, isFromSearch: isFromSearch, simpleView: simpleView),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Lihat Detail',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0XFFFE5E00),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0XFFFE5E00),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

          ],
        ),
      ),
    );
  }

  Widget _buildVoucherList(
    List<Map<String, dynamic>> vouchers, {
    bool simpleView = false,
  }) {
    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      itemCount: vouchers.length,
      itemBuilder: (context, index) {
        final promo = vouchers[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _buildVoucherItem(promo, simpleView: simpleView,),
        );
      },
    );
  }

  Widget _buildVoucherItem(
    Map<String, dynamic> voucher, {
    bool simpleView = false,
  }) {
    final name = voucher['promo']['name'] ?? '';
    final imageUrl = voucher['promo']['image'];

    return GestureDetector(
      onTap: () => _showVoucherDetailModal(voucher),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //* Promo Image
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                      imageUrl,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.local_offer,
                            color: Colors.grey.shade400,
                            size: 40,
                          ),
                        );
                      },
                    )
                    : Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.local_offer,
                          color: Colors.grey.shade400,
                          size: 40,
                        ),
                      ),
              ),
            
            const SizedBox(width: 8),

            //* Promo Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  GestureDetector(
                    onTap: () => _showVoucherDetailModal(voucher),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Lihat Detail',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0XFFFE5E00),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0XFFFE5E00),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

          ],
        ),
      ),
    );
  }

  void _showPromoDetailModal(Map<String, dynamic> promo, {
    bool simpleView = false,
    bool isFromSearch = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //* Fixed Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Detail Promo',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(modalContext),
                    icon: const Icon(Icons.close),
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
            
            //* Divider
            Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
            
            //* Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Promo Image
                    if (promo['image'] != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          promo['image'],
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.local_offer,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    Text(
                      promo['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 12),

                    //* Promo Info Box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //* Discount header
                          if (!simpleView)
                            Text(
                              buildPromoText(promo),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          const SizedBox(height: 12),
                          
                          //* Period info
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Periode Pembelian',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatPeriod(
                                        promo['purchasePeriodFrom'],
                                        promo['purchasePeriodTo'],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Periode Pemakaian',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatPeriod(
                                        promo['usagePeriodFrom'],
                                        promo['usagePeriodTo'],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 12),
                          
                          //* Additional info
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Platform',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Mobile',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Peserta Minimum',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      promo['quotaMinimum'] != null
                                          ? '${promo['quotaMinimum']} Peserta'
                                          : '1 Peserta',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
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

                    const SizedBox(height: 12),
                    
                    const Text(
                      'Deskripsi Promo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Html(
                      data: promo['description'] ?? '',
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                        ),
                      },
                    ),
                    
                    const SizedBox(height: 12),
                    
                    const Text(
                      'Syarat & Ketentuan:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Html(
                      data: promo['terms'] ?? '',
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ),

            //* Fixed Bottom Section with Klaim Button
            if (!simpleView)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    //* Klaim Button
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            final result = await _applyApplicablePromo(promo['id']);
                          
                            if (result != null) {
                              if (result['error'] == true) {
                                // Show dynamic error message from backend
                                Navigator.pop(modalContext); // Close modal first
                                
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(result['message'] ?? 'Gagal menerapkan promo'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                              } else {
                                // Success - update promo with API response data
                                final updatedPromo = Map<String, dynamic>.from(promo);
                                
                                // Mark as code promo
                                updatedPromo['_isCodePromo'] = isFromSearch;
                                
                                // Update with backend response
                                // updatedPromo['discountMode'] = result['discountMode'];
                                if (result['discountMode'] != null) {
                                  updatedPromo['discountMode'] = result['discountMode'];
                                }
                                
                                // Handle discountValue as String from backend
                                final discountValueRaw = result['discountValue'];
                                // if (discountValueRaw != null) {
                                //   if (discountValueRaw is String) {
                                //     updatedPromo['discountValue'] = int.tryParse(discountValueRaw) ?? 0;
                                //   } else if (discountValueRaw is num) {
                                //     updatedPromo['discountValue'] = discountValueRaw.toInt();
                                //   } else {
                                //     updatedPromo['discountValue'] = 0;
                                //   }
                                // } else {
                                //   updatedPromo['discountValue'] = 0;
                                // }
                                
                                // updatedPromo['rewardType'] = result['rewardType'];
                                if (discountValueRaw != null) {
                                  if (discountValueRaw is String) {
                                    final parsed = int.tryParse(discountValueRaw);
                                    if (parsed != null && parsed > 0) {
                                      updatedPromo['discountValue'] = parsed;
                                    }
                                    // If parsed is 0 or null, keep original promo['discountValue']
                                  } else if (discountValueRaw is num && discountValueRaw > 0) {
                                    updatedPromo['discountValue'] = discountValueRaw.toInt();
                                  }
                                  // If API returns 0, keep original promo['discountValue']
                                }
                                // If result['discountValue'] is null, keep original promo['discountValue']
                                
                                if (result['rewardType'] != null) {
                                  updatedPromo['rewardType'] = result['rewardType'];
                                }
                                
                                Navigator.pop(modalContext); // Close modal
                                
                                // Show success message
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(result['message'] ?? 'Promo berhasil diterapkan'),
                                    backgroundColor: Colors.green,
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                                
                                // Return to OrderSummary with result
                                Navigator.pop(context, updatedPromo);
                              }
                            } else {
                              // Null result - likely missing userId or tripDateId
                              Navigator.pop(modalContext); // Close modal
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tidak dapat menerapkan promo. Silakan coba lagi.'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 3),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFC107),
                            foregroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Klaim',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Helper function to format period dates (if not already present)
  String _formatPeriod(dynamic from, dynamic to) {
    if (from == null || to == null) return '-';
    
    try {
      final fromUtc = DateTime.parse(from.toString());
      final toUtc = DateTime.parse(to.toString());

      // Force Indonesia WIB (UTC+7)
      final fromDate = fromUtc.add(const Duration(hours: 7));
      final toDate = toUtc.add(const Duration(hours: 7));
      
      final months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      
      return '${fromDate.day} ${months[fromDate.month]} – ${toDate.day} '
        '${months[toDate.month]} ${toDate.year}';
    } catch (e) {
      return '-';
    }
  }

  void _showVoucherDetailModal(Map<String, dynamic> voucher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //* Fixed Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Detail Promo',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
            
            //* Divider
            Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
            
            //* Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Promo Image
                    if (voucher['promo']['image'] != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          voucher['promo']['image'],
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.local_offer,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    Text(
                      voucher['promo']['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    const Text(
                      'Deskripsi Voucher',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Html(
                      data: voucher['promo']['description'] ?? '',
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                        ),
                      },
                    ),
                    
                    // Extra bottom padding for better scrolling
                    const SizedBox(height: 24),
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