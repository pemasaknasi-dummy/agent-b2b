import 'package:flutter/material.dart';

class RatingCard extends StatefulWidget {
  final String title;
  final void Function(int stars)? onChanged;

  const RatingCard({super.key, required this.title, this.onChanged});

  @override
  State<RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<RatingCard> {
  int selectedStars = 0;

  final Map<int, String> starDescriptions = {
    5: "Sangat Baik",
    4: "Sesuai Harapan Peserta",
    3: "Standar, Bisa Ditingkatkan",
    2: "Kurang Baik",
    1: "Dokumentasi Tidak Layak",
  };

  // final List<String> penampilan = [
  //   "Penampilan Sangat Rapi",
  //   "Ramah",
  //   "Mengatur Peserta Dengan Baik",
  //   "Membuat Suasana Menyenangkan",
  //   "Memberikan Pengalaman Terbaik",
  // ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500
          ),
        ),
        const SizedBox(height: 8),

        // Grey background box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: () {
                      setState(() {
                        selectedStars = index + 1;
                      });
                      widget.onChanged?.call(selectedStars);
                    },
                    icon: Icon(
                      Icons.star,
                      size: 45,
                      color: index < selectedStars ? Colors.orange : Colors.grey.shade400,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),

              //* Conditional for Description when you choose the star
              if (selectedStars > 0)
                Center(
                  child: Text(
                    starDescriptions[selectedStars]!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),


              // Options (tags)
              // Wrap(
              //   spacing: 8,
              //   runSpacing: 8,
              //   children: penampilan.map((option) {
              //     final isSelected = selectedOptions.contains(option);
              //     return ChoiceChip(
              //       label: Text(option),
              //       selected: isSelected,
              //       onSelected: (_) {
              //         setState(() {
              //           if (isSelected) {
              //             selectedOptions.remove(option);
              //           } else {
              //             selectedOptions.add(option);
              //           }
              //         });
              //       },
              //       labelStyle: TextStyle(
              //         color: isSelected ? Colors.black : Colors.black,
              //         fontSize: 13,
              //       ),
              //       shape: StadiumBorder(
              //         side: BorderSide(
              //           color: isSelected ? Colors.black : Colors.grey.shade400,
              //         ),
              //       ),
              //       backgroundColor: Colors.white,
              //       selectedColor: Colors.blue.shade300,
              //     );
              //   }).toList(),
              // ),
            ],
          ),
        ),
      ],
    );
  }
}
