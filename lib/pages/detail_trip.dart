import 'package:flutter/material.dart';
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
              children: [
                ClipRRect(
                  child: Image.network(
                    "https://picsum.photos/600/300", // replace with your image
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),

                // Back Button
                Positioned(
                  top: 40,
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
                  bottom: 16,
                  right: 16,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Gallery",
                      style: TextStyle(color: Colors.white),
                    ), 
                  ),
                ),
              ],
            ),

            // Title & Subtitle
            Container(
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

            const Divider(height: 30),

            // Schedule
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text("Ketersediaan Jadwal", style: TextStyle(fontWeight: FontWeight.bold)),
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
                  const Text("Sisa Kuota", style: TextStyle(fontWeight: FontWeight.bold)),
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
              child: const Text("Fasilitas yang didapatkan", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  facilityCard("https://picsum.photos/100/80", "Transportasi"),
                  facilityCard("https://picsum.photos/101/80", "Dokumentasi"),
                  facilityCard("https://picsum.photos/102/80", "Makan Siang"),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Meeting Point
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const Text("Meeting Point", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: const [
                  meetingPointItem("20:00 WIB - Jakarta, Plaza Semanggi."),
                  meetingPointItem("20:00 WIB - Jakarta, Halte Stasiun Cawang Atas."),
                  meetingPointItem("21:00 WIB - Tangerang Selatan, BSD Plaza."),
                  meetingPointItem("21:30 WIB - Bekasi, Hotel Amarossa."),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Notes / Rules
            Container(
              width: double.infinity,
              color: Colors.yellow.shade100,
              padding: const EdgeInsets.all(16),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Catatan Open Trip Banda Neira",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Rules", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("1. Itinerary fleksibel sesuai kondisi lapangan"),
                  Text("2. Wajib hadir tepat waktu di meeting point"),
                  Text("3. Jaga kebersihan, hormati sesama peserta dan penduduk lokal"),
                  Text("4. Penyelenggara tidak bertanggung jawab atas kehilangan barang pribadi"),
                  SizedBox(height: 8),
                  Text("Fasilitas di luar trip yang tidak didapatkan", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text("1. Makanan dan pengeluaran pribadi"),
                  Text("2. Kebutuhan & obat-obatan pribadi"),
                  Text("3. Tip guide dan crew"),
                  Text("4. Tiket Wisata"),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Deskripsi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Deskripsi",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Nikmati keindahan alam dan sejarah Banda Neira, mutiara di Kepulauan Maluku yang dikenal sebagai Pulau Rempah. Dalam perjalanan ini, Anda akan diajak menyelami pesona bawah laut yang masih alami, menapaki jejak sejarah rempah dunia, hingga menikmati panorama Gunung Api Banda yang ikonik."),
                ],
              ),
            ),

            const SizedBox(height: 16),

            ItinerarySection(),
          ],
        ),
      ),

      // Floating Booking Bar
      bottomNavigationBar: BottomAppBar(
        elevation: 8,
        color: Colors.white,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // Price Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    "Harga Rp 3.200.000",
                    style: TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Rp 2.500.000",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                        TextSpan(
                          text: "/Pax",
                          style: TextStyle(fontSize: 12, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Pesan Destinasi Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                ),
                onPressed: () {
                  // handle booking
                },
                child: const Text(
                  "Pesan Destinasi",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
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
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text),
    );
  }
}
