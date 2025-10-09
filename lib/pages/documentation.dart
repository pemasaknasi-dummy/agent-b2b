import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/nav_bar_xicon.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

class Documentation extends StatefulWidget {
  const Documentation({super.key});

  @override
  State<Documentation> createState() => _DocumentationState();
}

class _DocumentationState extends State<Documentation> {
  bool _isLoading = true;

  final List<Map<String, String>> documentationLinks = [
    {
      "title": "Dokumentasi 1",
      "url": "https://drive.google.com/drive/folders/1Mjkasd234asd",
    },
    {
      "title": "Dokumentasi 2",
      "url": "https://drive.google.com/drive/folders/1Masdkjh3234j",
    },
    {
      "title": "Dokumentasi 3",
      "url": "https://drive.google.com/drive/folders/1Masdkjh3234j",
    },
    {
      "title": "Dokumentasi 4",
      "url": "https://drive.google.com/drive/folders/1Masdkjh3234j",
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData(); //* simulate API or heavy data
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: NavBarXIcon(title: "Feedback"),
      body: _isLoading
          ? const SkeletonFeedback()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            //* Header Message
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Yuk intip keseruan liburanmu kemarin! 📸", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
                  SizedBox(height: 15),
                  Text("Link dokumentasi foto liburanmu bisa kamu buka lewat tombol di bawah, atau langsung klik link yang ada di bawah ini."),
                ],
              ),
            ),

            //* Documentation links
            for (var item in documentationLinks) ...[
              Text(
                item["title"]!,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item["url"]!,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 50,
                    width: 50,
                    child: ElevatedButton(
                      onPressed: () => _launchURL(item["url"]!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.arrow_forward,
                          color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}