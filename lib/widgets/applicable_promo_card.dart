import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/discount_type.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class ApplicablePromoCard extends StatefulWidget {
  final int tripId;
  final String? date;
  final int participantCount;
  final Function(Map<String, dynamic>? promo)? onPromoSelected;
  final int? selectedPromoId;

  const ApplicablePromoCard({
    super.key,
    required this.tripId,
    this.date,
    required this.participantCount,
    this.onPromoSelected,
    this.selectedPromoId,
  });

  @override
  State<ApplicablePromoCard> createState() => _ApplicablePromoCardState();
}

class _ApplicablePromoCardState extends State<ApplicablePromoCard> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _promos = [];
  int? _selectedPromoId;
  bool _isExpanded = true;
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
        final promos = data['applicablePromos'] as List<dynamic>?;

        if (promos != null) {
          setState(() {
            _promos = promos.map((p) => Map<String, dynamic>.from(p)).toList();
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

  Widget _buildPromoItem(Map<String, dynamic> promo, {bool isNoneOption = false}) {
    final isSelected = isNoneOption 
        ? _selectedPromoId == null 
        : _selectedPromoId == promo['id'];
    
    if (isNoneOption) {
      return InkWell(
        onTap: () => _selectPromo(null),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFFFF6B35) : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tanpa Promo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lanjutkan tanpa menggunakan promo',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  width: 23,
                  height: 23,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF6B35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final name = promo['name'] ?? '';
    final description = promo['description'] ?? '';
    final imageUrl = promo['image'];
    final discount = (promo['discountValue'] as num?)?.toInt() ?? 0;
    final discountMode = promo['discountMode']?.toString();

    _voucherDiscount = discount;
    _voucherDiscountType =
        discountMode == 'percentage'
            ? DiscountType.percentage
            : DiscountType.fixed;


    String discountText;
    if (discountMode == 'percentage') {
      discountText = "Diskon $discount%";
    } else {
      discountText = "Diskon ${Formatter.formatPrice(discount)}";
    }

    return InkWell(
      onTap: () => _selectPromo(promo),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF6B35) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                        size: 32,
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
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // Description (HTML)
                  if (description.isNotEmpty)
                    Html(
                      data: description,
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          fontSize: FontSize(13),
                          color: Colors.grey.shade600,
                        ),
                        "p": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                        ),
                      },
                    ),
                  
                  const SizedBox(height: 8),
                  
                  // Discount Amount
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      discountText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                  
                  // Lihat detail button
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _showPromoDetailModal(promo),
                    child: Row(
                      children: [
                        Text(
                          'Lihat detail',
                          style: TextStyle(
                            fontSize: 13,
                            color: const Color(0xFFFF6B35),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_drop_down,
                          color: const Color(0xFFFF6B35),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            //* Selection Indicator
            if (isSelected)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6B35),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 18,
                ),
              ),
          ],
        ),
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
                        borderRadius: BorderRadius.circular(12),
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
    if (_isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.local_offer, color: Color(0xFFFF6B35)),
                const SizedBox(width: 8),
                const Text(
                  'Promo Tersedia',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final totalPromos = _promos.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              children: [
                const Icon(Icons.local_offer, color: Color(0xFFFF6B35)),
                const SizedBox(width: 8),
                Text(
                  'Promo Tersedia ($totalPromos)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
          
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            
            // "Tanpa Promo" option
            _buildPromoItem({}, isNoneOption: true),
            
            const SizedBox(height: 12),
            
            // List of applicable promos
            if (_promos.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                      const SizedBox(height: 8),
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
              ...List.generate(_promos.length, (index) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < _promos.length - 1 ? 12 : 0,
                  ),
                  child: _buildPromoItem(_promos[index]),
                );
              }),
          ],
        ],
      ),
    );
  }
}