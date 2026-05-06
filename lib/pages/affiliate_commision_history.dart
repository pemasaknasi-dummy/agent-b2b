import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class AffiliateCommissionHistory extends StatefulWidget {
  const AffiliateCommissionHistory({super.key});

  @override
  State<AffiliateCommissionHistory> createState() =>
      _AffiliateCommissionHistoryState();
}

class _AffiliateCommissionHistoryState
    extends State<AffiliateCommissionHistory> {
  bool _isLoading = true;
  List<dynamic> _history = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final response = await ApiService.get("/affiliate/withdrawals/history");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _history = data is List
                ? data
                : (data['items'] ?? data['data'] ?? []);
            _isLoading = false;
          });
        }
      } else {
        debugPrint(
          "Failed to fetch withdrawal history: ${response.statusCode}",
        );
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching withdrawal history: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  //* Format date from ISO string
  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  //* Map API status string to display label
  String _statusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return 'Berhasil';
      case 'rejected':
        return 'Gagal';
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Diproses';
      default:
        return status ?? '-';
    }
  }

  //* Map API status string to color
  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.black;
      case 'approved':
        return Colors.blue;
      default:
        return Colors.black87;
    }
  }

  bool _isFailed(String? status) {
    final s = status?.toLowerCase();
    return s == 'rejected';
  }

  void _showWithdrawalDetail(BuildContext context, Map<String, dynamic> item) {
    final status = item['status']?.toString() ?? '';
    final isFailed = _isFailed(status);
    final rejectionReason =
        item['rejectionReason']?.toString() ?? 'Rekening tidak valid';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      size: 22,
                      color: Colors.black,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      "Rincian Penarikan",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 22),
                ],
              ),
              const SizedBox(height: 20),

              //* Detail Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      "Tanggal Penarikan",
                      _formatDate(
                        item['createdAt']?.toString() ??
                            item['date']?.toString(),
                      ),
                    ),
                    _buildDetailRow(
                      "Nominal",
                      Formatter.formatPriceWithDecimal(item['amount'] ?? 0),
                    ),
                    if (!isFailed && item['fee'] != null)
                      _buildDetailRow(
                        "Biaya",
                        Formatter.formatPriceWithDecimal(item['fee'] ?? 0),
                      ),
                    if (!isFailed && item['received'] != null)
                      _buildDetailRow(
                        "Diterima",
                        Formatter.formatPriceWithDecimal(item['received'] ?? 0),
                      ),
                    _buildDetailRow(
                      "Bank",
                      item['bankName']?.toString() ?? '-',
                    ),
                    _buildDetailRow(
                      "Nomor Rekening",
                      item['accountNumber']?.toString() ?? '-',
                    ),
                    _buildDetailRow(
                      "Status",
                      _statusLabel(status),
                      valueColor: _statusColor(status),
                      valueFontWeight: FontWeight.bold,
                    ),

                    //* Error Notice (only for Gagal)
                    if (isFailed) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.red,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rejectionReason,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    "Saldo telah dikembalikan ke akun Anda",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Riwayat Komisi",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade300, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1B75BC)),
              ),
            )
          : _history.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Belum ada riwayat penarikan",
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Riwayat Penarikan",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  //* Table Header
                  Container(
                    color: Colors.grey.shade50,
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            "Tanggal",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            "Nominal",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "Status",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  //* Table Rows
                  ..._history.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value is Map<String, dynamic>
                        ? entry.value as Map<String, dynamic>
                        : <String, dynamic>{};
                    final isEven = index % 2 == 1;
                    final status = item['status']?.toString() ?? '';

                    return GestureDetector(
                      onTap: () => _showWithdrawalDetail(context, item),
                      child: Container(
                        color: isEven ? const Color(0xFFE8F1FB) : Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                _formatDate(
                                  item['createdAt']?.toString() ??
                                      item['date']?.toString(),
                                ),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                Formatter.formatPriceWithDecimal(
                                  item['amount'] ?? 0,
                                ),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                _statusLabel(status),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _statusColor(status),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    FontWeight? valueFontWeight,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: valueFontWeight ?? FontWeight.bold,
              color: valueColor ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
