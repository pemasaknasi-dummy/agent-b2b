import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class CalendarModal extends StatefulWidget {
  final Trip trip;
  final List<AvailableDate> availableDates;
  final DateTime? initialSelectedDay;
  final bool isPrivateTrip;

  const CalendarModal({
    super.key,
    required this.trip,
    required this.availableDates,
    this.initialSelectedDay,
    this.isPrivateTrip = false,
  });

  @override
  State<CalendarModal> createState() => _CalendarModalState();
}

class _CalendarModalState extends State<CalendarModal> {
  Map<String, String> holidays = {};
  bool isLoadingHolidays = true;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialSelectedDay;
    _fetchHolidays();
  }

  Future<void> _fetchHolidays() async {
    try {
      final String? baseUrl = dotenv.env['API_BASE_URL'];
      final response = await http.get(Uri.parse("$baseUrl/calendar-holidays"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<String, String> holidayMap = {};

        if (data is Map && data.containsKey('data')) {
          for (var holiday in data['data']) {
            //* Only add if isNationalHoliday is true
            if (holiday['isNationalHoliday'] == true) {
              //* Parse the date string and format it to YYYY-MM-DD
              String dateStr = holiday['holidayDate'];
              DateTime parsedDate = DateTime.parse(dateStr).toLocal();
              String formattedDate =
                  "${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}";
              String name = holiday['holidayName'];
              holidayMap[formattedDate] = name;
            }
          }
        }

        setState(() {
          holidays = holidayMap;
          isLoadingHolidays = false;
        });
      } else {
        debugPrint("API Error: ${response.statusCode}");
        setState(() {
          isLoadingHolidays = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching holidays');
      setState(() {
        isLoadingHolidays = false;
      });
    }
  }

  void _showDateDetails(
    DateTime date,
    AvailableDate? availableDate,
    String? holiday,
  ) {
    if (widget.isPrivateTrip) {
      availableDate = AvailableDate(
        id: availableDate?.id ?? 0,
        date: date,
        quota: 99,
        remaining: 99,
        price: availableDate?.price,
      );
    }

    //* Calculate the display price
    int displayPrice = _getDisplayPrice(availableDate, date: date);
    bool hasSpecialPrice =
        availableDate != null &&
        availableDate.price != null &&
        availableDate.price! > 0;
    bool hasPromo =
        widget.trip.promoPrice != null &&
        widget.trip.promoPrice! > 0 &&
        !hasSpecialPrice;
    int? originalPrice = (hasSpecialPrice || hasPromo)
        ? widget.trip.price
        : null;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${date.day} ${_getMonthName(date.month)} ${date.year}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              if (holiday != null) ...[
                ListTile(
                  leading: const Icon(Icons.celebration, color: Colors.red),
                  title: const Text(
                    "Hari Libur Nasional",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(holiday),
                ),
              ],
              if (availableDate != null &&
                  (availableDate.remaining ?? 0) > 0) ...[
                ListTile(
                  leading: const Icon(Icons.attach_money, color: Colors.blue),
                  title: const Text(
                    "Harga",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasPromo) ...[
                        Text(
                          Formatter.formatPrice(originalPrice!),
                          style: const TextStyle(
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Row(
                        children: [
                          Text(
                            Formatter.formatPrice(displayPrice),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: hasPromo ? Colors.red : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (availableDate != null &&
                  availableDate.remaining != null &&
                  availableDate.remaining == 0) ...[
                ListTile(
                  leading: const Icon(Icons.event_busy, color: Colors.red),
                  title: const Text(
                    "Penuh",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text("Kuota sudah habis untuk tanggal ini"),
                ),
                ListTile(
                  leading: const Icon(Icons.attach_money, color: Colors.blue),
                  title: const Text(
                    "Harga",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasSpecialPrice || hasPromo) ...[
                        Text(
                          Formatter.formatPrice(originalPrice!),
                          style: const TextStyle(
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        Formatter.formatPrice(displayPrice),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: hasPromo ? Colors.red : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const ListTile(
                  leading: Icon(Icons.event_busy, color: Colors.grey),
                  title: Text("Tidak Tersedia"),
                  subtitle: Text("Tanggal ini tidak tersedia untuk dipesan"),
                ),
              ],
              const SizedBox(height: 20),
              if (availableDate != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (availableDate.remaining ?? 0) > 0
                        ? () {
                            Navigator.pop(context);
                            Navigator.pop(context, availableDate);
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0XFF25A6DD),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: Text(
                      (availableDate.remaining ?? 0) > 0
                          ? "Pilih Tanggal Ini"
                          : "Tanggal Penuh",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],

              //* Keyboard safe spacing (home indicator iOS)
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    //* Generate all 12 months for the current year
    final now = DateTime.now();
    final currentYear = now.year;

    //* Create list of all 12 months starting from current month
    final List<DateTime> sortedMonths = [];
    for (int i = 0; i < 12; i++) {
      sortedMonths.add(DateTime(currentYear, now.month + i));
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          //* Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "Ketersediaan Jadwal",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          const Divider(height: 1),

          //* Calendar Content
          Expanded(
            child: isLoadingHolidays
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: sortedMonths.length,
                    itemBuilder: (context, index) {
                      return _buildMonthCalendar(sortedMonths[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthCalendar(DateTime monthDate) {
    List<String> daysOfWeek = ["M", "S", "S", "R", "K", "J", "S"];
    int daysInMonth = DateUtils.getDaysInMonth(monthDate.year, monthDate.month);
    int firstWeekday = DateTime(monthDate.year, monthDate.month, 1).weekday;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Text(
            "${_getMonthName(monthDate.month)} ${monthDate.year}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 7,
            children: List.generate(
              7,
              (i) => Center(
                child: Text(
                  daysOfWeek[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: i == 0 ? Colors.red : Colors.black54,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.75,
            ),
            itemCount: daysInMonth + (firstWeekday % 7),
            itemBuilder: (context, index) {
              if (index < firstWeekday % 7) return const SizedBox();

              int day = index - (firstWeekday % 7) + 1;
              DateTime currentDay = DateTime(
                monthDate.year,
                monthDate.month,
                day,
              );
              String dateKey =
                  "${currentDay.year}-${currentDay.month.toString().padLeft(2, '0')}-${currentDay.day.toString().padLeft(2, '0')}";

              final now = DateTime.now();
              bool isPast = currentDay.isBefore(
                DateTime(now.year, now.month, now.day),
              );
              bool isSunday = currentDay.weekday == DateTime.sunday;
              String? holidayName = holidays[dateKey];
              bool isHoliday = holidayName != null;

              //* Find available date data
              AvailableDate? availableDate;
              try {
                availableDate = widget.availableDates.firstWhere(
                  (d) =>
                      d.date.year == currentDay.year &&
                      d.date.month == currentDay.month &&
                      d.date.day == currentDay.day,
                );
              } catch (e) {
                availableDate = null;
              }

              bool isAvailable =
                  availableDate != null && (availableDate.remaining ?? 0) > 0;
              bool isFull =
                  availableDate != null &&
                  availableDate.remaining != null &&
                  availableDate.remaining == 0;

              bool isBlackout = false;
              if (widget.isPrivateTrip) {
                isBlackout = widget.trip.blackoutDates.any(
                  (b) =>
                      b.date.year == currentDay.year &&
                      b.date.month == currentDay.month &&
                      b.date.day == currentDay.day,
                );
                isAvailable = !isBlackout;
                isFull = false;
              }

              return InkWell(
                onTap: (isPast || isBlackout)
                    ? null
                    : () => _showDateDetails(
                        currentDay,
                        availableDate,
                        holidayName,
                      ),
                child: Container(
                  margin: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: isPast || isBlackout
                        ? Colors.grey.withValues(alpha: 0.05)
                        : (!widget.isPrivateTrip && availableDate == null)
                        ? Colors.grey.shade50
                        : (isSunday || isHoliday)
                        ? Colors.red.withValues(alpha: 0.05)
                        : Colors.transparent,
                    border: Border.all(color: Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "$day",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isPast || isBlackout
                              ? Colors.grey.shade400
                              : (!widget.isPrivateTrip && availableDate == null)
                              ? Colors.black26
                              : (isSunday || isHoliday)
                              ? Colors.red
                              : Colors.black87,
                        ),
                      ),
                      if (isHoliday && !isPast)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            holidayName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 5,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (isAvailable && !isPast) ...[
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              Formatter.formatPriceShort(
                                _getDisplayPrice(
                                  availableDate,
                                  date: currentDay,
                                ),
                              ),
                              style: TextStyle(
                                color: widget.isPrivateTrip
                                    ? Colors.black87
                                    : _hasSpecialPrice(availableDate)
                                    ? Colors.orange
                                    : _hasPromoPrice(availableDate)
                                    ? Colors.red
                                    : Colors.green,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (!widget.isPrivateTrip)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              "Tersedia",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                      if (isFull && !isPast) ...[
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              Formatter.formatPriceShort(
                                _getDisplayPrice(
                                  availableDate,
                                  date: currentDay,
                                ),
                              ),
                              style: TextStyle(
                                color: widget.isPrivateTrip
                                    ? Colors.grey
                                    : _hasSpecialPrice(availableDate)
                                    ? Colors.orange.shade300
                                    : _hasPromoPrice(availableDate)
                                    ? Colors.red.shade300
                                    : Colors.grey,
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_hasSpecialPrice(availableDate) ||
                                _hasPromoPrice(availableDate)) ...[
                              const SizedBox(width: 2),
                              Icon(
                                Icons.local_offer,
                                size: 6,
                                color: _hasSpecialPrice(availableDate)
                                    ? Colors.orange.shade300
                                    : Colors.red.shade300,
                              ),
                            ],
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: const Text(
                            "Penuh",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 5,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        const Divider(height: 1),
      ],
    );
  }

  String _getMonthName(int month) {
    List<String> names = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    return names[month - 1];
  }

  //* Get display price with priority: promoPrice > availableDate.price > trip.price
  int _getDisplayPrice(AvailableDate? availableDate, {DateTime? date}) {
    if (widget.isPrivateTrip && date != null) {
      // Check high season
      for (var season in widget.trip.seasonalPrices) {
        if (season.startDate != null && season.endDate != null) {
          DateTime start = DateTime.parse(season.startDate!.substring(0, 10));
          DateTime end = DateTime.parse(season.endDate!.substring(0, 10));
          start = DateTime(start.year, start.month, start.day);
          end = DateTime(end.year, end.month, end.day);
          DateTime compareDate = DateTime(date.year, date.month, date.day);

          if ((compareDate.isAfter(start) ||
                  compareDate.isAtSameMomentAs(start)) &&
              (compareDate.isBefore(end) ||
                  compareDate.isAtSameMomentAs(end))) {
            if (season.tiers.isNotEmpty) {
              return season.tiers
                  .firstWhere(
                    (t) => t.pax == 1,
                    orElse: () => season.tiers.first,
                  )
                  .price;
            }
          }
        }
      }
      if (widget.trip.guaranteeTiers.isNotEmpty) {
        return widget.trip.guaranteeTiers
            .firstWhere(
              (t) => t.pax == 1,
              orElse: () => widget.trip.guaranteeTiers.first,
            )
            .price;
      }
      return widget.trip.privateTripPrice ?? widget.trip.price;
    }

    // Priority 1: If availableDate has special price, use it
    if (availableDate != null &&
        availableDate.price != null &&
        availableDate.price! > 0) {
      return availableDate.price!;
    }

    // Priority 2: If trip has promo price and no special price, use promo
    if (widget.trip.promoPrice != null && widget.trip.promoPrice! > 0) {
      return widget.trip.promoPrice!;
    }

    // Priority 3: Use trip base price as default
    return widget.trip.price;
  }

  //* Check if this date has special price
  bool _hasSpecialPrice(AvailableDate? availableDate) {
    return availableDate != null &&
        availableDate.price != null &&
        availableDate.price! > 0;
  }

  //* Check if trip has promo price (and date doesn't have special price)
  bool _hasPromoPrice(AvailableDate? availableDate) {
    return !_hasSpecialPrice(availableDate) &&
        widget.trip.promoPrice != null &&
        widget.trip.promoPrice! > 0;
  }
}

// Helper function to open the modal
Future<AvailableDate?> openCalendarModal(
  BuildContext context,
  Trip trip, {
  DateTime? initialSelectedDay,
  bool isPrivateTrip = false,
}) async {
  //* Filter availableDates berdasarkan tipe trip:
  //* - Open Trip: hanya isGuarantee == false
  //* - Private Trip: hanya isGuarantee == true
  final filteredDates = trip.availableDates
      .where((d) => d.isGuarantee == isPrivateTrip)
      .toList();

  return await showModalBottomSheet<AvailableDate>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: CalendarModal(
        trip: trip,
        availableDates: filteredDates,
        initialSelectedDay: initialSelectedDay,
        isPrivateTrip: isPrivateTrip,
      ),
    ),
  );
}
