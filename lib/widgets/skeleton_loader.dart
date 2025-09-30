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

class HeaderSliderSkeleton extends StatelessWidget {
  const HeaderSliderSkeleton({super.key});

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
      height: 100,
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
      height: 220,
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
          SkeletonBox(width: 100, height: 20), // Title
          SizedBox(height: 24),
          SkeletonBox(width: 100, height: 100, borderRadius: 50), // Avatar
          SizedBox(height: 8),
          SkeletonBox(width: 80, height: 16), // Edit Foto
          SizedBox(height: 24),
          SkeletonBox(width: double.infinity, height: 20), // Personal Data
          SizedBox(height: 16),
          SkeletonBox(width: double.infinity, height: 50), // Field 1
          SkeletonBox(width: double.infinity, height: 50), // Field 2
          SkeletonBox(width: double.infinity, height: 50), // Field 3
          SkeletonBox(width: double.infinity, height: 50), // Field 4
          SkeletonBox(width: double.infinity, height: 50), // Dropdown
          SizedBox(height: 24),
          SkeletonBox(width: double.infinity, height: 50), // Save Button
          SizedBox(height: 22),
          SkeletonBox(width: 120, height: 20), // Logout
        ],
      ),
    );
  }
}

