import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/widgets/nav_bar_xicon.dart';

class FeedBack extends StatefulWidget {
  const FeedBack({super.key});

  @override
  State<FeedBack> createState() => _FeedBackState();
}

class _FeedBackState extends State<FeedBack> {
  // Controllers
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final destinationController = TextEditingController();
  final dateController = TextEditingController();
  final feedbackController = TextEditingController();

  // State
  String tripType = "";
  int? scoreLeader;
  int? scoreService;
  int? scoreFacility;
  int? scoreItinerary;
  int? scoreDocumentation;

  bool get isFormValid {
    return nameController.text.isNotEmpty &&
        phoneController.text.isNotEmpty &&
        destinationController.text.isNotEmpty &&
        dateController.text.isNotEmpty &&
        tripType.isNotEmpty &&
        scoreLeader != null &&
        scoreService != null &&
        scoreFacility != null &&
        scoreItinerary != null &&
        scoreDocumentation != null &&
        feedbackController.text.isNotEmpty;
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
      body: SingleChildScrollView(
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
                  Text("1 (Sangat Tidak Puas)"),
                  Text("2 (Tidak Puas)"),
                  Text("3 (Cukup Puas)"),
                  Text("4 (Puas)"),
                  Text("5 (Sangat Puas)"),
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
                  const Text("Jenis Trip*", style: TextStyle(fontWeight: FontWeight.w500)),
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

            // Scores
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Beri Penilaianmu", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Column(
                    children: [
                      _buildScoreRow("Skor penampilan tour leader*", scoreLeader, (val) => scoreLeader = val),
                      const SizedBox(height: 20),
                      _buildScoreRow("Skor pelayanan tour leader*", scoreService, (val) => scoreService = val),
                      const SizedBox(height: 20),
                      _buildScoreRow("Skor Fasilitas", scoreFacility, (val) => scoreFacility = val),
                      const SizedBox(height: 20),
                      _buildScoreRow("Skor Itinerary", scoreItinerary, (val) => scoreItinerary = val),
                      const SizedBox(height: 20),
                      _buildScoreRow("Skor Dokumentasi", scoreDocumentation, (val) => scoreDocumentation = val),
                      const SizedBox(height: 20),
                    ]
                  ),
                ],
              ),
            ),

            // Kritik & Saran
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Kritik dan saran", style: TextStyle(fontWeight: FontWeight.w500)),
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

  Widget _buildScoreRow(String label, int? selectedScore, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(5, (index) {
            final score = index + 1;

            // Custom text for score 1 and 5
            String? extraLabel;
            if (score == 1) extraLabel = "Sangat Tidak Puas";
            if (score == 2) extraLabel = " ";
            if (score == 3) extraLabel = " ";
            if (score == 4) extraLabel = " ";
            if (score == 5) extraLabel = "Sangat Puas";
            return Column(
              children: [
                Radio<int>(
                  value: score,
                  groupValue: selectedScore,
                  activeColor: Colors.black,
                  onChanged: (val) => setState(() => onChanged(val!)),
                ),
                Text("$score"),
                const SizedBox(height: 10),
                if (extraLabel != null) ...[
                  Text(
                    extraLabel,
                    style: const TextStyle(fontSize: 12, color: Colors.black),
                  ),
                ],
              ],
            );
          }),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
