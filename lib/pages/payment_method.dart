import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class PaymentMethod extends StatefulWidget {
  const PaymentMethod({super.key});

  @override
  State<PaymentMethod> createState() => _PaymentMethodState();
}

class _PaymentMethodState extends State<PaymentMethod> {
  String? selectedMethod;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData(); //* simulate API or heavy data
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const  NavBar(title: "Pilih Metode Pembayaran"),
      body: _isLoading
          ? const SkeletonPaymentMethod()
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // QRIS
          sectionCard(
            title: "QRIS",
            subtitle: "Tinggal scan, Beres.",
            color: Colors.grey.shade200,
            children: [
              paymentOption(
                id: "QRIS",
                label: "QRIS",
                assetPath: "assets/qris.webp",
              ),
            ],
          ),
          const SizedBox(height: 16),

          // E-Wallet
          sectionCard(
            title: "E-Wallet",
            subtitle: "Pembayaran terhubung langsung dengan aplikasi e-wallet kamu",
            color: Colors.amber.shade50,
            children: [
              paymentOption(
                id: "SPY",
                label: "ShopeePay",
                assetPath: "assets/shopee_pay.webp",
              ),
              paymentOption(
                id: "GOPAY",
                label: "Gopay",
                assetPath: "assets/gopay.webp",
              ),
              paymentOption(
                id: "LINKAJA",
                label: "LinkAja",
                assetPath: "assets/link_aja.webp",
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Virtual Account
          sectionCard(
            title: "Transfer Virtual Account",
            subtitle: "Proses cepat, Verifikasi otomatis",
            color: Colors.blue.shade50,
            children: [
              paymentOption(
                id: "BCA",
                label: "BCA Virtual Account",
                assetPath: "assets/bca.webp",
              ),
              paymentOption(
                id: "BRI",
                label: "BRI Virtual Account",
                assetPath: "assets/bri.webp",
              ),
              paymentOption(
                id: "MANDIRI",
                label: "Mandiri Virtual Account",
                assetPath: "assets/mandiri.webp",
              ),
              paymentOption(
                id: "BNI",
                label: "BNI Virtual Account",
                assetPath: "assets/bni.webp",
              ),
              paymentOption(
                id: "PERMATA",
                label: "Permata Virtual Account",
                assetPath: "assets/permata.webp",
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Credit Card
          sectionCard(
            title: "Kartu Kredit (Bayar Cicilan)",
            subtitle: "Lunasi pembayaran secara berkala",
            color: Colors.deepPurple.shade50,
            children: [
              paymentOption(
                id: "DANAMON",
                label: "Bank Danamon",
                assetPath: "assets/danamon.webp",
              ),
              paymentOption(
                id: "MANDIRI_CC",
                label: "Bank Mandiri",
                assetPath: "assets/mandiri.webp",
              ),
              paymentOption(
                id: "BNI_CC",
                label: "Bank BNI",
                assetPath: "assets/bni.webp",
              ),
              paymentOption(
                id: "OCBC",
                label: "Bank OCBC",
                assetPath: "assets/ocbc.webp",
              ),
              paymentOption(
                id: "BRI_CC",
                label: "Bank BRI",
                assetPath: "assets/bri.webp",
              ),
              paymentOption(
                id: "DBS",
                label: "Bank DBS",
                assetPath: "assets/digibank.webp"
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Credit Without Card
          sectionCard(
            title: "Cicilan Tanpa Kartu",
            subtitle: "Liburan menyenangkan dengan cicilan",
            color: Colors.green.shade50,
            children: [
              paymentOption(
                id: "KREDIVO",
                label: "Kredivo",
                assetPath: "assets/kredivo.webp",
              ),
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
  Widget paymentOption({
    required String id,
    required String label,
    required String assetPath,
  }) {
    return InkWell(
      onTap: () => {
        setState(() => selectedMethod = id),
        Navigator.pop(context, {
          "id": id,
          "name": label,
          "icon": assetPath,
        }),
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
            Image.asset(assetPath, height: 20),
            const SizedBox(width: 12),
            if (label != null) Text(label),
            const Spacer(),
            Radio<String>(
              value: id,
              groupValue: selectedMethod,
              onChanged: (value) {
                setState(() => selectedMethod = value!);
                Navigator.pop(context, {
                  "id": value!,
                  "name": label,
                  "icon": assetPath,
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
