import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/pages/promopage.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class ApplicablePromoCard extends StatefulWidget {
  final int tripId;
  final String? date;
  final int participantCount;
  final int? tripDateId;
  final Function(Map<String, dynamic>? promo)? onPromoSelected;
  final Function(Map<String, dynamic>? promo)? onCodePromoSelected;
  final int? selectedPromoId;
  final bool isDisabled;
  final bool isCodePromoDisabled;

  const ApplicablePromoCard({
    super.key,
    required this.tripId,
    this.date,
    required this.participantCount,
    this.tripDateId,
    this.onPromoSelected,
    this.onCodePromoSelected,
    this.selectedPromoId, 
    required this.isDisabled,
    this.isCodePromoDisabled = false,
  });

  @override
  State<ApplicablePromoCard> createState() => _ApplicablePromoCardState();
}

class _ApplicablePromoCardState extends State<ApplicablePromoCard> {
  List<Map<String, dynamic>> _promos = [];
  Map<String, dynamic>? _selectedCodePromo;
  bool _isLoading = true;
  bool _showAllPromos = false;
  int? _selectedPromoId;
  int? _userId;
  // ignore: unused_field
  int _voucherDiscount = 0;
  // ignore: unused_field
  DiscountType _voucherDiscountType = DiscountType.fixed;

  @override
  void initState() {
    super.initState();
    _selectedPromoId = widget.selectedPromoId;
    _loadUserId();
    _fetchApplicablePromos();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    setState(() {
      _userId = userId;
    });
  }

  @override
  void didUpdateWidget(covariant ApplicablePromoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPromoId != widget.selectedPromoId) {
      setState(() {
        _selectedPromoId = widget.selectedPromoId;
      });
    }
  }

  Future<void> _fetchApplicablePromos() async {
    if (widget.date == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      setState(() => _isLoading = true);

      final params = {
        'tripId': widget.tripId.toString(),
        'date': widget.date!,
        'participantCount': widget.participantCount.toString(),
      };

      final queryString = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      final response = await ApiService.get('/promos/applicable?$queryString');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final promos = data['promos'] as List<dynamic>?;

        if (promos != null) {
          setState(() {
            _promos = promos
                .map((p) => Map<String, dynamic>.from(p))
                .toList();
          });
        }
      } else {
        debugPrint('Failed to fetch promos: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching applicable promos: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<Map<String, dynamic>?> _applyPromo(int promoId) async {
    try {
      if (_userId == null) {
        debugPrint('userId is null, cannot apply promo');
        return null;
      }
 
      if (widget.tripDateId == null) {
        debugPrint('tripDateId is null, cannot apply promo');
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

  void _selectPromo(Map<String, dynamic>? promo) {
    setState(() {
      if (promo == null) {
        _selectedPromoId = null;
      } else {
        _selectedPromoId = promo['id'];
      }
    });

    widget.onPromoSelected?.call(promo);
  }

  bool get _selectedIsApplicable {
    final selectedId = _selectedPromoId;
    if (selectedId == null) return false;
    return _promos.any((p) => p['id'] == selectedId);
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

  Widget _buildPromoItem(Map<String, dynamic> promo) {
    // Check if this is the selected promo (either from list or from code)
    final isSelected = _selectedPromoId == promo['id'];
    final isCodePromo = _selectedCodePromo != null && _selectedCodePromo!['id'] == promo['id'];
    final isSelectedAny = isSelected || isCodePromo;

    final name = promo['name'] ?? '';
    final imageUrl = promo['image'];
    final discount = (promo['discountValue'] as num?)?.toInt() ?? 0;
    final discountMode = promo['discountMode']?.toString();

    //* Check if any promo is selected (to gray out others)
    final bool hasSelection = _selectedPromoId != null || _selectedCodePromo != null;
    final bool shouldGrayOut = hasSelection && !isSelected;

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

    return Opacity(
      opacity: shouldGrayOut ? 0.4 : 1.0,
      child: GestureDetector(
        onTap: shouldGrayOut ? null : () {
          _showPromoDetailModal(promo);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected 
                  ? Colors.green 
                  : (shouldGrayOut ? Colors.grey.shade300 : Colors.grey.shade300),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  //* Promo Image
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
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.green : Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Discount Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Colors.green.shade50 
                                : (shouldGrayOut ? Colors.grey.shade100 : Colors.green.shade50),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected 
                                  ? Colors.green 
                                  : (shouldGrayOut ? Colors.grey.shade300 : Colors.green.shade200),
                            ),
                          ),
                          child: Text(
                            discountText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected 
                                  ? Colors.green.shade700 
                                  : (shouldGrayOut ? Colors.grey.shade600 : Colors.green.shade700),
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
                ],
              ),
              
              //* Close button for selected card (top right)
              if (isSelectedAny)
                Positioned(
                  top: 2,
                  right: 2,
                  child: GestureDetector(
                    onTap: () {
                      if (isCodePromo) {
                        // Clear code promo
                        setState(() => _selectedCodePromo = null);
                        widget.onCodePromoSelected?.call(null);
                      } else {
                        // Clear list promo
                        _selectPromo(null);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPromoDetailModal(Map<String, dynamic> promo) {
    final bool isSelected = _selectedPromoId == promo['id'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85, // Max 85% of screen height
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

                    //* Promo Info Box (Cashback up to 10%)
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

            //* Fixed Bottom Section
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
                          Navigator.pop(modalContext);

                          if (isSelected) {
                            _selectPromo(null); // cancel
                            return;
                          }

                          final result = await _applyPromo(promo['id']);
                          
                          if (result != null) {
                            if (result['error'] == true) {
                              // Show dynamic error message from backend
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result['message'] ?? 'Gagal menerapkan promo'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                            } else {
                              // Show success message from backend
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result['message'] ?? 'Promo berhasil diterapkan'),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                              
                              // Parse discountValue properly (backend returns String)
                              final updatedPromo = Map<String, dynamic>.from(promo);
                              
                              if (result['discountMode'] != null) {
                                updatedPromo['discountMode'] = result['discountMode'];
                              }
                              
                              // Handle discountValue as String from backend
                              final discountValueRaw = result['discountValue'];
                              if (discountValueRaw != null) {
                                if (discountValueRaw is String) {
                                  final parsed = int.tryParse(discountValueRaw);
                                  if (parsed != null && parsed > 0) {
                                    updatedPromo['discountValue'] = parsed;
                                  }
                                } else if (discountValueRaw is num && discountValueRaw > 0) {
                                  updatedPromo['discountValue'] = discountValueRaw.toInt();
                                }
                              }
                              
                              if (result['rewardType'] != null) {
                                updatedPromo['rewardType'] = result['rewardType'];
                              }
                              
                              _selectPromo(updatedPromo); // claim
                            }
                          } else {
                            // Null result - likely missing userId or tripDateId
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Tidak dapat menerapkan promo. Silakan coba lagi.'),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                duration: Duration(seconds: 4),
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
                        child: Text(
                          isSelected ? 'Batal Klaim' : 'Klaim',
                          style: const TextStyle(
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

  //* Helper function to format period dates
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

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.isDisabled,
      child: Opacity(
        opacity: widget.isDisabled ? 0.5 : 1.0,
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Image.asset("assets/icons/icon_promo.png", height: 30),
            const SizedBox(width: 12),
            const Text(
              'Promo Tersedia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      );
    }

    final promosToDisplay = _promos.where((promo) {
      // If there's a selected code promo, exclude it from the list
      if (_selectedCodePromo != null) {
        return promo['id'] != _selectedCodePromo!['id'];
      }
      return true;
    }).toList();

    //* Determine which promos to show
    final promosToShow = _showAllPromos 
        ? promosToDisplay 
        : promosToDisplay.take(2).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Header
          Row(
            children: [
              Image.asset("assets/icons/icon_promo.png", height: 30),
              const SizedBox(width: 12),
              const Text(
                'Promo Tersedia',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (_selectedCodePromo != null) ...[
            _buildPromoItem(_selectedCodePromo!),
          ],

          //* Promo List
          if (_promos.isEmpty && _selectedCodePromo == null)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.percent,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada promo tersedia',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: promosToShow.map((promo) => _buildPromoItem(promo)).toList(),
            ),

          //* Cancel Selected Applicable Promo
          if (_selectedIsApplicable || _selectedCodePromo != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  // Clear both types of selection
                  if (_selectedCodePromo != null) {
                    setState(() => _selectedCodePromo = null);
                    widget.onCodePromoSelected?.call(null);
                  } else {
                    _selectPromo(null);
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: BorderSide(color: Colors.red.shade200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Batalkan Promo',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],

          //* Cek Promo Lainnya Button
          if (_promos.isNotEmpty || _promos.isEmpty) ...[
            const SizedBox(height: 8),
            IgnorePointer(
              ignoring: widget.isCodePromoDisabled,
              child: Opacity(
                opacity: widget.isCodePromoDisabled ? 0.5 : 1.0,
                child: InkWell(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PromoPage(
                          showAppBar: true,
                          tripId: widget.tripId,
                          date: widget.date,
                          participantCount: widget.participantCount,
                          tripDateId: widget.tripDateId,
                        ),
                      ),
                    );
                    
                    //* Handle result from PromoPage (code promo)
                    if (result != null && result is Map<String, dynamic>) {
                      // Store the selected code promo
                      setState(() {
                        _selectedCodePromo = result;
                        _selectedPromoId = result['id'] as int?;
                      });
                      
                      // Notify parent
                      widget.onCodePromoSelected?.call(result);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Stack(
                        children: [
                          // Background Image
                          Positioned.fill(
                            child: Image.asset(
                              'assets/bg_btn_promo.webp',
                              fit: BoxFit.cover,
                            ),
                          ),
                          // Content
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text(
                                    'Cek Promo Lainnya',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}