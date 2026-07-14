import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }
}

class BannerSkeleton extends StatelessWidget {
  const BannerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: double.infinity, height: 180, borderRadius: 12);
  }
}

class CategoryCardsSkeleton extends StatelessWidget {
  const CategoryCardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (context, index) =>
            const SkeletonBox(width: 80, height: 80, borderRadius: 10),
      ),
    );
  }
}

class TravelCardsSkeleton extends StatelessWidget {
  const TravelCardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 232,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) =>
            const SkeletonBox(width: 160, height: 200, borderRadius: 12),
      ),
    );
  }
}

class FormProfileSkeleton extends StatelessWidget {
  const FormProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SkeletonBox(width: 100, height: 20), //* Title
          SizedBox(height: 24),
          SkeletonBox(width: 100, height: 100, borderRadius: 50), //* Avatar
          SizedBox(height: 8),
          SkeletonBox(width: 80, height: 16), //* Edit Foto
          SizedBox(height: 24),
          SkeletonBox(width: double.infinity, height: 20), //* Personal Data
          SizedBox(height: 16),
          SkeletonBox(width: double.infinity, height: 50), //* Field 1
          SkeletonBox(width: double.infinity, height: 50), //* Field 2
          SkeletonBox(width: double.infinity, height: 50), //* Field 3
          SkeletonBox(width: double.infinity, height: 50), //* Field 4
          SkeletonBox(width: double.infinity, height: 50), //* Dropdown
          SizedBox(height: 24),
          SkeletonBox(width: double.infinity, height: 50), //* Save Button
          SizedBox(height: 22),
          SkeletonBox(width: 120, height: 20), //* Logout
        ],
      ),
    );
  }
}

class SkeletonDetailTrip extends StatelessWidget {
  const SkeletonDetailTrip({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SkeletonBox(width: double.infinity, height: 300), //* Banner
          SkeletonBox(width: double.infinity, height: 16), //* Title
          SkeletonBox(width: double.infinity, height: 56), //* Subtitle
          SkeletonBox(width: double.infinity, height: 16), //* Location
          SizedBox(height: 8),
          //* Description
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 200),
          //* Schedule
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 50),
          //* Quota
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 50),
          //* Facilities
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 200),
          //* Meeting Points
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 200),
          //* Itinerary
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 600),
          SkeletonBox(width: double.infinity, height: 100), //* BottomNav
        ],
      ),
    );
  }
}

class SkeletonDetailOrder extends StatelessWidget {
  const SkeletonDetailOrder({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SizedBox(height: 8),
          //* Detail Trip Card
          SkeletonBox(width: double.infinity, height: 150),
          //* Number of Orders
          SkeletonBox(width: double.infinity, height: 150),
          //* Order Detail
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 50),
          //* Participant Data
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 200),
          //* BottomNav
          SkeletonBox(width: double.infinity, height: 100),
        ],
      ),
    );
  }
}

class SkeletonOrderSummary extends StatelessWidget {
  const SkeletonOrderSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SizedBox(height: 8),
          //* Detail Trip Card
          SkeletonBox(width: double.infinity, height: 150),
          //* Order Details
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 120),
          //* List of Participants
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
          //* Payment Methods
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 120),
          //* Code Promo
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 120),
          //* Voucher
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
        ],
      ),
    );
  }
}

class SkeletonPaymentMethod extends StatelessWidget {
  const SkeletonPaymentMethod({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SizedBox(height: 8),
          //* QRIS
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
          //* E-Wallet
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          //* Transfer VA
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          //* Credit Cards
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          SkeletonBox(width: double.infinity, height: 100),
          //* Credit Cardless
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
        ],
      ),
    );
  }
}

class SkeletonTripPage extends StatelessWidget {
  const SkeletonTripPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SizedBox(height: 45),
          //* List Trip
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 150),
        ],
      ),
    );
  }
}

class SkeletonPromoPage extends StatelessWidget {
  const SkeletonPromoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          SizedBox(height: 45),
          //* Input Kode Promo
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
          SizedBox(height: 10),
          //* Promo Card
          SkeletonBox(width: double.infinity, height: 120),
        ],
      ),
    );
  }
}

class SkeletonFeedback extends StatelessWidget {
  const SkeletonFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          //* Feedback Announcement
          SkeletonBox(width: double.infinity, height: 400),
          //* Data Peserta
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 120),
          //* Jenis Trip
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 100),
          SizedBox(height: 5),
          SkeletonBox(width: double.infinity, height: 120),
          SkeletonBox(width: double.infinity, height: 120),
          SkeletonBox(width: double.infinity, height: 120),
          SkeletonBox(width: double.infinity, height: 120),
          //* Skor
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 150),
          //* Kritik dan Saran
          SkeletonBox(width: double.infinity, height: 20),
          SkeletonBox(width: double.infinity, height: 200),
          //* Button
          SkeletonBox(width: double.infinity, height: 50),
        ],
      ),
    );
  }
}

class SkeletonOrderSummaryBottomBar extends StatelessWidget {
  const SkeletonOrderSummaryBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: BottomAppBar(
        elevation: 8,
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 120,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              Container(
                width: 130,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}