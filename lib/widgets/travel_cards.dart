import 'package:flutter/material.dart';

class TravelCards extends StatelessWidget {
  final String title;
  final Gradient? backgroundGradient;
  final Color textColor;

  final List<Map<String, String>> trips = [
    {
      "image": "https://picsum.photos/id/400/200",
      "category": "Pantai",
      "title": "Labuan Bajo 3D2N - Luxury Sailing with h...",
      "rating": "4.2",
      "views": "2,4rb kali dilihat"
    },
    {
      "image": "https://picsum.photos/id/401/200",
      "category": "Outdoor",
      "title": "Labuan Bajo 3D2N - Luxury Sailing with h...",
      "rating": "4.2",
      "views": "2,4rb kali dilihat"
    },
    {
      "image": "https://picsum.photos/id/401/200",
      "category": "Gunung",
      "title": "Trip Mendaki Gunung Seru...",
      "rating": "4.5",
      "views": "1,8rb kali dilihat"
    },
  ];

  TravelCards({
    super.key,
    required this.title,
    this.backgroundGradient,
    this.textColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: backgroundGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Heading Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.arrow_forward_ios, size: 16),
                  color: textColor,
                ),
              ],
            ),
          ),

          // Horizontal List
          SizedBox(
            height: 230,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return Container(
                  width: 180,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      InkWell(
                        onTap: (){
                          Navigator.pushNamed(context, "detailTrip");
                        },

                        // Image
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            trip["image"]!,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Category
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          trip["category"]!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Title
                      Text(
                        trip["title"]!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Rating + Views
                      Row(
                        children: [
                          const Icon(Icons.star,
                            size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            trip["rating"]!,
                            style: TextStyle(fontSize: 12, color: textColor),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "• ${trip["views"]!}",
                            style: TextStyle(
                              fontSize: 12,
                              color: textColor,
                            ),
                          ),
                        ],
                      )

                    ],
                  ),
                );
              }
            ),
          )
        ],
      ),
    );
  }
}