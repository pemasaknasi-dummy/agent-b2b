import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class ItinerarySection extends StatelessWidget {
  final List<Itinerary> itineraries;

  const ItinerarySection({super.key, required this.itineraries});

  @override
  Widget build(BuildContext context) {
    if (itineraries.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text("Tidak ada itinerary tersedia."),
      );
    }

    return DefaultTabController(
      length: itineraries.length, //* Panjang hari
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25A6DD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.article_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  "Itinerary",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          //* Tabs
          Transform.translate(
            offset: const Offset(-30, 0),
            child: TabBar(
              isScrollable: true,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              padding: EdgeInsets.zero,
              indicatorColor: Colors.blue,
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
              tabs: List.generate(
                itineraries.length,
                (index) => Tab(text: "Hari - ${index + 1}"),
              ),
            ),
          ),

          //* Tab Content
          SizedBox(
            height: 280, //* fixed height so TabBarView works
            child: TabBarView(
              children: itineraries.map((itinerary) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: itinerary.activities.length,
                  itemBuilder: (context, index) {
                    final activity = itinerary.activities[index];
                    return TimelineItem(
                      time: activity.time,
                      description: activity.activity,
                      isLast: index == itinerary.activities.length - 1,
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineItem extends StatelessWidget {
  final String time;
  final String description;
  final bool isLast;

  const TimelineItem({
    super.key,
    required this.time,
    required this.description,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //* Timeline line + dot
        Column(
          children: [
            Container(
              width: 12,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(width: 2, height: 50, color: Colors.grey.shade300),
          ],
        ),

        const SizedBox(width: 12),

        //* Content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* Time + description
                Text(
                  time,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
