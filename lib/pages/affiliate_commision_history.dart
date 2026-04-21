import 'package:flutter/material.dart';

enum WithdrawalStatus { diproses, berhasil, gagal }

class AffiliateCommissionHistory extends StatelessWidget {
  const AffiliateCommissionHistory({super.key});

  final List<Map<String, dynamic>> _history = const [
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.diproses},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.berhasil},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.gagal},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.berhasil},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.gagal},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.berhasil},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.gagal},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.berhasil},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.gagal},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.berhasil},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.gagal},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.berhasil},
    {'date': '02 Apr 2026', 'nominal': 'Rp 300.000', 'status': WithdrawalStatus.gagal},
  ];

  Color _statusColor(WithdrawalStatus status) {
    switch (status) {
      case WithdrawalStatus.berhasil:
        return Colors.green;
      case WithdrawalStatus.gagal:
        return Colors.red;
      case WithdrawalStatus.diproses:
        return Colors.black;
    }
  }

  String _statusLabel(WithdrawalStatus status) {
    switch (status) {
      case WithdrawalStatus.berhasil:
        return 'Berhasil';
      case WithdrawalStatus.gagal:
        return 'Gagal';
      case WithdrawalStatus.diproses:
        return 'Diproses';
    }
  }

  void _showWithdrawalDetail(BuildContext context, Map<String, dynamic> item) {
    final status = item['status'] as WithdrawalStatus;
    final isFailed = status == WithdrawalStatus.gagal;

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
                    child: const Icon(Icons.close, size: 22, color: Colors.black),
                  ),
                  Expanded(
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
                    _buildDetailRow("Tanggal Penarikan", item['date']),
                    _buildDetailRow("Nominal", item['nominal']),
                    if (!isFailed) ...[
                      _buildDetailRow("Biaya", "Rp 2.500"),
                      _buildDetailRow("Diterima", "Rp 797.500"),
                    ],
                    _buildDetailRow("Bank", "BCA"),
                    _buildDetailRow("Nomor Rekening", "289990000922"),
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
                          children: const [
                            Icon(Icons.warning_amber_rounded,
                                color: Colors.red, size: 22),
                            SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Rekening tidak valid",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  "Saldo telah dikembalikan ke akun Anda",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Riwayat Penarikan",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            //* Table Header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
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
              final item = entry.value;
              final isEven = index % 2 == 1;
              final status = item['status'] as WithdrawalStatus;

              return GestureDetector(
                onTap: () => _showWithdrawalDetail(context, item),
                child: Container(
                  color: isEven ? const Color(0xFFE8F1FB) : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          item['date'],
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          item['nominal'],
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