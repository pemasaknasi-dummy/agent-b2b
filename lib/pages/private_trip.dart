import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/helpers/responsive_helper.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PrivateTrip extends StatefulWidget {
  const PrivateTrip({super.key});

  @override
  State<PrivateTrip> createState() => _PrivateTripState();
}

class _PrivateTripState extends State<PrivateTrip> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.logViewPrivateTrip();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(),
          const SizedBox(height: 12),
          _buildHeroImage(),
          const SizedBox(height: 16),
          const Text(
            "Cocok Untuk :",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          _buildCategoryGrid(context),
          const SizedBox(height: 20),
          _buildGradientButton(context),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: const TextSpan(
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        children: [
          TextSpan(
            text: "Private Trip untuk setiap\n",
            style: TextStyle(color: Colors.black),
          ),
          TextSpan(
            text: "Momen Spesial",
            style: TextStyle(color: Color(0xFF18A0FB)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          children: [
            Image.asset(
              "assets/banner_private.webp",
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            //* Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
            ),

            //* Text content
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: const Text(
                "Program perjalanan eksklusif yang dirancang khusus sesuai "
                "kebutuhan Anda, mulai dari keluarga, perusahaan, hingga komunitas. "
                "Lebih fleksibel, lebih personal, dan bebas menentukan destinasi, "
                "itinerary, serta pengalaman yang diinginkan.",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: ResponsiveHelper.getCrossAxisCount(context),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: ResponsiveHelper.getSpacing(context),
      mainAxisSpacing: ResponsiveHelper.getSpacing(context),
      childAspectRatio: ResponsiveHelper.getChildAspectRatioPrivate(context),
      children: const [
        _CategoryItem(
          icon: Icons.business,
          label: "Company\nGathering/Outing",
          color: Color(0xFF2F80ED),
        ),
        _CategoryItem(
          icon: Icons.group,
          label: "Family Trip",
          color: Color(0xFF27AE60),
        ),
        _CategoryItem(
          icon: Icons.favorite,
          label: "Wedding/\nHoneymoon",
          color: Color(0xFFEB2F96),
        ),
        _CategoryItem(
          icon: Icons.flight,
          label: "Komunitas/\nGroup",
          color: Color(0xFF9B51E0),
        ),
      ],
    );
  }

  Widget _buildGradientButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const _InAppWebViewPage(
              title: "Private Trip",
              url: "https://travelbuddies.co.id/private-trip",
            ),
          ),
        );
      },
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF00C6FF),
              Color(0xFF0072FF),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              "Rencanakan Trip Sekarang",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _CategoryItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InAppWebViewPage extends StatefulWidget {
  final String title;
  final String url;

  const _InAppWebViewPage({
    required this.title,
    required this.url,
  });

  @override
  State<_InAppWebViewPage> createState() => _InAppWebViewPageState();
}

class _InAppWebViewPageState extends State<_InAppWebViewPage> {
  bool _isLoading = true;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}