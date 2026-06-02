import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/nav_bar_xicon.dart';
import 'package:travel_buddies_apps/widgets/rating_card.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class FeedBack extends StatefulWidget {
  final Map<String, dynamic> trip;
  final int bookingId;
  final String tripTitle;
  final String tripType;
  final DateTime date;
  final bool readOnly;
  final VoidCallback? onSubmitted;
  final VoidCallback? onClose;

  const FeedBack({
    super.key,
    required this.trip,
    required this.bookingId,
    required this.tripTitle,
    required this.tripType,
    required this.date,
    this.readOnly = false,
    this.onSubmitted,
    this.onClose,
  });

  @override
  State<FeedBack> createState() => _FeedBackState();
}

class _FeedBackState extends State<FeedBack> {
  bool _isLoading = true;
  Map<String, dynamic>? _feedback;

  //* Controllers
  final destinationController = TextEditingController();
  final dateController = TextEditingController();
  final feedbackController = TextEditingController();
  final descRatingController = TextEditingController();

  String formatTanggalIndonesia(DateTime date) {
    return DateFormat("d MMMM yyyy", "id_ID").format(date);
  }

  //* State
  String tripType = "";

  final Map<String, int> ratings = {
    "penampilan": 0,
    "pelayanan": 0,
    "fasilitas": 0,
    "itinerary": 0,
    "dokumentasi": 0,
  };

  bool get isFormValid {
    return ratings.values.every((stars) => stars > 0) &&
          feedbackController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();

    feedbackController.addListener(() {
      setState(() {}); //* trigger update tombol
    });

    //* Pre-fill data from booking
    tripType = widget.tripType;
    destinationController.text = widget.tripTitle;
    dateController.text = formatTanggalIndonesia(widget.date);

    _loadData();
    AnalyticsService.logViewFeedback(bookingId: widget.bookingId);
  }

  Future<void> _loadData() async {
    await _fetchFeedback();
    setState(() => _isLoading = false);
  }

  Future<void> _fetchFeedback() async {
    final data = await ApiService.getBookingById(widget.bookingId);

    if (data != null) {
      //* Load trip and user data
      if (data["trip"] != null) {
        tripType = data["trip"]["type"] ?? tripType;
        destinationController.text = data["trip"]["title"] ?? destinationController.text;
      }

      //* Load trip date
      if (data["tripDate"]?["date"] != null) {
        final date = DateTime.parse(data["tripDate"]["date"].toString());
        dateController.text = formatTanggalIndonesia(date);
      }

      //* Load saved ratings from feedback object
      if (data["feedback"] != null) {
        final feedback = data["feedback"];
        
        ratings["penampilan"] = feedback["tourLeaderRating"] ?? 0;
        ratings["pelayanan"] = feedback["tourLeaderServiceRating"] ?? 0;
        ratings["fasilitas"] = feedback["facilityRating"] ?? 0;
        ratings["itinerary"] = feedback["itineraryRating"] ?? 0;
        ratings["dokumentasi"] = feedback["documentationRating"] ?? 0;

        //* Load saved feedback comment
        if (feedback["comment"] != null && 
            feedback["comment"].toString().trim().isNotEmpty) {
          feedbackController.text = feedback["comment"];
        }
      }

      //* Check if feedback has been submitted
      final bool hasSubmittedFeedback = data["hasFeedback"] == true;

      setState(() {
        _feedback = hasSubmittedFeedback ? data : null;
      });
    }
  }

  void _validateForm() {
    setState(() {});
  }

  void _updateEmoji(String key, int stars) {
    ratings[key] = stars;
    _validateForm();
  }

  void _showThankYouModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (_) => const _ThankYouDialog(),
    );

    // Auto-dismiss after 3 seconds then navigate back
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context, rootNavigator: false).pop();

        if (widget.onSubmitted != null) {
          widget.onSubmitted!();
        } else {
          final avg = ratings.values.reduce((a, b) => a + b) / ratings.values.length;
          final avgIndex = (avg.round() - 1).clamp(0, 4);
          Navigator.of(context).pop(avgIndex);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: NavBarXIcon(
        title: widget.readOnly ? "Detail Feedback" : "Feedback",
        onClose: widget.onClose,
      ),
      body: _isLoading
          ? const SkeletonFeedback()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Bantu kami jadi lebih baik", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("Hai Buddies! 🌴"),
                  Text("Liburannya seru kan? Yuk, bantu Travel Buddies berkembang dengan kasih review singkat tentang trip kamu kemarin. Setelah isi review, kamu bakal dapat link foto liburanmu! ✨"),
                ],
              ),
            ),

            SizedBox(height: 12),

            //* Jenis Trip
            _buildTripType(
              readOnly: true
            ),

            const SizedBox(height: 16),

            //* Destination fields
            _buildReadonlyField(
              label: "Lokasi Trip",
              controller: destinationController,
              readOnly: true,
            ),

            const SizedBox(height: 10),

            //* Date fields
            _buildReadonlyField(
              label: "Tanggal Trip",
              controller: dateController,
              readOnly: true,
            ),

            const SizedBox(height: 20),

            //* Scores Section using Rating
            RatingCard(
              title: "Skor Penampilan Tour Leader*",
              initialRating: ratings["penampilan"] ?? 0,
              readOnly: widget.readOnly,
              onChanged: (stars) => _updateEmoji("penampilan", stars), 
              trip: {},
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Pelayanan Tour Leader*",
              initialRating: ratings["pelayanan"] ?? 0,
              readOnly: widget.readOnly,
              onChanged: (stars) => _updateEmoji("pelayanan", stars),
              trip: {},
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Fasilitas*",
              initialRating: ratings["fasilitas"] ?? 0,
              readOnly: widget.readOnly,
              onChanged: (stars) => _updateEmoji("fasilitas", stars),
              trip: {},
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Itinerary*",
              initialRating: ratings["itinerary"] ?? 0,
              readOnly: widget.readOnly,
              onChanged: (stars) => _updateEmoji("itinerary", stars),
              trip: {},
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Pengalaman Dokumentasi*",
              initialRating: ratings["dokumentasi"] ?? 0,
              readOnly: widget.readOnly,
              onChanged: (stars) => _updateEmoji("dokumentasi", stars),
              trip: {},
            ),

            const SizedBox(height: 20),

            //* Kritik & Saran
            _buildCommentField(
              label: "Kritik dan Saran",
              controller: feedbackController,
              maxLines: 4,
              placeholder: "Masukkan jawabanmu di sini",
              readOnly: widget.readOnly,
            ),

            const SizedBox(height: 30),

            //* Submit Button
            if (!widget.readOnly && _feedback == null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFormValid ? Colors.blue : Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isFormValid
                      ? () async {
                          final payload = {
                            "bookingId": widget.bookingId,
                            "type": "app",
                            "tourLeaderRating": ratings["penampilan"],
                            "tourLeaderServiceRating": ratings["pelayanan"],
                            "facilityRating": ratings["fasilitas"],
                            "itineraryRating": ratings["itinerary"],
                            "documentationRating": ratings["dokumentasi"],
                            "comment": feedbackController.text,
                          };

                          final result = await ApiService.createFeedback(payload);

                          if (result != null) {
                            AnalyticsService.logSubmitFeedback(bookingId: widget.bookingId);
                            // Show thank-you modal
                            _showThankYouModal();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Gagal mengirim feedback"),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      : null,
                  child: const Text(
                    "Kirim Jawaban",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),

            SizedBox(height: 40)
          ],
        ),
      ),
    );
  }

  //* Reusable field widget
  Widget _buildReadonlyField({
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
    IconData? icon,
    int maxLines = 1,
    String? placeholder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          readOnly: readOnly,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
            prefixIcon: icon != null ? Icon(icon, color: Colors.grey) : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    String? placeholder,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  Widget _buildTripType({bool readOnly = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Jenis Trip",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title:
                      const Text("Open Trip", style: TextStyle(fontSize: 14)),
                  value: "open",
                  groupValue: tripType,
                  activeColor: Colors.black,
                  onChanged:
                      readOnly ? null : (val) => setState(() => tripType = val!),
                  contentPadding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Private Trip",
                      style: TextStyle(fontSize: 14)),
                  value: "private",
                  groupValue: tripType,
                  activeColor: Colors.black,
                  onChanged:
                      readOnly ? null : (val) => setState(() => tripType = val!),
                  contentPadding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThankYouDialog extends StatelessWidget {
  const _ThankYouDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Heart icon
            const Text(
              "🩷",
              style: TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 16),

            const Text(
              "Makasih Ya",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            Text(
              "Masukan kamu bantu Travel Buddies jadi lebih baik",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
