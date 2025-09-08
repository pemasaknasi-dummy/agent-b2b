import 'package:flutter/material.dart';

class ItinerarySection extends StatelessWidget {
  const ItinerarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Hari - 1 & Hari - 2
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("Itinerary",
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),

          // Tabs
          const TabBar(
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: "Hari - 1"),
              Tab(text: "Hari - 2"),
            ],
          ),

          // Tab Content
          SizedBox(
            height: 280, // fixed height so TabBarView works
            child: TabBarView(
              children: [
                // Hari - 1 Timeline
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    TimelineItem(time: "08:00", description: "Tiba di Bandara Pattimura Ambon, lanjut penerbangan ke Banda Neira"),
                    TimelineItem(time: "11:00", description: "Check-in penginapan, istirahat sebentar"),
                    TimelineItem(time: "13:00", description: "Makan siang bersama"),
                    TimelineItem(time: "14:00", description: "City tour: Benteng Belgica, Istana Mini, Rumah pengasingan Bung Hatta"),
                  ],
                ),

                // Hari - 2 Timeline
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    TimelineItem(time: "07:00", description: "Sarapan pagi di penginapan"),
                    TimelineItem(time: "08:00", description: "Snorkeling di Lava Flow"),
                    TimelineItem(time: "11:00", description: "Explore Pulau Rhun"),
                    TimelineItem(time: "15:00", description: "Kembali ke penginapan, persiapan pulang"),
                  ],
                ),
              ],
            ),
          ),

          // Button
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade50,
                elevation: 0,
              ),
              onPressed: () {},
              child: const Text(
                "Detail itinerary",
                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class TimelineItem extends StatelessWidget {
  final String time;
  final String description;
  const TimelineItem({super.key, required this.time, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline line + dot
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 2,
              height: 50,
              color: Colors.grey.shade300,
            ),
          ],
        ),
        const SizedBox(width: 12),

        // Time + description
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(time,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        )
      ],
    );
  }
}
