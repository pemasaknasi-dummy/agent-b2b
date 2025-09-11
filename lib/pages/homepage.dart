import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/header.dart';
import 'package:travel_buddies_apps/widgets/travel_cards.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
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
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text("Kategori Trip", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildCategory(Icons.beach_access, "Pantai"),
                  _buildCategory(Icons.terrain, "Gunung"),
                  _buildCategory(Icons.explore, "Petualangan"),
                  _buildCategory(Icons.outdoor_grill, "Outdoor"),
                ],
              ),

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
              
              TravelCards(title: "Private Trip Ekslusif"),
            ],
        ),
      ),
    );
  }

  Widget _buildCategory(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.orange.shade50,
          child: Icon(icon, color: Colors.orange, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
