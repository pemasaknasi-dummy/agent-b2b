import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:travel_buddies_apps/models/trip.dart';

//* A reusable Calendar Modal widget that can be shown as a bottom sheet
class CalendarModal extends StatefulWidget {
  final List<AvailableDate> availableDates;

  const CalendarModal({super.key, required this.availableDates});

  @override
  State<CalendarModal> createState() => _CalendarModalState();
}

class _CalendarModalState extends State<CalendarModal> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  //* Convert available dates to a set of DateTime
  late final Set<DateTime> availableDateSet;

  @override
  void initState() {
    super.initState();
    availableDateSet = widget.availableDates
        .where((d) => d.remaining > 0) // only if quota still available
        .map((d) => DateTime.parse(d.date))
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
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

          const SizedBox(height: 8),

          // Calendar
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

            //* Only enable available dates
            enabledDayPredicate: (day) {
              return availableDateSet.any((d) =>
                d.year == day.year && d.month == day.month && d.day == day.day);
            },

            onDaySelected: (selectedDay, focusedDay) {
              //* Find the matching AvailableDate
              final picked = widget.availableDates.firstWhere(
                (d) {
                  final parsed = DateTime.parse(d.date);
                  return parsed.year == selectedDay.year &&
                        parsed.month == selectedDay.month &&
                        parsed.day == selectedDay.day;
                },
                orElse: () => AvailableDate(date: "", quota: 0, booked: 0),
              );

              if (picked.date.isNotEmpty) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                Navigator.pop(context, picked); //* return AvailableDate, not DateTime
              }
            },
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function to open modal
Future<AvailableDate?> openCalendarModal(
  BuildContext context,
  List<AvailableDate> availableDates,
) async {
  final selected = await showModalBottomSheet<AvailableDate>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => CalendarModal(availableDates: availableDates),
  );

  return selected; // return it to the caller
}
