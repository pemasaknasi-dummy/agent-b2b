import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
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
  // ignore: unused_field
  bool _isSearching = false;
  // ignore: unused_field
  bool _isLoadingPromos = false;
  int? _userId;
  String? _promoError;
  
  List<Map<String, dynamic>> _filteredPromos = [];
  // ignore: unused_field
  List<Map<String, dynamic>> _allPromos = [];
  // ignore: unused_field
  List<Map<String, dynamic>> _myVouchers = [];

  final TextEditingController _promoCodeController = TextEditingController();
  // ignore: unused_field
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserId();
    if (!widget.showAppBar) {
      _loadAllPromos();
    }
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
      final response = await ApiService.get('/promos/applicable?tripId=37&date=2026-02-17&participantCount=2');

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
    if (_userId == null) return;

    try {
      final response = await ApiService.get('/promos/by-users/$_userId');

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
        });
      }
    } catch (e) {
      debugPrint("Error loading my vouchers: $e");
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

        const SizedBox(height: 10),

        Expanded(
          child: _buildPromoList(_filteredPromos),
        ),
      ],
    );
  }

  Widget _buildMainView() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Main Container
            Column(
              children: [
                Container(
                  margin: EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Voucher Section
                      const Text(
                        "Voucher Kamu",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildVoucherEmptyState(),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Promo Section
                      const Text(
                        "Promo Saat ini",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildPromoEmptyState(),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Widget _buildVoucherCard() {
  //   return Container(
  //     padding: const EdgeInsets.all(12),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16),
  //       border: Border.all(color: Colors.grey.shade300),
  //     ),
  //     child: Row(
  //       children: [
  //         ClipRRect(
  //           borderRadius: BorderRadius.circular(12),
  //           child: Image.asset(
  //             'assets/sample_voucher.png',
  //             width: 60,
  //             height: 60,
  //             fit: BoxFit.cover,
  //           ),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: const [
  //               Text(
  //                 "Cashback Rp 70.000 untuk se...",
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.w600,
  //                 ),
  //               ),
  //               SizedBox(height: 4),
  //               Text(
  //                 "Valid sampai 10 Maret 2026",
  //                 style: TextStyle(
  //                   color: Colors.grey,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         )
  //       ],
  //     ),
  //   );
  // }

  Widget _buildPromoList(List<Map<String, dynamic>> promos) {
    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      itemCount: promos.length,
      itemBuilder: (context, index) {
        final promo = promos[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Promo Section
              const Text(
                "Promo Saat ini",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 16),

              _buildPromoItem(promo),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPromoItem(Map<String, dynamic> promo) {
    final name = promo['name'] ?? '';
    final imageUrl = promo['image'];
    final discount = (promo['discountValue'] as num?)?.toInt() ?? 0;
    final discountMode = promo['discountMode']?.toString();

    String discountText;
    if (discountMode == 'percentage') {
      discountText = "Diskon $discount%";
    } else {
      discountText = "Diskon ${Formatter.formatPrice(discount)}";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
                
                // Discount Badge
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
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Lihat Detail button
                GestureDetector(
                  onTap: () => _showPromoDetailModal(promo),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Detail',
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color(0XFFFE5E00),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: const Color(0XFFFE5E00),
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
          ElevatedButton(
            onPressed: () {
            if (widget.showAppBar) {
              Navigator.pop(context, promo);
            } else {
              _showPromoClaimDialog(promo);
            }
          },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFFE5E00),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    const Text(
                      'Deskripsi:',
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
                    
                    // Extra bottom padding for better scrolling
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            
            //* Klaim Button (Fixed at bottom)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (widget.showAppBar) {
                      Navigator.pop(context, promo);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Voucher berhasil diklaim!"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFBD101),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Klaim",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showPromoClaimDialog(Map<String, dynamic> promo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Klaim Voucher"),
        content: Text("Apakah Anda ingin mengklaim voucher ${promo['name']}?"),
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

  Widget _buildVoucherEmptyState() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Belum Ada Voucher Seru Saat Ini",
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

  Widget _buildPromoEmptyState() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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