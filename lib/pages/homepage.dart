import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/category_cards.dart';
import 'package:travel_buddies_apps/widgets/family_community.dart';
import 'package:travel_buddies_apps/widgets/header.dart';
import 'package:travel_buddies_apps/widgets/login_prompt_card.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/widgets/travel_cards.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  int? _userId;
  String? token;
  bool isLoading = true;

  final String? baseUrl = dotenv.env['API_BASE_URL'];

  late final List<Widget> pages;

  Future<void> _fetchData() async {
    await ApiService.get("/categories");
    
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt("userId");

    // TODO: for debugging get Token
    token = prefs.getString("auth_token");

    if (_userId == null) {
      setState(() {
        isLoading = false; //* stop loading if no userId
      });
      return;
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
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
                        style: TextStyle(color: Color(0xff828282), fontSize: 16),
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
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.statusCode != 200) {
                  return const Center(child: Text("No slides available"));
                }
                
                final response = snapshot.data!;
                final data = json.decode(response.body);
                final items = data["items"] as List<dynamic>;
                final slides = items.map((item) => item["imageUrl"].toString()).toList();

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
            child: isLoading ? const SkeletonBox(width: 100, height: 50) : Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: LoginPromptCard(
                onLoginTap: () {
                  Navigator.pushNamed(context, "login");
                },
              ),
            )
          ),

          //* Feedback
          // SliverToBoxAdapter(
          //   child: isLoading ? const SkeletonBox(width: 100, height: 50) : Container(
          //     margin: const EdgeInsets.all(16),
          //     padding: const EdgeInsets.all(10),
          //     decoration: BoxDecoration(
          //       borderRadius: BorderRadius.circular(8),
          //       image: const DecorationImage(
          //         image: AssetImage("assets/bg_feedback.webp"),
          //         fit: BoxFit.cover,
          //       ),
          //     ),
          //     child: Row(
          //       crossAxisAlignment: CrossAxisAlignment.center,
          //       children: [
          //         SizedBox(
          //           width: 230,
          //           child: Column(
          //             crossAxisAlignment: CrossAxisAlignment.start,
          //             children: [
          //               const Text(
          //                 "Ceritakan Pengalamanmu",
          //                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          //               ),
          //               const Text(
          //                 "Bagikan feedback perjalananmu dan dapatkan dokumentasi foto liburan spesial dari Travelbuddies.",
          //                 style: TextStyle(fontSize: 10),
          //               ),
          //               const SizedBox(height: 8),
          //               ElevatedButton(
          //                 style: ElevatedButton.styleFrom(
          //                   backgroundColor: Colors.blue,
          //                   foregroundColor: Colors.white,
          //                   shape: RoundedRectangleBorder(
          //                     borderRadius: BorderRadius.circular(8),
          //                   ),
          //                   padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          //                 ),
          //                 onPressed: () => Navigator.pushNamed(context, "feedback"),
          //                 child: const Text(
          //                   "Isi Feedback",
          //                   style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          //                 ),
          //               )
          //             ],
          //           ),
          //         ),
          //         const SizedBox(width: 5),
          //         Image.asset("assets/camera.webp"),
          //       ],
          //     ),
          //   ),
          // ),

          //* Categories
          SliverToBoxAdapter(child: isLoading ? const CategoryCardsSkeleton() : CategoryCards()),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          //* Travel Cards
          SliverToBoxAdapter(
            child: isLoading ? const TravelCardsSkeleton() : TravelCards(title: "Perjalanan Terpopuler", filterSection: "popular"),
          ),
          SliverToBoxAdapter(
            child: isLoading ? const TravelCardsSkeleton() : TravelCards(
              title: "Trip Rekomendasi Terbaru",
              filterSection: "recommended",
              backgroundGradient: const LinearGradient(
                colors: [Color(0xff00578D), Color(0xff0096F3)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              textColor: Colors.white,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          //* Family & Community Gateaway Section
          SliverToBoxAdapter(
            child: isLoading ? const BannerSkeleton() : FamilyCommunity(),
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
                "assets/icon_whatsapp.webp",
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
