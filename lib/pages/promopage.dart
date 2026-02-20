import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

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

class _PromoPageState extends State<PromoPage> with SingleTickerProviderStateMixin {
  bool _isSearching = false;
  bool _isLoadingPromos = false;
  // ignore: unused_field
  bool _isLoadingVouchers = false;
  int? _userId;
  String? _promoError;
  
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

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });

    _loadUserId();
    _loadAllPromos();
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

  Future<void> _loadAllPromos() async {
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

    return Container(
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
              child: Image.network(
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
              ),
            ),
          
          const SizedBox(width: 12),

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
                
                GestureDetector(
                  onTap: () => _showPromoDetailModal(promo),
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

          //* Klaim Button
          if (!simpleView)
            ElevatedButton(
              onPressed: () {
                // Add flag to distinguish code promo from applicable promo
                final promoWithFlag = Map<String, dynamic>.from(promo);
                promoWithFlag['_isCodePromo'] = isFromSearch;

                Navigator.pop(context, promoWithFlag);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFFFE5E00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Klaim',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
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

    return Container(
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
              child: Image.network(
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

          //* Klaim Button
          if (!simpleView) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                if (widget.showAppBar) {
                  Navigator.pop(context, voucher);
                } else {
                  _showVoucherClaimDialog(voucher);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFFFE5E00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Klaim',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required String title,
    required String value,
    bool alignEnd = false,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showPromoDetailModal(Map<String, dynamic> promo) {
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
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    const Text(
                      'Deskripsi Promo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          //* Title
                          if (promo['discountMode'] == 'percentage')
                            Text(
                              "Diskon up to ${promo['discountValue']}%",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          
                          if (promo['discountMode'] == 'fixed')
                            Text(
                              "Diskon up to ${Formatter.formatPrice(promo['discountValue'])}",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                          const SizedBox(height: 16),

                          //* First Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDetailItem(
                                title: "Periode Pembelian",
                                value: 
                                "${formatIndoDate(promo['purchasePeriodFrom'])} - "
                                "${formatIndoDate(promo['purchasePeriodTo'])}",
                              ),
                              _buildDetailItem(
                                title: "Periode Pemakaian",
                                value: 
                                "${formatIndoDate(promo['usagePeriodFrom'])} - "
                                "${formatIndoDate(promo['usagePeriodTo'])}",
                                alignEnd: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    
                    const SizedBox(height: 12),
                    
                    const Text(
                      'Syarat & Ketentuan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Html(
                      data: promo['terms'] ?? '',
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

  void _showVoucherClaimDialog(Map<String, dynamic> voucher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Klaim Voucher"),
        content: Text("Apakah Anda ingin mengklaim voucher ${voucher['promo']['name']}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement claim voucher API call
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Voucher berhasil diklaim!"),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text("Klaim"),
          ),
        ],
      ),
    );
  }
}