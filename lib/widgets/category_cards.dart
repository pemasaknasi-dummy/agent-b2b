import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class CategoryCards extends StatefulWidget {
  const CategoryCards({super.key});

  @override
  State<CategoryCards> createState() => _CategoryCardsState();
}

class _CategoryCardsState extends State<CategoryCards> {
  List<Map<String, dynamic>> categories = [];
  bool isLoading = true;

  // Map API category name → IconData
  final Map<String, IconData> categoryIcons = {
    "Pantai": Icons.beach_access,
    "Gunung": Icons.terrain,
    "Petualangan": Icons.explore,
    "Outdoor": Icons.outdoor_grill,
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
            "icon": categoryIcons[name] ?? Icons.category, // fallback icon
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
      debugPrint("Error fetching categories: $e");
      setState(() {
        isLoading = false;
      });
    }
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
        const SizedBox(height: 8),

        if (isLoading)
          const Center(child: CircularProgressIndicator())
        else if (categories.isEmpty)
          const Center(child: Text("No categories available"))
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: categories.map((cat) {
              return _buildCategory(cat["icon"], cat["name"]);
            }).toList(),
          ),
      ],
    );
  }
}
