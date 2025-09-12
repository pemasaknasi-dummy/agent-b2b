import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:travel_buddies_apps/widgets/category_cards.dart';
import 'package:travel_buddies_apps/widgets/header.dart';
import 'package:travel_buddies_apps/widgets/home_bottom_nav_bar.dart';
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
      SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Color(0xff25A6DD),
                ),
                child: Column(
                  children: [

                    // Search Bar
                    GestureDetector(
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20, top: 50, right: 20, bottom: 20),
                        child: TextField(
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) {
                            FocusScope.of(context).unfocus();
                            // TODO: implement search logic with "value"
                          },
                          decoration: InputDecoration(
                            hintText: "Temukan tempat liburanmu",
                            prefixIcon: Icon(
                              Icons.search,
                              size: 35,
                              color: Color(0xff828282),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Banner
                    HeaderSlider(),
                  ],
                ),
              ),

              // Categories
              CategoryCards(),

              const SizedBox(height: 16),

              TravelCards(title: "Perjalanan Terpopuler"),

              TravelCards(
                title: "Trip Rekomendasi Terbaru",
                backgroundGradient: LinearGradient(
                  colors: [Color(0xff00578D), Color(0xff0096F3)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                textColor: Colors.white,
              ),

              const SizedBox(height: 16),

              TravelCards(title: "Private Trip Ekslusif"),
            ],
        ),
      ),

      //* Other pages
      Center(child: Text("Trip Page")),
      Center(child: Text("Promo Page")),
      Center(child: Text("Profile Page")),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_selectedIndex],
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
