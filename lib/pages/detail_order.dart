// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/pages/order_summary.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/order_cache_service.dart';
import 'package:travel_buddies_apps/widgets/login_prompt_card.dart';
import 'package:travel_buddies_apps/widgets/modals/order_detail_modal.dart';
import 'package:travel_buddies_apps/widgets/modals/participant_data_modal.dart';
import 'package:travel_buddies_apps/widgets/nav_bar.dart';
import 'package:travel_buddies_apps/widgets/order_bottom_bar.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';

class DetailOrder extends StatefulWidget {
  final Trip trip;
  final AvailableDate? selectedDate;
  final Map<String, dynamic>? cachedPemesanData;
  final List<Map<String, dynamic>>? cachedParticipants;
  final int? cachedTotalOrder;
  final bool isPrivateTrip;

  const DetailOrder({
    super.key,
    required this.trip,
    this.selectedDate,
    this.cachedPemesanData,
    this.cachedParticipants,
    this.cachedTotalOrder,
    this.isPrivateTrip = false,
  });

  @override
  State<DetailOrder> createState() => _DetailOrderState();
}

class _DetailOrderState extends State<DetailOrder> {
  late FocusNode _meetingPointFocusNode;
  bool isMeetingPointFocused = false;
  bool _showError = false;
  bool _isLoading = true;
  bool _isAuthLoading = true;
  bool _isLoadingSummaryPrice = false;

  int totalOrder = 1;
  int calculatedPrice = 0;
  int? _userId;
  int? pemesanMeetingPointId;

  String? pemesanMeetingPoint;
  String? pemesanMeetingPointTime;
  String? selectedMeetingPoint;
  String? token;

  Map<String, dynamic>? _summaryPriceData;

  //* Store pemesan data
  Map<String, dynamic>? pemesanData;

  //* Store participant names (null = empty slot)
  List<Map<String, dynamic>> participants = [];

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  int resolveUnitPrice(Trip trip, AvailableDate? date) {
    if (widget.isPrivateTrip) {
      if (date != null) {
        for (var season in trip.seasonalPrices) {
          if (season.startDate != null && season.endDate != null) {
            DateTime start = DateTime.parse(season.startDate!.substring(0, 10));
            DateTime end = DateTime.parse(season.endDate!.substring(0, 10));
            start = DateTime(start.year, start.month, start.day);
            end = DateTime(end.year, end.month, end.day);
            DateTime compareDate = DateTime(
              date.date.year,
              date.date.month,
              date.date.day,
            );

            if ((compareDate.isAfter(start) ||
                    compareDate.isAtSameMomentAs(start)) &&
                (compareDate.isBefore(end) ||
                    compareDate.isAtSameMomentAs(end))) {
              if (season.tiers.isNotEmpty) {
                return season.tiers
                    .firstWhere(
                      (t) => t.pax == totalOrder,
                      orElse: () => season.tiers.last,
                    )
                    .price;
              }
            }
          }
        }
      }
      if (trip.guaranteeTiers.isNotEmpty) {
        return trip.guaranteeTiers
            .firstWhere(
              (t) => t.pax == totalOrder,
              orElse: () => trip.guaranteeTiers.last,
            )
            .price;
      }
      return trip.privateTripPrice ?? trip.price;
    }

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

  int get serverTotalAmount =>
      (_summaryPriceData?['totalAmount'] as num?)?.toInt() ?? 0;

  int get serverDiscount =>
      (_summaryPriceData?['discountValue'] as num?)?.toInt() ?? 0;

  int get displayTotal =>
      _summaryPriceData != null ? serverTotalAmount : calculatedPrice;

  Future<void> _fetchSummaryPrice() async {
    if (widget.selectedDate == null) return;

    setState(() => _isLoadingSummaryPrice = true);

    final participantPayload = participants
        .where((p) => p.isNotEmpty)
        .map((p) => {"customerType": p["customerType"] ?? "ADULT"})
        .toList();

    // If no participants filled yet, send totalOrder slots of ADULT as default
    if (participantPayload.length < totalOrder) {
      final fallbackType = (pemesanData?["customerType"] as String?) ?? "ADULT";
      final missing = totalOrder - participantPayload.length;
      participantPayload.addAll(
        List.generate(missing, (_) => {"customerType": fallbackType}),
      );
    }

    final body = <String, dynamic>{
      if (_userId != null) "userId": _userId,
      "tripId": widget.trip.id,
      "slots": totalOrder,
      "sourceId": 1,
      "participants": participantPayload,
    };

    if (widget.isPrivateTrip) {
      if (widget.selectedDate != null) {
        final d = widget.selectedDate!.date;
        body["date"] =
            "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
      }
    } else {
      if (widget.selectedDate != null) {
        body["tripDateId"] = widget.selectedDate!.id;
      }
    }

    final result = await ApiService.getSummaryPrice(body);

    if (mounted) {
      setState(() {
        _summaryPriceData = result;
        _isLoadingSummaryPrice = false;
        // Also keep calculatedPrice in sync as fallback
        if (result == null) {
          calculatedPrice =
              resolveUnitPrice(widget.trip, widget.selectedDate) * totalOrder;
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _meetingPointFocusNode = FocusNode();

    _meetingPointFocusNode.addListener(() {
      setState(() => isMeetingPointFocused = _meetingPointFocusNode.hasFocus);
    });

    //* Set minimum 2 participants for private trips
    if (widget.isPrivateTrip) totalOrder = 2;

    //* Restore cached data if available
    if (widget.cachedPemesanData != null) {
      pemesanData = widget.cachedPemesanData;
    }
    if (widget.cachedParticipants != null) {
      participants = List<Map<String, dynamic>>.from(
        widget.cachedParticipants!,
      );
    }
    if (widget.cachedTotalOrder != null) totalOrder = widget.cachedTotalOrder!;
    AnalyticsService.logViewDetailOrder(tripId: widget.trip.id);

    //* Serialize auth + data init to eliminate the race condition where
    //* _loadData's 1-second delay could expire before _loadUserId resolves,
    //* causing the widget to become interactive while _userId is still null.
    _initializeScreen();
  }

  /// Single async entry point that guarantees auth state is resolved
  /// before data loading begins.
  Future<void> _initializeScreen() async {
    await _loadUserId(); //* Auth state is definitively known after this line
    await _loadData(); //* Data loading starts only after auth is resolved
  }

  @override
  void dispose() {
    _meetingPointFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    final authToken = prefs.getString("auth_token");
    debugPrint("Token: $authToken");

    if (mounted) {
      setState(() {
        _userId = userId;
        token = authToken;
        _isAuthLoading = false;
      });
    }
  }

  Future<void> _loadData() async {
    //* Simulate loading from API (1.5s delay)
    await Future.delayed(const Duration(seconds: 1));
    final unitPrice = resolveUnitPrice(widget.trip, widget.selectedDate);

    setState(() {
      _isLoading = false;
      calculatedPrice = unitPrice * totalOrder;
    });

    await _fetchSummaryPrice();
  }

  void _returnCachedData() {
    Navigator.pop(context, {
      'pemesanData': pemesanData,
      'participants': participants,
      'totalOrder': totalOrder,
    });
  }

  void _openParticipantModal(int index) async {
    final isPemesan =
        index < participants.length && participants[index]["isPemesan"] == true;
    final isSimpleForm = widget.isPrivateTrip && !isPemesan;

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ParticipantDataModal(
        initialData: index < participants.length ? participants[index] : null,
        destination: widget.trip.destinations.first,
        trip: widget.trip,
        price: widget.trip.price,
        isSimpleForm: isSimpleForm,
        isPrivateTrip: widget.isPrivateTrip,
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
        "customerType": result["customerType"],
        "nationality": result["nationality"],
        "ageGroup": result["ageGroup"],
        "categoryPrice": result["categoryPrice"],
      };

      final existingParticipant = index < participants.length
          ? participants[index]
          : null;
      if (existingParticipant != null && existingParticipant.isNotEmpty) {
        if (existingParticipant["isPemesan"] == true) {
          participantData["isPemesan"] = true;
          participantData["isPicGoing"] =
              existingParticipant["isPicGoing"] ?? true;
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

        if (participantData["isPemesan"] == true && pemesanData != null) {
          pemesanData = {
            ...pemesanData!,
            "name": participantData["name"],
            "noKtp": participantData["noKtp"],
            "dateOfBirth": participantData["dateOfBirth"],
            "phone": participantData["phone"],
            "email": participantData["email"],
            "gender": participantData["gender"],
            "meetingPoint": participantData["meetingPoint"],
            "meetingPointTime": participantData["meetingPointTime"],
            "meetingPointId": participantData["meetingPointId"],
            "customerType": participantData["customerType"],
            "nationality": participantData["nationality"],
            "ageGroup": participantData["ageGroup"],
            "categoryPrice": participantData["categoryPrice"],
          };
        }
      });

      _fetchSummaryPrice();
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
        final existingIndex = participants.indexWhere(
          (p) => p["isPemesan"] == true,
        );
        if (existingIndex != -1) {
          participants.removeAt(existingIndex);
          final minOrder = widget.isPrivateTrip ? 2 : 1;
          if (totalOrder > minOrder) {
            totalOrder--;
          } else {
            // Keep totalOrder, just append an empty slot to replace the removed one
            participants.add({});
          }
          _recalculatePrice();
        }

        pemesanMeetingPointId = null;
        pemesanMeetingPoint = null;
        pemesanMeetingPointTime = null;
      }
    });
  }

  void _savePemesanAsParticipant() {
    if (pemesanMeetingPointId == null || pemesanMeetingPoint == null) return;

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
      final existingIndex = participants.indexWhere(
        (p) => p["isPemesan"] == true,
      );

      if (existingIndex == -1) {
        // If there's an empty slot, use it
        final emptyIndex = participants.indexWhere((p) => p.isEmpty);
        if (emptyIndex != -1 && emptyIndex < totalOrder) {
          participants.removeAt(emptyIndex);
          participants.insert(0, pemesanParticipant);
        } else {
          // No empty slot, try to increment totalOrder
          final remaining = widget.selectedDate?.remaining ?? 0;
          bool canAdd = true;
          if (widget.isPrivateTrip) {
            if (totalOrder >= 15) canAdd = false;
            if (remaining > 0 && totalOrder >= remaining) canAdd = false;
          } else {
            if (remaining > 0 && totalOrder >= remaining) canAdd = false;
          }

          if (canAdd) {
            participants.insert(0, pemesanParticipant);
            totalOrder++;
            _recalculatePrice();
          } else {
            // Revert toggle if cannot add
            pemesanData!["isParticipant"] = false;
            pemesanMeetingPointId = null;
            pemesanMeetingPoint = null;
            pemesanMeetingPointTime = null;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showMessage(
                "Tidak dapat menambahkan pemesan sebagai peserta karena kuota penuh",
              );
            });
          }
        }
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
      _fetchSummaryPrice();
    });
  }

  void _showDeleteParticipantModal(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //* Title
              const Text(
                "Yakin Mau Hapus?",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              //* Description
              const Text(
                "Jika kamu menghapus data peserta tersebut, semua perubahan yang sudah dibuat akan hilang.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),

              const SizedBox(height: 24),

              //* Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);

                        setState(() {
                          final minOrder = widget.isPrivateTrip ? 2 : 1;
                          if (totalOrder > minOrder) {
                            participants.removeAt(index);
                            totalOrder--;
                            _recalculatePrice();
                          } else {
                            participants[index] = {};
                            _fetchSummaryPrice();
                          }
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red.shade400),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Yakin"),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2B6CB0),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Tetap di Halaman",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),

              //* Keyboard safe spacing (home indicator iOS)
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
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

  final List<TextEditingController> pesertaControllers = List.generate(
    8,
    (_) => TextEditingController(),
  );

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
    final int resolvedPrice = resolveUnitPrice(trip, widget.selectedDate);
    final hasImage = trip.images.isNotEmpty && trip.images.first.url.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _returnCachedData();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        appBar: NavBar(title: "Isi Data Pesanan", onBack: _returnCachedData),
        body: (_isLoading || _isAuthLoading)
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
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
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
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text("Kamu login sebagai"),
                          const SizedBox(height: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                          if (pemesanData?["isParticipant"] ==
                                              true) {
                                            _updatePemesanAsParticipant(true);
                                          }
                                        });
                                        _fetchSummaryPrice();
                                      },
                                      destination: trip.destinations.first,
                                      trip: trip,
                                      price: resolvedPrice,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      topRight: Radius.circular(8),
                                    ),
                                    color: pemesanData != null
                                        ? Colors.grey.shade100
                                        : Colors.white,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          if (pemesanData != null)
                                            Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE9EFF6),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Icon(
                                                pemesanData != null
                                                    ? Icons.person
                                                    : null,
                                                size: 22,
                                                color: Color(0XFF1B75BC),
                                              ),
                                            ),
                                          const SizedBox(width: 8),
                                          pemesanData != null
                                              ? Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      pemesanData!["name"] ??
                                                          "-",
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black87,
                                                      ),
                                                    ),
                                                    if (pemesanData!["ageGroup"] !=
                                                            null &&
                                                        pemesanData!["nationality"] !=
                                                            null)
                                                      Text(
                                                        "${pemesanData!["ageGroup"]} (${pemesanData!["nationality"]})",
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Colors.black87,
                                                        ),
                                                      ),
                                                  ],
                                                )
                                              : Text(
                                                  "Masukkan data pemesan",
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    color: Colors.grey.shade500,
                                                  ),
                                                ),
                                        ],
                                      ),
                                      pemesanData == null
                                          ? Icon(
                                              Icons.add_circle,
                                              color: Color(0XFF1B75BC),
                                              size: 25,
                                            )
                                          : Container(
                                              width: 75,
                                              height: 35,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                "Ubah Data",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0XFF1B75BC),
                                                ),
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              ),

                              if (_showError &&
                                  (pemesanData == null || pemesanData!.isEmpty))
                                const Padding(
                                  padding: EdgeInsets.only(top: 6, left: 4),
                                  child: Text(
                                    "Data pemesan tidak boleh kosong",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),

                              //* Login/Register card
                              if (_userId == null || (token?.isEmpty ?? true))
                                LoginPromptCard(
                                  onLoginTap: () async {
                                    // Save current order state before leaving
                                    await OrderCacheService.saveOrderData(
                                      tripId: widget.trip.id,
                                      selectedDateId: widget.selectedDate?.id,
                                      pemesanData: pemesanData,
                                      participants: participants,
                                      totalOrder: totalOrder,
                                      totalTripPrice: displayTotal,
                                    );

                                    if (!mounted) return;

                                    // Navigate to login and wait for it to complete
                                    await Navigator.pushNamed(context, "login");

                                    if (!mounted) return;

                                    // Reload userId after returning from login
                                    final prefs =
                                        await SharedPreferences.getInstance();
                                    final newUserId = prefs.getInt("userId");
                                    final newToken = prefs.getString(
                                      "auth_token",
                                    );

                                    if (newUserId != null &&
                                        newToken != null &&
                                        newToken.isNotEmpty) {
                                      setState(() {
                                        _userId = newUserId;
                                        token = newToken;
                                      });
                                      // Refresh summary price now that user is logged in
                                      _fetchSummaryPrice();
                                    }
                                  },
                                ),

                              //* Toggle if pemesan is also participant
                              if (pemesanData != null)
                                Container(
                                  padding: EdgeInsetsGeometry.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Tambahkan sebagai peserta",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      Switch(
                                        value:
                                            pemesanData?["isParticipant"] ??
                                            false,
                                        onChanged: _updatePemesanAsParticipant,
                                        activeThumbColor: Colors.white,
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
                                  padding: const EdgeInsets.fromLTRB(
                                    0,
                                    0,
                                    0,
                                    12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      DropdownButtonFormField<int>(
                                        focusNode: _meetingPointFocusNode,
                                        initialValue: pemesanMeetingPointId,
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          labelText: "Meeting Point",
                                          labelStyle: TextStyle(
                                            fontSize: 14,
                                            color: isMeetingPointFocused
                                                ? Color(0xFF1976D2)
                                                : Colors.grey,
                                          ),
                                          floatingLabelStyle: TextStyle(
                                            fontSize: 15,
                                            color: Color(0xFF1976D2),
                                          ),
                                          filled: true,
                                          fillColor: isMeetingPointFocused
                                              ? Colors.white
                                              : Colors.grey.shade100,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: BorderSide.none,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: isMeetingPointFocused
                                                ? BorderSide(
                                                    color: Colors.grey.shade300,
                                                  )
                                                : BorderSide.none,
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: BorderSide(
                                              color: Colors.grey.shade300,
                                            ),
                                          ),
                                        ),
                                        items: trip
                                            .destinations
                                            .first
                                            .destinationMeetingPoints
                                            .map((mp) {
                                              return DropdownMenuItem<int>(
                                                value: mp.id,
                                                child: Text(
                                                  _formatMeetingPoint(mp),
                                                ),
                                              );
                                            })
                                            .toList(),
                                        onChanged: (selectedId) {
                                          if (selectedId != null) {
                                            final selected = trip
                                                .destinations
                                                .first
                                                .destinationMeetingPoints
                                                .firstWhere(
                                                  (mp) => mp.id == selectedId,
                                                );

                                            setState(() {
                                              pemesanMeetingPointId =
                                                  selected.id;
                                              pemesanMeetingPoint =
                                                  _formatMeetingPoint(selected);
                                              pemesanMeetingPointTime =
                                                  selected.time;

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
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            children: List.generate(totalOrder, (index) {
                              if (index >= participants.length) {
                                participants.add({});
                              }

                              final participant = participants[index];
                              final isPemesan =
                                  participant["isPemesan"] == true;

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: InkWell(
                                  onTap: () {
                                    _openParticipantModal(index);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey.shade200,
                                      ),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: participants[index].isNotEmpty
                                              ? Row(
                                                  children: [
                                                    Container(
                                                      width: 30,
                                                      height: 30,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFFE9EFF6,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                      child: Icon(
                                                        pemesanData != null
                                                            ? Icons.person
                                                            : null,
                                                        size: 22,
                                                        color: Color(
                                                          0XFF1B75BC,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            participants[index]["name"] ??
                                                                "Peserta ${index + 1}",
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 15,
                                                                  color: Colors
                                                                      .black87,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          if (participants[index]["ageGroup"] !=
                                                                  null &&
                                                              participants[index]["nationality"] !=
                                                                  null)
                                                            Text(
                                                              "${participants[index]["ageGroup"]} (${participants[index]["nationality"]})",
                                                              style: TextStyle(
                                                                fontSize: 13,
                                                                color: Colors
                                                                    .black87,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "Masukkan data peserta ${index + 1}",
                                                      style: TextStyle(
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                        fontSize: 15,
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons.add_circle,
                                                      color: Color(0XFF1B75BC),
                                                      size: 25,
                                                    ),
                                                  ],
                                                ),
                                        ),

                                        if (participants[index].isNotEmpty)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              // Ubah Data button
                                              Container(
                                                width: 75,
                                                height: 35,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Text(
                                                  "Ubah Data",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0XFF1B75BC),
                                                  ),
                                                ),
                                              ),

                                              // Only show delete for non-pemesan participants
                                              if (!isPemesan) ...[
                                                const SizedBox(width: 8),
                                                GestureDetector(
                                                  onTap: () {
                                                    _showDeleteParticipantModal(
                                                      index,
                                                    );
                                                  },
                                                  child: Container(
                                                    width: 35,
                                                    height: 35,
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                      color: Colors.red.shade50,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Icon(
                                                      Icons.delete_outline,
                                                      size: 20,
                                                      color:
                                                          Colors.red.shade400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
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

        bottomNavigationBar: _isLoadingSummaryPrice
            ? _buildLoadingBottomBar()
            : OrderBottomBar(
                title: "Total Harga",
                price: _summaryPriceData != null
                    ? _currencyFormatter.format(serverTotalAmount)
                    : _currencyFormatter.format(calculatedPrice),
                promoPrice: null,
                buttonText: "Selanjutnya",
                onNext: () async {
                  //* Mirror the exact same condition used by LoginPromptCard so that
                  //* expired-token users are also blocked here (not just unauthenticated ones).
                  if (_userId == null || (token?.isEmpty ?? true)) {
                    await OrderCacheService.saveOrderData(
                      tripId: widget.trip.id,
                      selectedDateId: widget.selectedDate?.id,
                      pemesanData: pemesanData,
                      participants: participants,
                      totalOrder: totalOrder,
                      totalTripPrice: displayTotal,
                    );
                    if (mounted) {
                      _showMessage(
                        "Silahkan masuk terlebih dahulu untuk memesan",
                      );
                      Navigator.pushNamed(context, "login");
                    }
                    return;
                  }

                  if (pemesanData == null || pemesanData!.isEmpty) {
                    setState(() => _showError = true);
                    _showMessage("Data pemesan tidak boleh kosong");
                    return;
                  }

                  if (pemesanData?["isParticipant"] == true &&
                      (pemesanMeetingPointId == null ||
                          pemesanMeetingPoint == null)) {
                    _showMessage("Meeting point tidak boleh kosong");
                    return;
                  }

                  int emptyParticipantCount = 0;
                  for (int i = 0; i < totalOrder; i++) {
                    if (i >= participants.length ||
                        participants[i].isEmpty ||
                        participants[i]["name"] == null ||
                        participants[i]["name"].toString().trim().isEmpty) {
                      emptyParticipantCount++;
                    }
                  }

                  if (emptyParticipantCount > 0) {
                    setState(() => _showError = true);
                    _showMessage(
                      emptyParticipantCount == totalOrder
                          ? "Semua data peserta harus diisi"
                          : "Data peserta tidak boleh kosong",
                    );
                    return;
                  }

                  setState(() => _showError = false);

                  List<String> participantsMissingMeetingPoint = [];
                  for (int i = 0; i < totalOrder; i++) {
                    final p = participants[i];
                    final isPemesan = p["isPemesan"] == true;
                    final isSimpleForm = widget.isPrivateTrip && !isPemesan;

                    if (p["name"] != null &&
                        p["name"].toString().trim().isNotEmpty) {
                      if (!isSimpleForm) {
                        if (p["meetingPointId"] == null ||
                            p["meetingPoint"] == null ||
                            p["meetingPoint"].toString().trim().isEmpty) {
                          participantsMissingMeetingPoint.add(p["name"]);
                        }
                      }
                    }
                  }

                  if (participantsMissingMeetingPoint.isNotEmpty) {
                    _showMessage(
                      participantsMissingMeetingPoint.length == 1
                          ? "${participantsMissingMeetingPoint.first} belum memilih meeting point"
                          : "Beberapa peserta belum memilih meeting point",
                    );
                    return;
                  }

                  final cleanedParticipants = participants
                      .take(totalOrder)
                      .where(
                        (p) =>
                            p["name"] != null &&
                            p["name"].toString().trim().isNotEmpty,
                      )
                      .map(
                        (p) => {
                          "name": p["name"],
                          "email": p["email"],
                          "phone": p["phone"],
                          "gender": p["gender"],
                          "dateOfBirth": p["dateOfBirth"],
                          "noKtp": p["noKtp"],
                          "meetingPoint": p["meetingPoint"],
                          "meetingPointTime": p["meetingPointTime"],
                          "meetingPointId": p["meetingPointId"],
                          "customerType": p["customerType"],
                          "nationality": p["nationality"],
                          "ageGroup": p["ageGroup"],
                          "categoryPrice": p["categoryPrice"],
                          "isPemesan": p["isPemesan"] ?? false,
                        },
                      )
                      .toList();

                  AnalyticsService.logClickKonfirmasiPemesanan();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderSummary(
                        trip: widget.trip,
                        selectedDate: widget.selectedDate,
                        participants: cleanedParticipants,
                        pemesanData: pemesanData,
                        totalOrder: totalOrder,
                        totalTripPrice: displayTotal,
                        isPrivateTrip: widget.isPrivateTrip,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildLoadingBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Price skeleton
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 130,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            // Button skeleton
            Container(
              width: 130,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberOfOrders() {
    final int remaining = widget.selectedDate?.remaining ?? 0;
    final int minOrder = widget.isPrivateTrip ? 2 : 1;
    final bool canAdd = widget.isPrivateTrip
        ? totalOrder < remaining && totalOrder < 15
        : totalOrder < remaining;
    final bool canRemove = totalOrder > minOrder;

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
                "Jumlah Peserta",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              //* Counter UI
              Row(
                children: [
                  //* Remove Button
                  Container(
                    decoration: BoxDecoration(
                      color: canRemove
                          ? Colors.blue.shade50
                          : Colors.grey.shade300,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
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

                  //* Add Button
                  Container(
                    decoration: BoxDecoration(
                      color: canAdd
                          ? Colors.blue.shade50
                          : Colors.grey.shade300,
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
              (widget.isPrivateTrip && totalOrder >= 15)
                  ? "Maksimal peserta untuk Private Trip adalah 15 orang"
                  : "Kuota tersisa hanya untuk $remaining peserta",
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
