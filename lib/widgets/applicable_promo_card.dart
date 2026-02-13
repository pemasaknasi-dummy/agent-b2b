import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/pages/promopage.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class ApplicablePromoCard extends StatefulWidget {
  final int tripId;
  final String? date;
  final int participantCount;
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
  bool _isLoading = true;
  List<Map<String, dynamic>> _promos = [];
  int? _selectedPromoId;
  // ignore: unused_field
  int _voucherDiscount = 0;
  // ignore: unused_field
  DiscountType _voucherDiscountType = DiscountType.fixed;

  @override
  void initState() {
    super.initState();
    _selectedPromoId = widget.selectedPromoId;
    _fetchApplicablePromos();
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
                .where((p) => p['rewardType'] == 'direct_discount')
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

  Widget _buildPromoItem(Map<String, dynamic> promo) {
    final isSelected = _selectedPromoId == promo['id'];
    final bool isApplicable = (promo['isApplicable'] ?? false) == true;
    final name = promo['name'] ?? '';
    final imageUrl = promo['image'];
    final discount = (promo['discountValue'] as num?)?.toInt() ?? 0;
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

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isApplicable ? Colors.white : Colors.grey.shade100,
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
            onPressed: (!isApplicable || isSelected)
                ? null
                : () => _selectPromo(promo),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFFE5E00),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              disabledForegroundColor: Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: Text(
              isSelected
                  ? 'Terpilih'
                  : isApplicable
                      ? 'Klaim'
                      : 'Tidak Berlaku',
              style: const TextStyle(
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
          ],
        ),
      ),
    );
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.discount,
                color: const Color(0XFFFE5E00),
                size: 24,
              ),
            ),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.discount,
                  color: const Color(0XFFFE5E00),
                  size: 20,
                ),
              ),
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

          const SizedBox(height: 10),

          //* Promo List
          if (_promos.isEmpty)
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
                      Icons.local_offer_outlined,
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
              children: _promos.map((promo) => _buildPromoItem(promo)).toList(),
            ),

          //* Cancel Selected Applicable Promo
          if (_selectedIsApplicable) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _selectPromo(null),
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
                        ),
                      ),
                    );
                    
                    //* Handle result from PromoPage (code promo)
                    if (result != null && result is Map<String, dynamic>) {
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