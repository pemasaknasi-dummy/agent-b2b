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
