import 'package:flutter/material.dart';

class AddOn extends StatefulWidget {
  const AddOn({super.key});

  @override
  State<AddOn> createState() => _AddOnState();
}

class _AddOnState extends State<AddOn> {
  final Map<String, int> _quantities = {
    "Drone": 0,
    "Snorkling": 0,
    "Flying Fox": 0,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Lebih hemat dengan tambahan aktivitas",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          _buildAddOnCard("Drone", "Rp 150.000", "Rp 185.000", "Group"),
          _buildAddOnCard("Snorkling", "Rp 30.000", "Rp 55.000", "Pax"),
          _buildAddOnCard("Flying Fox", "Rp 35.000", "Rp 45.000", "Pax"),
        ],
      ),
    );
  }

  Widget _buildAddOnCard(String title, String price, String oldPrice, String unit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),

          // Price Row
          Row(
            children: [
              Text("Mulai dari ",
                  style: TextStyle(color: Colors.grey.shade700)),
              Text(
                price,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text("/$unit",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text(
                oldPrice,
                style: const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Counter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Jumlah Pesanan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.remove, size: 10),
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(Colors.blue.shade50),
                      ),
                      onPressed: () {
                        setState(() {
                          if (_quantities[title]! > 0) _quantities[title] = _quantities[title]! - 1;
                        });
                      },
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${_quantities[title]}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, size: 10),
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(Colors.blue.shade50),
                      ),
                      onPressed: () {
                        setState(() {
                          _quantities[title] = _quantities[title]! + 1;
                        });
                      },
                    ),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}
