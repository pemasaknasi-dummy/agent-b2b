import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class ItinerarySection extends StatelessWidget {
  const ItinerarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Hari - 1 & Hari - 2
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("Itinerary",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),

          //* Tabs
          const TabBar(
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: "Hari - 1"),
              Tab(text: "Hari - 2"),
            ],
          ),

          //* Tab Content
          SizedBox(
            height: 420, // fixed height so TabBarView works
            child: TabBarView(
              children: [
                //* Hari - 1 Timeline
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    TimelineItem(
                      time: "08:00",
                      description: "Tiba di Bandara Pattimura Ambon, lanjut penerbangan ke Banda Neira",
                      images: [
                        "https://picsum.photos/200/300",
                        "https://picsum.photos/200/301",
                        "https://picsum.photos/200/302",
                      ],
                    ),
                    TimelineItem(
                      time: "11:00",
                      description: "Check-in penginapan, istirahat sebentar",
                      images: [
                        "https://picsum.photos/200/300",
                        "https://picsum.photos/200/301",
                      ],
                    ),
                    TimelineItem(
                      time: "13:00",
                      description: "Makan siang bersama",
                      images: [
                        "https://picsum.photos/200/120",
                        "https://picsum.photos/201/120",
                        "https://picsum.photos/202/120",
                      ],
                    ),
                  ],
                ),

                //* Hari - 2 Timeline
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    TimelineItem(
                      time: "08:00",
                      description: "Tiba di Bandara Pattimura Ambon, lanjut penerbangan ke Banda Neira",
                      images: [
                        "https://picsum.photos/200/120",
                        "https://picsum.photos/201/120",
                        "https://picsum.photos/202/120",
                      ],
                    ),
                    TimelineItem(
                      time: "11:00",
                      description: "Check-in penginapan, istirahat sebentar",
                      images: [
                        "https://picsum.photos/200/120",
                        "https://picsum.photos/201/120",
                        "https://picsum.photos/202/120",
                      ],
                    ),
                    TimelineItem(
                      time: "13:00",
                      description: "Makan siang bersama",
                      images: [
                        "https://picsum.photos/200/120",
                        "https://picsum.photos/201/120",
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          //* Button
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade50,
                elevation: 0,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8))
                ),
              ),
              onPressed: () {},
              child: const Text(
                "Detail Itinerary",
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
  final List<String> images;

  const TimelineItem({
    super.key,
    required this.time,
    required this.description,
    this.images = const [],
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
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 2,
              height: 185,
              color: Colors.grey.shade300,
            ),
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

                //* Images
                if (images.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: SizedBox(
                      height: 120, // total height of grid
                      child: StaggeredGrid.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 4,
                        mainAxisSpacing: 4,
                        children: [
                          // Left big photo (spans 2 rows)
                          StaggeredGridTile.count(
                            crossAxisCellCount: 1,
                            mainAxisCellCount: 2,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(images[0], fit: BoxFit.fill),
                            ),
                          ),

                          // Right top photo
                          if (images.length > 1)
                            StaggeredGridTile.count(
                              crossAxisCellCount: 1,
                              mainAxisCellCount: 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(images[1], fit: BoxFit.fill),
                              ),
                            ),

                          // Right bottom photo
                          if (images.length > 2)
                            StaggeredGridTile.count(
                              crossAxisCellCount: 1,
                              mainAxisCellCount: 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(images[2], fit: BoxFit.fill),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                //* Time + description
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
