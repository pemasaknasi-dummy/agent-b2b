import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/pages/feedback.dart';
import 'package:travel_buddies_apps/widgets/private_trip_section.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/category_cards.dart';
import 'package:travel_buddies_apps/widgets/header.dart';
import 'package:travel_buddies_apps/widgets/login_prompt_card.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/widgets/top_trips_section.dart';
import 'package:travel_buddies_apps/widgets/travel_cards.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final int _selectedIndex = 0;
  int? _userId;
  String? token;
  bool isLoading = true;

  final String? baseUrl = dotenv.env['API_BASE_URL'];

  late final List<Widget> pages;

  List<dynamic> _pendingFeedbacks = [];

  Future<void> _fetchData() async {
    await ApiService.get("/categories");

    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt("userId");
    token = prefs.getString("auth_token");

    if (_userId == null) {
      setState(() {
        isLoading = false; //* stop loading if no userId
      });
      return;
    }

    final pending = await ApiService.getPendingFeedbacks();

    setState(() {
      _pendingFeedbacks = pending;
    });

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
    AnalyticsService.logViewHomepage();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CustomScrollView(
        slivers: [
          //* Sticky Search Bar
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: true,
            floating: false,
            backgroundColor: const Color(0xff25A6DD),
            elevation: 0,
            toolbarHeight: 70,
            title: Padding(
              padding: const EdgeInsets.all(5),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, "searchResults"),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.search, size: 30, color: Color(0xff828282)),
                      SizedBox(width: 10),
                      Text(
                        "Temukan tempat liburanmu",
                        style: TextStyle(
                          color: Color(0xff828282),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          //* Banner
          SliverToBoxAdapter(
            child: FutureBuilder(
              future: ApiService.get("/banners"),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const BannerSkeleton();
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: Koneksi bermasalah"));
                } else if (!snapshot.hasData ||
                    snapshot.data!.statusCode != 200) {
                  return const Center(child: Text("No slides available"));
                }

                final response = snapshot.data!;
                final data = json.decode(response.body);
                final items = data["items"] as List<dynamic>;
                final slides = items
                    .map((item) => item["imageUrl"].toString())
                    .toList();

                if (slides.isEmpty) {
                  return const Center(child: Text("No slides available"));
                }

                return HeaderSlider(images: slides);
              },
            ),
          ),

          //* Login/Register card
          if (_userId == null || (token?.isEmpty ?? true))
            SliverToBoxAdapter(
              child: isLoading
                  ? const SkeletonBox(width: double.infinity, height: 100)
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: LoginPromptCard(
                        onLoginTap: () {
                          Navigator.pushNamed(context, "login");
                        },
                      ),
                    ),
            ),

          //* Feedback
          if (_userId != null && _pendingFeedbacks.isNotEmpty)
            SliverToBoxAdapter(
              child: isLoading
                  ? const SkeletonBox(width: double.infinity, height: 120)
                  : _FeedbackBanner(
                      booking: _pendingFeedbacks.first,
                      onSubmitted: _fetchData,
                    ),
            ),

          //* Categories
          SliverToBoxAdapter(
            child: isLoading ? const CategoryCardsSkeleton() : CategoryCards(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          //* Trip Pilihan Minggu Ini
          SliverToBoxAdapter(
            child: isLoading
                ? const TravelCardsSkeleton()
                : const TopTripsSection(),
          ),

          //* Travel Cards
          SliverToBoxAdapter(
            child: isLoading
                ? const TravelCardsSkeleton()
                : TravelCards(
                    title: "Trip Rekomendasi Terbaru",
                    filterSection: "recommended",
                  ),
          ),
          SliverToBoxAdapter(
            child: isLoading
                ? const TravelCardsSkeleton()
                : TravelCards(
                    title: "Perjalanan Terpopuler",
                    filterSection: "popular",
                  ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          //* Family & Community Gateaway Section
          SliverToBoxAdapter(
            child: isLoading
                ? const BannerSkeleton()
                : const PrivateTripSection(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),

      //* Other pages
      const Center(child: Text("Trip Page")),
      const Center(child: Text("Promo Page")),
      const Center(child: Text("Profile Page")),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: pages[_selectedIndex],

      floatingActionButton: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final uri = Uri.parse("whatsapp://send?phone=6281382471642");

          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            //* fallback to wa.me if app not installed
            final fallbackUri = Uri.parse("https://wa.me/6281382471642");
            await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF25D366),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                "assets/icons/icon_whatsapp.webp",
                width: 35,
                height: 35,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 5),
              const Text(
                "Chat Admin",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  final Map booking;
  final VoidCallback onSubmitted;

  const _FeedbackBanner({required this.booking, required this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> trip = booking["trip"];
    final title = trip["title"]?.toString() ?? "";
    final tripType = trip["type"]?.toString() ?? "";
    final bookingId = booking["bookingId"];
    final date = DateTime.parse(booking["tripDate"]["date"]);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: const DecorationImage(
          image: AssetImage("assets/bg_feedback.webp"),
          fit: BoxFit.cover,
        ),
      ),
      child: Row(
        children: [
          /// LEFT CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Ceritakan Pengalamanmu",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                const Text(
                  "Bagikan feedback perjalananmu dan dapatkan dokumentasi foto liburan spesial dari Travelbuddies.",
                  style: TextStyle(fontSize: 11),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff1E88E5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FeedBack(
                            trip: trip,
                            bookingId: bookingId,
                            tripTitle: title,
                            tripType: tripType,
                            date: date,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Isi Feedback",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          /// RIGHT IMAGE
          Image.asset("assets/camera.webp", height: 80),
        ],
      ),
    );
  }
}
