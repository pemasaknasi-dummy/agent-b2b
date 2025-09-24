import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/pages/gallery.dart';
import 'package:travel_buddies_apps/widgets/detail_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/itinerary.dart';
import 'package:travel_buddies_apps/widgets/modals/calendar_modal.dart';

class DetailTrip extends StatelessWidget {
  const DetailTrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Top Image Banner
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  child: Image.network(
                    "https://picsum.photos/600/300", // replace with your image
                    width: double.infinity,
                    height: 400,
                    fit: BoxFit.cover,
                  ),
                ),

                // Back Button
                Positioned(
                  top: 70,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

                // Gallery Button
                Positioned(
                  top: 180,
                  right: 16,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Gallery(
                            images: [
                              "https://picsum.photos/800/600",
                              "https://picsum.photos/801/600",
                              "https://picsum.photos/802/600",
                              "https://picsum.photos/803/600",
                              "https://picsum.photos/804/600",
                            ],
                            initialIndex: 0,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Galeri",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ), 
                  ),
                ),

                // Title & Subtitle
                Positioned(
                  bottom: -20,
                  left: 0,
                  right: 0,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      )
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: const [
                        Text(
                          "Open Trip Banda Neira 2D1N",
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Explore the Beauty of Indonesia's Spice Islands",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Kabupaten Maluku Tengah, Maluku.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const Divider(height: 30),

            // Deskripsi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Deskripsi",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Nikmati keindahan alam dan sejarah Banda Neira, mutiara di Kepulauan Maluku yang dikenal sebagai Pulau Rempah. Dalam perjalanan ini, Anda akan diajak menyelami pesona bawah laut yang masih alami, menapaki jejak sejarah rempah dunia, hingga menikmati panorama Gunung Api Banda yang ikonik.",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Schedule
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text("Ketersediaan Jadwal",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(label: Text("28 Agt"), padding: EdgeInsets.symmetric(horizontal: 2), backgroundColor: Colors.grey.shade100,),
                      Chip(label: Text("30 Agt"), padding: EdgeInsets.symmetric(horizontal: 2), backgroundColor: Colors.grey.shade100,),
                      Chip(label: Text("31 Agt"), padding: EdgeInsets.symmetric(horizontal: 2), backgroundColor: Colors.grey.shade100,),
                      ActionChip(
                        avatar: const Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: Colors.black,
                        ),
                        onPressed: () => openCalendarModal(context),
                        label: const Text("Tanggal Lainnya"),
                        backgroundColor: Colors.grey.shade100,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Quota
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Sisa Kuota",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text("10 dari 10 peserta"),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Color(0xffE0F3FF),
                      foregroundColor: Colors.black,
                      side: BorderSide(color: Colors.lightBlue.shade100),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(10)
                      )
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Facilities
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const Text("Fasilitas yang didapatkan",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: const [
                  meetingPointItem("• Akomodasi 1 Malam di Luwuk (Hotel Santika/Estrella Hotel & Conference Center)"),
                  meetingPointItem("• Akomodasi 2 Malam di Salakan (Hotel Sidapore)"),
                  meetingPointItem("• Transportasi AC Selama Tour"),
                  meetingPointItem("• Konsumsi Sesuai Program"),
                  meetingPointItem("• Izin dan Karcis Masuk Lokasi Wisata"),
                  meetingPointItem("• Tiket Kapal Ferry Luwuk - Salakan PP"),
                  meetingPointItem("• Driver dan Guide"),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Meeting Point
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const Text("Meeting Point",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: const [
                  meetingPointItem("• 20:00 WIB - Jakarta, Plaza Semanggi"),
                  meetingPointItem("• 20:00 WIB - Jakarta, Halte Stasiun Cawang Atas."),
                  meetingPointItem("• 21:00 WIB - Tangerang Selatan, BSD Plaza."),
                  meetingPointItem("• 21:30 WIB - Bekasi, Hotel Amarossa."),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ItinerarySection(),
          ],
        ),
      ),

      bottomNavigationBar: DetailBottomBar(
        title: "Harga",
        priceTitle: "Rp 3.200.000",
        priceText: "Rp 2.500.000",
        paxText: "/Pax",
        buttonText: "Selanjutnya",
        onNext: () => Navigator.pushNamed(context, "detailOrder")
      ),
    );
  }
}

// Widget for Facility Item
Widget facilityCard(String imageUrl, String label) {
  return Container(
    width: 120,
    margin: const EdgeInsets.only(right: 12),
    child: Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(imageUrl, height: 60, width: 120, fit: BoxFit.cover),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

// Widget for Meeting Point Item
class meetingPointItem extends StatelessWidget {
  final String text;
  const meetingPointItem(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
      ),
      child: Text(text),
    );
  }
}
