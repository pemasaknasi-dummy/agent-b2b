import 'package:flutter/material.dart';

class RatingCard extends StatefulWidget {
  final Map<String, dynamic> trip;
  final String title;
  final int initialRating;
  final bool readOnly;
  final void Function(int stars)? onChanged;

  const RatingCard({
    super.key,
    required this.trip,
    required this.title,
    this.initialRating = 0,
    this.readOnly = false,
    this.onChanged
  });

  @override
  State<RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<RatingCard> {
  int? _selectedRating;
  late int selectedEmoji;

  final Map<int, String> emojiDescriptions = {
    5: "Sangat Baik",
    4: "Sesuai Harapan Peserta",
    3: "Standar, Bisa Ditingkatkan",
    2: "Kurang Baik",
    1: "Tidak Layak",
  };

  @override
  void initState() {
    super.initState();
    selectedEmoji = widget.initialRating;

    if (widget.initialRating > 0) {
      _selectedRating = widget.initialRating - 1;
    }
  }

  @override
  void didUpdateWidget(RatingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialRating != oldWidget.initialRating) {
      setState(() {
        selectedEmoji = widget.initialRating;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //* Emoji
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(5, (index) {
                  return _buildEmojiItem(index);
                }),
              ),
              const SizedBox(height: 8),

              //* Conditional for Description when you choose the star
              if (selectedEmoji > 0)
                Center(
                  child: Text(
                    emojiDescriptions[selectedEmoji]!,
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

  Widget _buildEmojiItem(int index) {
    final isSelected = _selectedRating == index;

    final List<IconData> icons = [
      Icons.sentiment_very_dissatisfied,
      Icons.sentiment_dissatisfied,
      Icons.sentiment_neutral,
      Icons.sentiment_satisfied,
      Icons.sentiment_very_satisfied,
    ];

    return GestureDetector(
      onTap: widget.readOnly
        ? null
        : () {
            final scores = index + 1;
            setState(() {
              _selectedRating = index;
              selectedEmoji = scores;
            });
            widget.onChanged?.call(scores);
          },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFFF7CE)
              : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: const Color(0xFFFFD604), width: 2)
              : null,
        ),
        child: Icon(
          icons[index],
          size: 30,
          color: isSelected
              ? const Color(0xFF25A6DD)
              : Colors.grey.shade600,
        ),
      ),
    );
  }
}
