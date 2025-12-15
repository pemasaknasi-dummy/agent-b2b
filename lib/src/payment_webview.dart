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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pembayaran"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black, size: 25),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context, 
              "historyOrder", 
              (route) => false,
            );
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(bottom: 40),
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (isLoading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
