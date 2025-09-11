import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/order_app_bar.dart';

class PaymentMethod extends StatefulWidget {
  const PaymentMethod({super.key});

  @override
  State<PaymentMethod> createState() => _PaymentMethodState();
}

class _PaymentMethodState extends State<PaymentMethod> {
  String? selectedMethod;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const  OrderAppBar(title: "Pilih Metode Pembayaran"),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // QRIS
          sectionCard(
            title: "QRIS",
            subtitle: "Tinggal scan, Beres.",
            color: Colors.grey.shade200,
            children: [
              paymentOption("QRIS", "assets/bca.png"),
            ],
          ),

          const SizedBox(height: 16),

          // E-Wallet
          sectionCard(
            title: "E-Wallet",
            subtitle: "Pembayaran terhubung langsung dengan aplikasi e-wallet kamu.",
            color: Colors.amber.shade50,
            children: [
              paymentOption("ShopeePay", "assets/bca.png"),
              paymentOption("Gopay", "assets/bca.png"),
              paymentOption("LinkAja", "assets/bca.png"),
            ],
          ),

          const SizedBox(height: 16),

          // Virtual Account
          sectionCard(
            title: "Transfer Virtual Account",
            subtitle: "Proses cepat, Verifikasi otomatis",
            color: Colors.blue.shade50,
            children: [
              paymentOption("BCA Virtual Account", "assets/bca.png"),
              paymentOption("BRI Virtual Account", "assets/bca.png"),
              paymentOption("Mandiri Virtual Account", "assets/bca.png"),
              paymentOption("BNI Virtual Account", "assets/bca.png"),
              paymentOption("Permata Virtual Account", "assets/bca.png"),
            ],
          ),
        ],
      ),
    );
  }

  // Section widget
  Widget sectionCard({required String title, required String subtitle, required Color color, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          ],
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  // Payment option widget
  Widget paymentOption(String id, String assetPath, {String? label}) {
    return InkWell(
      onTap: () => {
        setState(() => selectedMethod = id),
        Navigator.pop(context, id),
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selectedMethod == id ? Colors.blue : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Image.asset(assetPath, height: 30),
            const SizedBox(width: 12),
            if (label != null) Text(label),
            const Spacer(),
            Radio<String>(
              value: id,
              groupValue: selectedMethod,
              onChanged: (value) {
                setState(() => selectedMethod = value!);
                Navigator.pop(context, value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
