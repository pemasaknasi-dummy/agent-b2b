import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/order_summary.dart';
import 'package:travel_buddies_apps/services/order_cache_service.dart';
import 'package:travel_buddies_apps/widgets/login_prompt_card.dart';
import 'package:travel_buddies_apps/widgets/modals/order_detail_modal.dart';
import 'package:travel_buddies_apps/widgets/modals/participant_data_modal.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/order_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class DetailOrder extends StatefulWidget {
  final Trip trip;
  final AvailableDate? selectedDate;
  final Map<String, dynamic>? cachedPemesanData;
  final List<Map<String, dynamic>>? cachedParticipants;
  final int? cachedTotalOrder;

  const DetailOrder({
    super.key,
    required this.trip,
    this.selectedDate,
    this.cachedPemesanData,
    this.cachedParticipants,
    this.cachedTotalOrder,
  });

  @override
  State<DetailOrder> createState() => _DetailOrderState();
}

class _DetailOrderState extends State<DetailOrder> {
  bool _showError = false;
  bool _isLoading = true;
  int totalOrder = 1;
  int calculatedPrice = 0;
  int? _userId;
  int? pemesanMeetingPointId;
  String? pemesanMeetingPoint;
  String? pemesanMeetingPointTime;
  String? selectedMeetingPoint;
  String? token;

  int resolveUnitPrice(Trip trip, AvailableDate? date) {
    if (date != null && date.price != null && date.price! > 0) {
      return date.price!;
    }

    if (trip.promoPrice != null &&
        trip.promoPrice! > 0 &&
        trip.promoPrice! < trip.price) {
      return trip.promoPrice!;
    }

    return trip.price;
  }

  //* Store pemesan data
  Map<String, dynamic>? pemesanData;

  //* Store participant names (null = empty slot)
  List<Map<String, dynamic>> participants = [];

  final NumberFormat _currencyFormatter =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _loadData();

    //* Restore cached data if available
    if (widget.cachedPemesanData != null) {
      pemesanData = widget.cachedPemesanData;
    }
    if (widget.cachedParticipants != null) {
      participants = List<Map<String, dynamic>>.from(widget.cachedParticipants!);
    }
    if (widget.cachedTotalOrder != null) {
      totalOrder = widget.cachedTotalOrder!;
    }
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt("userId");
    token = prefs.getString("auth_token");
    print("Token: $token");

    if (_userId == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    final unitPrice = resolveUnitPrice(widget.trip, widget.selectedDate);

    setState(() {
      _isLoading = false;
      calculatedPrice = unitPrice * totalOrder;
    });
  }

  void _returnCachedData() {
    Navigator.pop(context, {
      'pemesanData': pemesanData,
      'participants': participants,
      'totalOrder': totalOrder,
    });
  }

  void _openParticipantModal(int index) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ParticipantDataModal(
        initialData: index < participants.length ? participants[index] : null,
        destination: widget.trip.destinations.first,
        onSave: (_) {},
      ),
    );

    if (result != null && result.isNotEmpty) {
      //* Replace meetingPoint string with numeric ID for backend payload
      final participantData = {
        "name": result["name"],
        "noKtp": result["noKtp"],
        "dateOfBirth": result["dateOfBirth"],
        "phone": result["phone"],
        "email": result["email"],
        "gender": result["gender"],
        "meetingPoint": result["meetingPoint"],
        "meetingPointTime": result["meetingPointTime"],
        "meetingPointId": result["meetingPointId"],
      };

      final existingParticipant =
          index < participants.length ? participants[index] : null;
      if (existingParticipant != null && existingParticipant.isNotEmpty) {
        if (existingParticipant["isPemesan"] == true) {
          participantData["isPemesan"] = true;
          participantData["isPicGoing"] = existingParticipant["isPicGoing"] ?? true;
          participantData["isParticipant"] =
              existingParticipant["isParticipant"] ?? true;
        }
      }

      setState(() {
        if (index < participants.length) {
          participants[index] = participantData;
        } else {
          participants.add(participantData);
        }
      });
    }
  }

  void _updatePemesanAsParticipant(bool isOn) {
    setState(() {
      pemesanData = Map<String, dynamic>.from(pemesanData ?? {});
      pemesanData!["isParticipant"] = isOn;

      if (isOn) {
        //* When toggled on, don't automatically add to participants
        //* Wait for user to select meeting point first
        pemesanMeetingPointId = null;
        pemesanMeetingPoint = null;
        pemesanMeetingPointTime = null;
      } else {
        //* When toggled off, remove pemesan from participants
        participants.removeWhere((p) => p["isPemesan"] == true);
        pemesanMeetingPointId = null;
        pemesanMeetingPoint = null;
        pemesanMeetingPointTime = null;
      }
    });
  }

  void _savePemesanAsParticipant() {
    if (pemesanMeetingPointId == null || pemesanMeetingPoint == null) {
      return;
    }

    final pemesanParticipant = {
      ...pemesanData!,
      "isPemesan": true,
      "isPicGoing": true,
      "isParticipant": true,
      "meetingPointId": pemesanMeetingPointId,
      "meetingPoint": pemesanMeetingPoint,
      "meetingPointTime": pemesanMeetingPointTime,
    };

    setState(() {
      final existingIndex =
          participants.indexWhere((p) => p["isPemesan"] == true);

      if (existingIndex == -1) {
        participants.insert(0, pemesanParticipant);
      } else {
        participants[existingIndex] = pemesanParticipant;
      }
    });
  }

  //* Add this method to clean up participants when totalOrder decreases
  void _cleanupExcessParticipants() {
    setState(() {
      // Remove excess participants beyond totalOrder count
      if (participants.length > totalOrder) {
        participants.removeRange(totalOrder, participants.length);
      }
    });
  }

  //* Update the _recalculatePrice method to include cleanup
  void _recalculatePrice() {
    final unitPrice = resolveUnitPrice(widget.trip, widget.selectedDate);

    setState(() {
      calculatedPrice = unitPrice * totalOrder;

      //* Clean up excess participants when order count decreases
      _cleanupExcessParticipants();
    });
  }

  String _formatMeetingPoint(DestinationMeetingPoints mp) {
    //* Safely get the location, providing a fallback if meetingPoint is null
    final location = mp.meetingPoint?.location ?? 'Lokasi tidak tersedia';
    
    //* Check if time is null or an empty string
    if (mp.time.isNotEmpty) {
      //* If time exists, display the full format: "HH:MM WIB - Location"
      return "${mp.time} WIB - $location";
    } else {
      //* If time is missing or empty, display only the location
      return location;
    }
  }

  final List<TextEditingController> pesertaControllers =
      List.generate(8, (_) => TextEditingController());
  
  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    final hasImage = trip.images.isNotEmpty &&
      trip.images.first.url.isNotEmpty;

    int displayPrice = trip.price;
    int? displayPromoPrice = trip.promoPrice;
    // ignore: unused_local_variable
    bool hasSpecialPrice = false;

    if (widget.selectedDate != null && widget.selectedDate!.price != null && widget.selectedDate!.price! > 0) {
      //* Date has special price - use it
      displayPrice = widget.selectedDate!.price!;
      displayPromoPrice = null; //* No promo when using special price
      hasSpecialPrice = true;
    } else if (trip.promoPrice != null && trip.promoPrice! > 0 && trip.promoPrice! < trip.price) {
      //* Use promo price
      displayPrice = trip.promoPrice!;
      displayPromoPrice = trip.promoPrice;
      hasSpecialPrice = false;
    } else {
      //* Use default price
      displayPrice = trip.price;
      displayPromoPrice = null;
      hasSpecialPrice = false;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _returnCachedData();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        appBar: NavBar(
          title: "Isi Data Pesanan",
          onBack: _returnCachedData,
        ),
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
                      child: hasImage
                          ? Image.network(
                              trip.images.first.url,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              "assets/empty_image.webp",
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
                            "${trip.title} ${trip.days} Hari",
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                          ),
                          Text(
                            trip.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
              _buildNumberOfOrders(),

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
                              setState(() {
                                pemesanData = data;
                                if (pemesanData?["isParticipant"] == true) {
                                  _updatePemesanAsParticipant(true);
                                }
                              });
                            },
                            destination: trip.destinations.first,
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
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
                              color: pemesanData != null ? Colors.grey.shade100 : Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    if(pemesanData != null)
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE9EFF6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        pemesanData != null ? Icons.person : null,
                                        size: 22,
                                        color: Color(0XFF1B75BC),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    pemesanData != null
                                      ? Text(pemesanData!["name"] ?? "-",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: pemesanData != null ? Colors.black87 : Colors.grey.shade500,
                                        ),
                                        )
                                      : Text(
                                        "Masukkan data pemesan",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: pemesanData != null ? Colors.black87 : Colors.grey.shade500,
                                        ),
                                        ),
                                  ],
                                ),
                                pemesanData == null
                                  ? Icon(Icons.add_circle, color: Color(0XFF1B75BC), size: 25)
                                  : Container(
                                    width: 90,
                                    height: 35,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      "Ubah Data",
                                      style: TextStyle(
                                        color: Color(0XFF1B75BC),
                                      ),
                                    ),
                                    ),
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

                          //* Login/Register card
                          if (_userId == null || (token?.isEmpty ?? true))
                          LoginPromptCard(
                            onLoginTap: () {
                              Navigator.pushNamed(context, "login");
                            },
                          ),

                          //* Toggle if pemesan is also participant
                          if (pemesanData != null)
                            Container(
                              padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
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
                                    onChanged: _updatePemesanAsParticipant,
                                    activeColor: Colors.white,
                                    activeTrackColor: Color(0XFF1B75BC),
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: Colors.grey,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            //* Meeting Point dropdown for pemesan when toggled on
                            if (pemesanData?["isParticipant"] == true)
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(8),
                                    bottomRight: Radius.circular(8),
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    DropdownButtonFormField<int>(
                                      value: pemesanMeetingPointId,
                                      isExpanded: true,
                                      decoration: InputDecoration(
                                        labelText: "Pilih lokasi meeting point",
                                        labelStyle: TextStyle(fontSize: 15, color: Colors.grey),
                                        filled: true,
                                        fillColor: Colors.grey.shade100,
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          borderSide: BorderSide(color: Colors.grey.shade300),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          borderSide: const BorderSide(color: Colors.black),
                                        ),
                                      ),
                                      items: trip.destinations.first.destinationMeetingPoints
                                          .map((mp) {
                                            return DropdownMenuItem<int>(
                                              value: mp.id,
                                              child: Text(_formatMeetingPoint(mp)),
                                            );
                                          })
                                          .toList(),
                                      onChanged: (selectedId) {
                                        if (selectedId != null) {
                                          final selected = trip.destinations.first.destinationMeetingPoints
                                              .firstWhere((mp) => mp.id == selectedId);
                                          
                                          setState(() {
                                            pemesanMeetingPointId = selected.id;
                                            pemesanMeetingPoint = _formatMeetingPoint(selected);
                                            pemesanMeetingPointTime = selected.time;

                                            //* Save pemesan as participant after selecting meeting point
                                            _savePemesanAsParticipant();
                                          });
                                        }
                                      },
                                    ),
                                    
                                    //* Helper text
                                    const SizedBox(height: 8),
                                    Text(
                                      "Biar gampang, meeting point bisa disesuaikan sama lokasi peserta yang paling dekat.",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
                                  Expanded(
                                    child: participants[index].isNotEmpty
                                    ? Row(
                                      children: [
                                        Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE9EFF6),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            pemesanData != null ? Icons.person : null,
                                            size: 22,
                                            color: Color(0XFF1B75BC),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            participants[index]["name"] ?? "Peserta ${index + 1}",
                                            style: const TextStyle(
                                              color: Colors.black87,
                                              fontWeight: FontWeight.bold
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    )
                                    : Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Masukan data peserta ${index + 1}",
                                          style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                                        ),
                                        Icon(Icons.add_circle, color: Color(0XFF1B75BC), size: 25),
                                      ],
                                    ),
                                  ),

                                  if (!isPemesan && participants[index].isNotEmpty)
                                    Container(
                                      width: 90,
                                      height: 35,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "Ubah Data",
                                        style: TextStyle(
                                          color: Color(0XFF1B75BC),
                                        ),
                                      ),
                                    ),
                                  if (isPemesan)
                                    Container(
                                      width: 90,
                                      height: 35,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "Ubah Data",
                                        style: TextStyle(
                                          color: Color(0XFF1B75BC),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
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
          promoPrice: displayPromoPrice != null && displayPromoPrice != displayPrice
              ? _currencyFormatter.format(displayPromoPrice * totalOrder)
              : null,
          paxText: "/Pax",
          buttonText: "Selanjutnya",
          onNext: () async {
            //* Check if user is not logged in
            if (_userId == null) {
              //* Save order data before redirecting to login
              await OrderCacheService.saveOrderData(
                tripId: widget.trip.id,
                selectedDateId: widget.selectedDate?.id,
                pemesanData: pemesanData,
                participants: participants,
                totalOrder: totalOrder,
                totalTripPrice: calculatedPrice,
              );

              if (mounted) {
                _showMessage("Silakan masuk terlebih dahulu untuk memesan");

                //* Navigate to login page
                Navigator.pushNamed(context, "login");
              }
              return;
            }

            // todo: VALIDATION 1: Check if pemesan data is empty
            if (pemesanData == null || pemesanData!.isEmpty) {
              setState(() => _showError = true);
              _showMessage("Data pemesan tidak boleh kosong");
              return;
            }

            //* VALIDATION 2: Check if pemesan is participant but hasn't selected meeting point
            if (pemesanData?["isParticipant"] == true && (pemesanMeetingPointId == null || pemesanMeetingPoint == null)) {
              _showMessage("Meeting point tidak boleh kosong");
              return;
            }
            
            // todo: VALIDATION 2: Check if all participant slots are filled
            int emptyParticipantCount = 0;
            List<int> emptySlots = [];
            
            for (int i = 0; i < totalOrder; i++) {
              if (i >= participants.length || 
                  participants[i].isEmpty || 
                  participants[i]["name"] == null || 
                  participants[i]["name"].toString().trim().isEmpty) {
                emptyParticipantCount++;
                emptySlots.add(i + 1); // Human-readable index (1-based)
              }
            }

            if (emptyParticipantCount > 0) {
              setState(() => _showError = true);
              
              String errorMessage;
              if (emptyParticipantCount == 1) {
                errorMessage = "Data peserta tidak boleh kosong";
              } else if (emptyParticipantCount == totalOrder) {
                errorMessage = "Semua data peserta harus diisi";
              } else {
                errorMessage = "Data peserta tidak boleh kosong";
              }
              
              _showMessage("$errorMessage");
              return;
            }

            //* If we reach here, no errors
            setState(() => _showError = false);

            // todo: VALIDATION 3: Check if pemesan is participant but hasn't selected meeting point
            if (pemesanData?["isParticipant"] == true && (pemesanMeetingPointId == null || pemesanMeetingPoint == null)) {
              _showMessage("Silahkan pilih meeting point untuk pemesan");
              return;
            }

            // todo: VALIDATION 4: Check if all participants have selected meeting points
            List<String> participantsMissingMeetingPoint = [];
            
            for (int i = 0; i < totalOrder; i++) {
              final participant = participants[i];
              if (participant["name"] != null && participant["name"].toString().trim().isNotEmpty) {
                if (participant["meetingPointId"] == null || 
                    participant["meetingPoint"] == null || 
                    participant["meetingPoint"].toString().trim().isEmpty) {
                  participantsMissingMeetingPoint.add(participant["name"]);
                }
              }
            }

            if (participantsMissingMeetingPoint.isNotEmpty) {
              String errorMessage;
              if (participantsMissingMeetingPoint.length == 1) {
                errorMessage = "${participantsMissingMeetingPoint.first} belum memilih meeting point";
              } else {
                errorMessage = "Beberapa peserta belum memilih meeting point";
              }
              
              _showMessage("$errorMessage");
              return;
            }

            //* Clean up participants - only take first totalOrder participants
            final cleanedParticipants = participants
                .take(totalOrder)
                .where((p) =>
                    p["name"] != null &&
                    p["name"].toString().trim().isNotEmpty)
                .map((p) => {
                    "name": p["name"],
                    "email": p["email"],
                    "phone": p["phone"],
                    "gender": p["gender"],
                    "dateOfBirth": p["dateOfBirth"],
                    "noKtp": p["noKtp"],
                    "meetingPoint": p["meetingPoint"],
                    "meetingPointTime": p["meetingPointTime"],
                    "meetingPointId": p["meetingPointId"],
                    "isPemesan": p["isPemesan"] ?? false,
                    })
                .toList();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderSummary(
                  trip: trip,
                  selectedDate: widget.selectedDate,
                  participants: cleanedParticipants,
                  pemesanData: pemesanData,
                  totalOrder: totalOrder,
                  totalTripPrice: calculatedPrice,
                )
              )
            );
          },
        ),
      ),
    );
  }

  Widget _buildNumberOfOrders() {
    final int remaining = widget.selectedDate?.remaining ?? 0;
    final bool canAdd = totalOrder < remaining;
    final bool canRemove = totalOrder > 1;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Jumlah Pesanan",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              //* Counter UI
              Row(
                children: [
                  //* Remove Button
                  Container(
                    decoration: BoxDecoration(
                      color: canRemove ? Colors.blue.shade50 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      iconSize: 20,
                      onPressed: canRemove
                          ? () {
                              setState(() {
                                totalOrder--;
                                _recalculatePrice();
                              });
                            }
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                  ),

                  //* Count Display
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      totalOrder.toString(),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),

                  //* Add Button
                  Container(
                    decoration: BoxDecoration(
                      color: canAdd ? Colors.blue.shade50 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      iconSize: 20,
                      onPressed: canAdd
                          ? () {
                              setState(() {
                                totalOrder++;
                                _recalculatePrice();
                              });
                            }
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          //* Quota Warning
          if (!canAdd && remaining > 0)
            Text(
              "Kuota tersisa hanya untuk $remaining peserta",
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),

          if (remaining == 0)
            const Text(
              "Kuota sudah habis untuk tanggal ini",
              style: TextStyle(color: Colors.red, fontSize: 13),
            ),
        ],
      ),
    );
  }
}