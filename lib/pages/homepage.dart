import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:travel_buddies_apps/widgets/category_cards.dart';
import 'package:travel_buddies_apps/widgets/header.dart';
import 'package:travel_buddies_apps/widgets/travel_cards.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final String? baseUrl = dotenv.env['API_BASE_URL'];

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      CustomScrollView(
        slivers: [
          //* Sticky Search Bar
          SliverAppBar(
            pinned: true,
            floating: false,
            backgroundColor: const Color(0xff25A6DD),
            elevation: 0,
            expandedHeight: 70,
            flexibleSpace: FlexibleSpaceBar(
              background: Column(
                children: [
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, top: 50, right: 20, bottom: 20),
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, "feedback"),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.search, size: 25, color: Color(0xff828282)),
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
                ],
              ),
            ),
          ),

          //* Banner
          SliverToBoxAdapter(
            child: HeaderSlider(),
          ),

          //* Feedback
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: const DecorationImage(
                  image: AssetImage("assets/bg_feedback.webp"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Ceritakan Pengalamanmu",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Text(
                          "Bagikan feedback perjalananmu dan dapatkan dokumentasi foto liburan spesial dari Travelbuddies.",
                          style: TextStyle(fontSize: 10),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                          ),
                          onPressed: () => Navigator.pushNamed(context, "feedback"),
                          child: const Text(
                            "Isi Feedback",
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Image.asset("assets/camera.webp"),
                ],
              ),
            ),
          ),

          //* Categories
          SliverToBoxAdapter(child: CategoryCards()),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          //* Travel Cards
          SliverToBoxAdapter(child: TravelCards(title: "Perjalanan Terpopuler")),
          SliverToBoxAdapter(
            child: TravelCards(
              title: "Trip Rekomendasi Terbaru",
              backgroundGradient: const LinearGradient(
                colors: [Color(0xff00578D), Color(0xff0096F3)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              textColor: Colors.white,
            ),
          ),
          SliverToBoxAdapter(child: TravelCards(title: "Private Trip Ekslusif")),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),

      //* Other pages
      const Center(child: Text("Trip Page")),
      const Center(child: Text("Promo Page")),
      const Center(child: Text("Profile Page")),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_selectedIndex],
    );
  }
}
