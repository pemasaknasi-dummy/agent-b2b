import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/order_summary.dart';
import 'package:travel_buddies_apps/widgets/modals/order_detail_modal.dart';
import 'package:travel_buddies_apps/widgets/modals/participant_data_modal.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/order_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class DetailOrder extends StatefulWidget {
  final Trip trip;
  final AvailableDate? selectedDate;

  const DetailOrder({super.key, required this.trip, this.selectedDate});

  @override
  State<DetailOrder> createState() => _DetailOrderState();
}

class _DetailOrderState extends State<DetailOrder> {
  bool _showError = false;
  int totalOrder = 1;
  int calculatedPrice = 0;
  bool _isLoading = true;

  //* Store pemesan data
  Map<String, dynamic>? pemesanData;

  //* Store participant names (null = empty slot)
  List<Map<String, dynamic>> participants = [];

  final NumberFormat _currencyFormatter =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadData(); //* simulate API or heavy data
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _isLoading = false;
      calculatedPrice = widget.trip.promoPrice != null && widget.trip.promoPrice! < widget.trip.price
          ? widget.trip.promoPrice!
          : widget.trip.price;
    });
  }

  void _openParticipantModal(int index) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ParticipantDataModal(
        initialData: participants.length > index ? participants[index] : null,
        destination: widget.trip.destinations.first,
        onSave: (data) {
          setState(() {
            if (participants.length < totalOrder) {
              participants.add(data);
            } else {
              participants[index] = data;
            }
          });
        },
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        //* Replace meetingPoint string with numeric ID for backend payload
        final participantData = {
          "name": result["name"],
          "noKtp": result["noKtp"],
          "dateOfBirth": result["dateOfBirth"],
          "phone": result["phone"],
          "email": result["email"],
          "gender": result["gender"],
          "meetingPoint": result["meetingPoint"],
          "meetingPointId": result["meetingPointId"],
        };

        if (participants.length < totalOrder) {
          participants.add(participantData);
        } else {
          participants[index] = participantData;
        }
      });
    }
  }

  final List<TextEditingController> pesertaControllers =
      List.generate(8, (_) => TextEditingController());

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: const NavBar(title: "Isi Data Pesanan"),
      
      body: _isLoading
          ? const SkeletonDetailOrder()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            //* Trip Info Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      trip.images.isNotEmpty
                          ? trip.images.first.url
                          : "https://picsum.photos/200",
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today, size: 14),
                              SizedBox(width: 4),
                              Text(
                                widget.selectedDate != null
                                    ? "${widget.selectedDate!.date.day.toString().padLeft(2, '0')}/"
                                      "${widget.selectedDate!.date.month.toString().padLeft(2, '0')}/"
                                      "${widget.selectedDate!.date.year}"
                                    : "Belum pilih tanggal",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${trip.title} ${trip.days}D${trip.days - 1}N",
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                        ),
                        Text(
                          trip.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            "Tidak bisa refund",
                            style: TextStyle(
                              fontSize: 11, color: Colors.blueGrey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            //* Jumlah Pesanan
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.end,
                  //   children: [
                  //     Container(
                  //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  //       decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(6),
                  //       ),
                  //       child: Text(
                  //         widget.selectedDate != null
                  //             ? "Sisa ${widget.selectedDate!.remaining} Kuota"
                  //             : "Pilih jadwal terlebih dahulu",
                  //         style: TextStyle(fontWeight: FontWeight.bold),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Jumlah Pesanan",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              iconSize: 20,
                              onPressed: () {
                                if (totalOrder > 1) {
                                  setState(() {
                                    totalOrder--;
                                    calculatedPrice = (widget.trip.promoPrice != null && widget.trip.promoPrice! < widget.trip.price)
                                        ? widget.trip.promoPrice! * totalOrder
                                        : widget.trip.price * totalOrder;
                                  });
                                }
                              },
                              icon: const Icon(Icons.remove),
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 5),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 13
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              totalOrder.toString(),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              iconSize: 20,
                              onPressed: () {
                                setState(() {
                                  totalOrder++;
                                  calculatedPrice = (widget.trip.promoPrice != null && widget.trip.promoPrice! < widget.trip.price)
                                      ? widget.trip.promoPrice! * totalOrder
                                      : widget.trip.price * totalOrder;
                                });
                              },
                              icon: const Icon(Icons.add),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            //* Detail Pemesan
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Detail Pemesan",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => OrderDetailModal(
                          initialData: pemesanData,
                          onSave: (data) {
                            setState(() => pemesanData = Map<String, dynamic>.from(data));
                          },
                          destination: trip.destinations[0],
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                            color: pemesanData != null ? Colors.grey.shade100 : Colors.white,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              //* Show saved name or placeholder
                              Text(
                                pemesanData != null
                                    ? pemesanData!["name"] ?? "-"
                                    : "Masukkan data pemesan",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: pemesanData != null ? Colors.black87 : Colors.grey.shade500,
                                ),
                              ),
                              pemesanData == null
                                ? Icon(Icons.add, color: Colors.grey.shade500)
                                : const Icon(Icons.check_circle_outline, color: Colors.green, size: 25),
                            ],
                          ),
                        ),

                        if (_showError && (pemesanData == null || pemesanData!.isEmpty))
                        const Padding(
                          padding: EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            "Data pemesan tidak boleh kosong",
                            style: TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),

                        //* Toggle if pemesan is also participant
                        if (pemesanData != null)
                          Container(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Tambahkan sebagai peserta",
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
                                ),
                                Switch(
                                  value: pemesanData?["isParticipant"] ?? false,
                                  onChanged: (val) {
                                    setState(() {
                                      pemesanData = Map<String, dynamic>.from(pemesanData ?? {});
                                      pemesanData!["isParticipant"] = val;

                                      if (val) {
                                        //* set status isPicGoing = true when toggled on
                                        pemesanData!["isPicGoing"] = true;

                                        //* Add pemesan as participant if not already present
                                        final alreadyExists = participants.any((p) => p["isPemesan"] == true);
                                        if (!alreadyExists) {
                                          participants.insert(
                                            0,
                                            {
                                              ...pemesanData!,
                                              "isPemesan": true,
                                              "isPicGoing": true,
                                            },
                                          );
                                        } else {
                                          //* Update existing pemesan participant
                                          final idx = participants.indexWhere((p) => p["isPemesan"] == true);
                                          if (idx != -1) {
                                            participants[idx] = {
                                              ...participants[idx],
                                              ...pemesanData!,
                                              "isPicGoing": true,
                                            };
                                          }
                                        }
                                      } else {
                                        //* Remove pemesan participant if toggled off
                                        pemesanData!.remove("isPicGoing");
                                        participants.removeWhere((p) => p["isPemesan"] == true);
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            //* Data Peserta
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Data Peserta",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: List.generate(totalOrder, (index) {
                      if (index >= participants.length) {
                        participants.add({});
                      }

                      final participant = participants[index];
                      final isPemesan = participant["isPemesan"] == true;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: InkWell(
                          onTap: () {
                            if (isPemesan) return;
                            _openParticipantModal(index);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                              color: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                participants[index].isNotEmpty
                                  ? Text(
                                    participants[index]["name"] ?? "Peserta ${index + 1}",
                                    style: TextStyle(color: Colors.black87),
                                    )
                                  : Row(
                                    children: [
                                      Icon(Icons.person_add_alt, color: Colors.grey.shade500),
                                      const SizedBox(width: 10),
                                      Text(
                                        "Masukan data peserta ${index + 1}",
                                        style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                if (!isPemesan && participants[index].isNotEmpty)
                                  const Icon(Icons.edit, color: Colors.black54),
                                if (isPemesan)
                                  const Icon(Icons.edit, color: Colors.black54),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  if (_showError &&
                    participants.every((p) =>
                        p.isEmpty || (p["name"] == null || p["name"].toString().trim().isEmpty)))
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text(
                      "Data peserta tidak boleh kosong",
                      style: TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: OrderBottomBar(
        title: "Total Harga",
        price: _currencyFormatter.format(calculatedPrice),
        promoPrice: trip.promoPrice != null && trip.promoPrice! < trip.price
                ? _currencyFormatter.format(calculatedPrice)
                : null,
        paxText: "/Pax",
        buttonText: "Selanjutnya",
        onNext: () {
          bool hasError = false;

          if (pemesanData == null || pemesanData!.isEmpty || participants.every((p) => p.isEmpty || (p["name"] == null || p["name"].toString().trim().isEmpty))) {
            setState(() => _showError = true);
            hasError = true;
          } else {
            setState(() => _showError = false);
          }
          
          if (hasError) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderSummary(
                trip: trip,
                selectedDate: widget.selectedDate,
                participants: participants,
                pemesanData: pemesanData,
                totalOrder: totalOrder,
                totalTripPrice: calculatedPrice,
              )
            )
          );
        },
      ),
    );
  }
}