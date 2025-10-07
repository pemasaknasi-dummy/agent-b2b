import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/nav_bar_xicon.dart';
import 'package:travel_buddies_apps/widgets/rating_card.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class FeedBack extends StatefulWidget {
  const FeedBack({super.key});

  @override
  State<FeedBack> createState() => _FeedBackState();
}

class _FeedBackState extends State<FeedBack> {
  bool _isLoading = true;

  // Controllers
  final tourLeaderController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final destinationController = TextEditingController();
  final dateController = TextEditingController();
  final feedbackController = TextEditingController();
  final descRatingController = TextEditingController();

  // State
  String tripType = "";
  final Map<String, int> ratings = {
    "penampilan": 0,
    "pelayanan": 0,
    "fasilitas": 0,
    "itinerary": 0,
    "dokumentasi": 0,
  };

  bool get isFormValid {
    return tourLeaderController.text.isNotEmpty &&
        tripType.isNotEmpty &&
        nameController.text.isNotEmpty &&
        phoneController.text.isNotEmpty &&
        destinationController.text.isNotEmpty &&
        dateController.text.isNotEmpty &&
        ratings.values.every((stars) => stars > 0) &&
        feedbackController.text.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _loadData(); //* simulate API or heavy data
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  void _updateRating(String key, int stars) {
    setState(() {
      ratings[key] = stars;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  Text("Form feedback trip Travel Buddies", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Text("Halo Buddies!", style: TextStyle(fontWeight: FontWeight.bold),),
                  Text("Wah, liburannya sudah selesai nih. Tapi semoga hubungan seru antara kamu dan Travel Buddies tetap lanjut ya! 😚",),
                  Text("Kami ingin dengar cerita seru dan masukan dari kamu selama trip kemarin. Yuk bantu Travel Buddies terus berkembang dengan memberikan penilaian dari 1 sampai 5."),
                  SizedBox(height: 20),
                  Text("Keterangan Skor:"),
                  Text("1 (Tidak Layak)"),
                  Text("2 (Kurang Baik)"),
                  Text("3 (Standar, Bisa Ditingkatkan)"),
                  Text("4 (Sesuai Harapan Peserta)"),
                  Text("5 (Sangat Baik)"),
                  SizedBox(height: 20),
                  Text("✨ Setelah mengisi review nanti, kamu akan mendapatkan link dokumentasi foto liburanmu! ✨"),
                ],
              ),
            ),
            SizedBox(height: 12),

            //* Data Peserta
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Data Peserta",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: TextField(
                      controller: tourLeaderController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        hintText: "Nama Tour Leader / Crew yang bertugas",
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            //* Jenis Trip
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Jenis Trip*", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text("Open Trip", style: TextStyle(fontSize: 14)),
                          value: "open",
                          groupValue: tripType,
                          activeColor: Colors.black,
                          onChanged: (val) => setState(() => tripType = val!),
                          contentPadding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text("Private Trip", style: TextStyle(fontSize: 14)),
                          value: "private",
                          groupValue: tripType,
                          activeColor: Colors.black,
                          onChanged: (val) => setState(() => tripType = val!),
                          contentPadding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Form fields
            SizedBox(
              width: double.infinity,
              child: TextField(
                controller: nameController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  hintText: "Nama Peserta",
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
              onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  hintText: "Nomor Peserta",
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: TextField(
                controller: destinationController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  hintText: "Destinasi",
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
              onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: TextField(
                controller: dateController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  prefixIcon: Icon(Icons.calendar_today, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  hintText: "Tanggal Trip",
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
              onTap: _pickDate,
              ),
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

            // Kritik & Saran
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Kritik dan Saran", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextField(
                      controller: feedbackController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        hintText: "Masukkan jawabanmu di sini",
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                      ),
                    onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Submit Button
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
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Feedback berhasil dikirim")),
                        );
                      }
                    : null,
                child: const Text(
                  "Kirim Jawaban",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
