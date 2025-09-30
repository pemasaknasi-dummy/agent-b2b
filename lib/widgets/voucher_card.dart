import 'package:flutter/material.dart';

class VoucherCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool isClaimed; //* status klaim awal

  const VoucherCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.isClaimed = false,
  });

  @override
  State<VoucherCard> createState() => _VoucherCardState();
}

class _VoucherCardState extends State<VoucherCard> {
  late bool _claimed;

  @override
  void initState() {
    super.initState();
    _claimed = widget.isClaimed;
  }

  void _claimVoucher() {
    setState(() {
      _claimed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        image: const DecorationImage(
          image: AssetImage("assets/card_promo.webp"),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          //* Konten card (akan di-ignore saat claimed)
          IgnorePointer(
            ignoring: _claimed,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  //* Left text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(widget.subtitle),
                        const SizedBox(height: 4),
                        const Text(
                          "Syarat dan ketentuan",
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),

                  //* Button Klaim
                  ElevatedButton(
                    onPressed: _claimed ? null : _claimVoucher,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      backgroundColor:
                          _claimed ? Colors.grey.shade300 : Colors.amber,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(_claimed ? "Terklaim" : "Klaim"),
                  ),
                ],
              ),
            ),
          ),

          //* Overlay abu-abu transparan kalau claimed
          if (_claimed)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade300.withOpacity(0.6),
              ),
            ),
        ],
      ),
    );
  }
}
