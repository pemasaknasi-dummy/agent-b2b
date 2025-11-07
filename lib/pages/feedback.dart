import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/widgets/nav_bar_xicon.dart';
import 'package:travel_buddies_apps/widgets/rating_card.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class FeedBack extends StatefulWidget {
  final int bookingId;
  final String tripTitle;
  final String tripType;
  final DateTime date;
  final List<dynamic> crews;
  final String userName;
  final String userPhone;
  final bool readOnly;

  const FeedBack({
    super.key,
    required this.bookingId,
    required this.tripTitle,
    required this.tripType,
    required this.date,
    required this.crews,
    required this.userName,
    required this.userPhone,
    this.readOnly = false,
  });

  @override
  State<FeedBack> createState() => _FeedBackState();
}

class _FeedBackState extends State<FeedBack> {
  bool _isLoading = true;
  Map<String, dynamic>? _feedback;
  List<TextEditingController> tourLeaderController = [];

  //* Controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final destinationController = TextEditingController();
  final dateController = TextEditingController();
  final feedbackController = TextEditingController();
  final descRatingController = TextEditingController();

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
    return ratings.values.every((stars) => stars > 0) && feedbackController.text.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();

    feedbackController.addListener(() {
      setState(() {}); //* trigger update tombol
    });

    //* Pre-fill data from booking
    tripType = widget.tripType;
    nameController.text = widget.userName;
    phoneController.text = widget.userPhone;
    destinationController.text = widget.tripTitle;
    dateController.text = "${widget.date.day}/${widget.date.month}/${widget.date.year}";

    //* If there is at least 1 crew → set first one as tour leader
    for (var crew in widget.crews) {
      tourLeaderController.add(TextEditingController(text: crew["name"]));
    }

    _loadData();
  }

  Future<void> _loadData() async {
    await _fetchFeedback();
    setState(() => _isLoading = false);
  }

  Future<void> _fetchFeedback() async {
    final data = await ApiService.fetchFeedback(widget.bookingId);

    if (data != null) {
      //* Only overwrite if exists in backend
      tripType = data["trip"]?["type"] ?? tripType;
      nameController.text = data["user"]?["name"] ?? "";
      phoneController.text = data["user"]?["phone"] ?? "";
      destinationController.text = data["trip"]?["title"] ?? "";
      if (data["tripDate"]?["date"] != null) {
        final date = DateTime.parse(data["tripDate"]["date"]);
        dateController.text = "${date.day}/${date.month}/${date.year}";
      }
      if (data["tripDate"]?["crews"] != null) {
        tourLeaderController.clear();
        for (var crew in data["tripDate"]["crews"]) {
          tourLeaderController.add(TextEditingController(text: crew["name"]));
        }
      }

      //* Ratings
      if (data["ratings"] != null) {
        ratings.updateAll(
            (key, value) => data["ratings"][key] ?? 0
        );
      }

      final bool hasSubmittedFeedback =
          (data["ratings"] != null &&
              data["ratings"].values.any((v) => v > 0)) ||
          (data["feedback"] != null &&
              data["feedback"].toString().trim().isNotEmpty);

      setState(() {
        _feedback = hasSubmittedFeedback ? data : null;
      });
    }
  }

  void _updateRating(String key, int stars) {
    setState(() {
      ratings[key] = stars;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool readOnly = _feedback != null;

    return Scaffold(
      appBar: NavBarXIcon(title: "Feedback"),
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
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Hai Buddies! 🌴", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("Liburannya seru kan? Yuk, bantu Travel Buddies berkembang dengan kasih review singkat tentang trip kamu kemarin."),
                  Text("Setelah isi review, kamu bakal dapat link foto liburanmu! ✨"),
                ],
              ),
            ),

            SizedBox(height: 12),

            //* Tour Leader fields
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < tourLeaderController.length; i++) ...[
                  Text(
                    "Nama tour leader ${i + 1}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tourLeaderController[i],
                    readOnly: true,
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
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),

            const SizedBox(height: 16),

            //* Jenis Trip
            _buildTripType(readOnly),

            const SizedBox(height: 16),

            //* PIC Name fields
            _buildReadonlyField(
              label: "Nama Peserta",
              controller: nameController,
              readOnly: true,
            ),

            const SizedBox(height: 10),

            //* Phone fields
            _buildReadonlyField(
              label: "Nomor Peserta",
              controller: phoneController,
              readOnly: true,
            ),

            const SizedBox(height: 10),

            //* Destination fields
            _buildReadonlyField(
              label: "Destinasi",
              controller: destinationController,
              readOnly: true,
            ),

            const SizedBox(height: 10),

            //* Date fields
            _buildReadonlyField(
              label: "Tanggal Trip",
              controller: dateController,
              readOnly: true,
              icon: Icons.calendar_today,
            ),

            const SizedBox(height: 20),

            //* Scores Section using Rating
            RatingCard(
              title: "Skor Penampilan Tour Leader*",
              onChanged: (stars) => _updateRating("penampilan", stars),
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Pelayanan Tour Leader*",
              onChanged: (stars) => _updateRating("pelayanan", stars),
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Fasilitas*",
              onChanged: (stars) => _updateRating("fasilitas", stars),
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Itinerary*",
              onChanged: (stars) => _updateRating("itinerary", stars),
            ),

            const SizedBox(height: 20),

            RatingCard(
              title: "Skor Pengalaman Dokumentasi*",
              onChanged: (stars) => _updateRating("dokumentasi", stars),
            ),

            const SizedBox(height: 20),

            //* Kritik & Saran
            _buildCommentField(
              label: "Kritik dan Saran",
              controller: feedbackController,
              maxLines: 4,
              placeholder: "Masukkan jawabanmu di sini",
            ),

            const SizedBox(height: 30),

            //* Submit Button
            if (_feedback == null)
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

                          print(payload); //* ready to POST

                          final result = await ApiService.createFeedback(payload);

                          if (result != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Feedback berhasil dikirim"),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );

                            Future.delayed(const Duration(seconds: 1), () {
                              Navigator.pushNamed(context, "documentation");
                            });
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

  Widget _buildTripType(bool readOnly) {
    return Container(
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Jenis Trip*",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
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
