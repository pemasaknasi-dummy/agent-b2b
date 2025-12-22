import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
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
    "Budaya": "assets/icon_budaya.png",
    "Umum": "assets/icon_umum.png",
    "Petualangan": "assets/icon_petualangan.png",
    "Alam": "assets/icon_alam.png",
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
          return {
            "name": name,
            "image": categoryImages[name] ?? "",
          };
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

  Widget _buildCategory(dynamic image, String label) {
    Widget child;
    
    if (image is String && image.isNotEmpty) {
      child = Image.asset(
        image,
        width: 70,
        height: 70,
        fit: BoxFit.contain,
      );
    } else if (image is IconData) {
      child = Icon(image, size: 28, color: Colors.teal);
    } else {
      child = const Icon(Icons.help_outline, size: 58, color: Colors.black);
    }

    return Column(
      children: [
        child,
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
          SizedBox(
            height: 100,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: EdgeInsets.only(right: 20),
                child: Row(
                  children: categories.map((cat) {
                    final image = (cat["image"] as String?) ?? "";
                    final label = (cat["name"] as String?) ?? "Unknown";

                    return Padding(
                      padding: const EdgeInsets.only(left: 28),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SearchResults(categoryName: label),
                            ),
                          );
                        },
                        child: _buildCategory(image, label),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
