import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/screens/main_screen.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebView extends StatefulWidget {
  final String paymentUrl;

  const PaymentWebView({super.key, required this.paymentUrl});

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  bool isLoading = true;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
          onNavigationRequest: (request) {
            final url = request.url.toLowerCase();

            //* Detect Xendit success URLs
            if (url.contains("success") ||
                url.contains("completed") ||
                url.contains("paid")) {
              _showSuccessDialog();
              return NavigationDecision.prevent;
            }

            //* Block invalid schemes that crash WebView
            if (url.startsWith("intent://") ||
                url.startsWith("mailto:") ||
                url.startsWith("tel:")) {
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Pembayaran Berhasil!"),
        content: const Text("Terima kasih! Kami akan segera memproses pesananmu."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); //* Close dialog
              //* Close WebView and navigate to historyOrder
              Navigator.popUntil(context, (route) => route.isFirst);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const MainScreenWithTab(index: 1),
                ),
              );
            },
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  Future<bool> _onWillPop() async {
    return await _showExitDialog() ?? false;
  }

  Future<bool?> _showExitDialog() async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Keluar dari Halaman Pembayaran?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Pilih tindakan yang ingin Anda lakukan',
            style: TextStyle(fontSize: 14),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* Change Payment Method Button
                // ElevatedButton(
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: Colors.blue,
                //     foregroundColor: Colors.white,
                //     padding: const EdgeInsets.symmetric(vertical: 14),
                //     shape: RoundedRectangleBorder(
                //       borderRadius: BorderRadius.circular(8),
                //     ),
                //   ),
                //   onPressed: () {
                //     Navigator.of(context).pop(true); //* Close dialog
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder: (context) => PaymentMethod()
                //       ),
                //     ); //* Go back to Order Summary
                //   },
                //   child: const Text(
                //     'Ganti Metode Pembayaran',
                //     style: TextStyle(fontWeight: FontWeight.bold),
                //   ),
                // ),
                
                // const SizedBox(height: 8),

                //* View Trip History Button
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(true); //* Close dialog
                    //* Navigate to Trip History
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      "historyOrder",
                      (route) => false,
                    );
                  },
                  child: const Text(
                    'Lihat Riwayat Trip',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                
                const SizedBox(height: 8),

                //* Cancel Button
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(false); //* Close dialog, stay on payment page
                  },
                  child: const Text(
                    'Batal',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Pembayaran"),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black, size: 25),
            onPressed: () async {
              await _showExitDialog();
              //* Dialog handles navigation, no need to do anything here
            },
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (isLoading)
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}
