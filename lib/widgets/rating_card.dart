import 'package:flutter/material.dart';

class RatingCard extends StatefulWidget {
  final String title;
  final int initialRating;
  final bool readOnly;
  final void Function(int stars)? onChanged;

  const RatingCard({
    super.key,
    required this.title,
    this.initialRating = 0,
    this.readOnly = false,
    this.onChanged
  });

  @override
  State<RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<RatingCard> {
  late int selectedStars;

  final Map<int, String> starDescriptions = {
    5: "Sangat Baik",
    4: "Sesuai Harapan Peserta",
    3: "Standar, Bisa Ditingkatkan",
    2: "Kurang Baik",
    1: "Tidak Layak",
  };

  @override
  void initState() {
    super.initState();
    selectedStars = widget.initialRating;
  }

  @override
  void didUpdateWidget(RatingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialRating != oldWidget.initialRating) {
      setState(() {
        selectedStars = widget.initialRating;
      });
    }
  }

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

        //* Grey background box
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
              //* Stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: widget.readOnly
                        ? null
                        : () {
                            setState(() {
                              selectedStars = index + 1;
                            });
                            widget.onChanged?.call(selectedStars);
                          },
                    icon: Icon(
                      Icons.star,
                      size: 45,
                      color: index < selectedStars 
                          ? (widget.readOnly ? Colors.orange.shade300 : Colors.orange)
                          : Colors.grey.shade400,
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: widget.readOnly ? Colors.grey.shade700 : Colors.black,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
