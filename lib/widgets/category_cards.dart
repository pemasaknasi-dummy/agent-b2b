import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:travel_buddies_apps/pages/private_trip.dart';
import 'package:travel_buddies_apps/pages/search_results.dart';

class CategoryCards extends StatefulWidget {
  const CategoryCards({super.key});

  @override
  State<CategoryCards> createState() => _CategoryCardsState();
}

class _CategoryCardsState extends State<CategoryCards> {
  List<Map<String, dynamic>> categories = [];
  bool isLoading = true;

  //* Map API category name → IconData
  final Map<String, String> categoryImages = {
    "Budaya": "assets/icons/icon_budaya.webp",
    "Umum": "assets/icons/icon_umum.webp",
    "Petualangan": "assets/icons/icon_petualangan.webp",
    "Alam": "assets/icons/icon_alam.webp",
  };

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    final apiUrl = dotenv.env['API_BASE_URL'] ?? "";
    try {
      final response = await http.get(Uri.parse("$apiUrl/categories"));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data["items"] as List<dynamic>;

        final fetchedCategories = items.map((item) {
          final name = item["name"].toString();
          return {"name": name, "image": categoryImages[name] ?? ""};
        }).toList();

        setState(() {
          categories = fetchedCategories;
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load categories");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allItems = [
      ...categories,
      {
        "name": "Private Trip",
        "image": "assets/icons/icon_private_trip.webp",
        "isAll": false,
      },
      {
        "name": "Semua Trip",
        "image": "assets/icons/icon_all_trip.webp",
        "isAll": true,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            "Kategori Trip",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        if (isLoading)
          const Center(child: CircularProgressIndicator())
        else if (categories.isEmpty)
          const Center(child: Text("No categories available"))
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 16,
              runSpacing: 20,
              children: allItems.map((item) {
                final label = item["name"] as String;
                final image = item["image"] as String? ?? "";
                final isAll = item["isAll"] == true;

                return GestureDetector(
                  onTap: () {
                    if (label == "Private Trip") {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivateTrip(),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SearchResults(categoryName: isAll ? null : label),
                        ),
                      );
                    }
                  },
                  child: SizedBox(
                    width:
                        (MediaQuery.of(context).size.width - 16 * 2 - 16 * 3) /
                        4,

                    // screen - padding - spacing / 4 items
                    child: Column(
                      children: [
                        Container(
                          height: 80,
                          width: 90,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: image.isNotEmpty
                                ? Image.asset(image, width: 80, height: 80)
                                : const Icon(
                                    Icons.grid_view,
                                    size: 32,
                                    color: Color(0xFF2F80ED),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
