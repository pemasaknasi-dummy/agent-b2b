import 'package:flutter/material.dart';

class AffiliateHome extends StatefulWidget {
  const AffiliateHome({super.key});

  @override
  State<AffiliateHome> createState() => _AffiliateHomeState();
}

class _AffiliateHomeState extends State<AffiliateHome> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Travel Buddies Affiliate",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade300, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          children: [
            //* Hero Banner
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: Column(
                children: [
                  //* Image Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    child: Image.asset(
                      "assets/affiliate_banner.webp", height: 140,
                    ),
                  ),
                  const SizedBox(height: 12),

                  //* Title
                  const Text(
                    "Pendaftaran Sedang Diproses",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),

                  //* Subtitle
                  Text(
                    "Terima kasih sudah mendaftar sebagai Affiliate Travel Buddies. Saat ini tim kami sedang memverifikasi akunmu. Setelah disetujui, kamu dapat mulai membagikan trip dan menggunakan fitur Affiliate Program.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}