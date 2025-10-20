import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:travel_buddies_apps/models/trip.dart';

//* A reusable Calendar Modal widget that can be shown as a bottom sheet
class CalendarModal extends StatefulWidget {
  final List<AvailableDate> availableDates;
  final DateTime? initialSelectedDay;

  const CalendarModal({super.key, required this.availableDates, this.initialSelectedDay});

  @override
  State<CalendarModal> createState() => _CalendarModalState();
}

class _CalendarModalState extends State<CalendarModal> {
  late DateTime _focusedDay;
  late DateTime? _selectedDay;

  //* Convert available dates to a set of DateTime
  late List<AvailableDate> displayedDates;
  late Set<DateTime> availableDateSet;

  @override
  void initState() {
    super.initState();

    //* filter available dates only
    final validDates = widget.availableDates.where((d) => d.remaining > 0).toList();

    //* limit to 3 initially
    displayedDates = validDates.take(3).toList();

    availableDateSet = validDates.map((d) => d.date).toSet();

    //* Keep previously selected day if provided
    _selectedDay = widget.initialSelectedDay;
    _focusedDay = _selectedDay ?? DateTime.now();

    //* If the selected date was not in the top 3, ensure it appears
    if (_selectedDay != null &&
        !displayedDates.any((d) =>
            d.date.year == _selectedDay!.year &&
            d.date.month == _selectedDay!.month &&
            d.date.day == _selectedDay!.day)) {
      final selectedAvailable = validDates.firstWhere(
        (d) =>
            d.date.year == _selectedDay!.year &&
            d.date.month == _selectedDay!.month &&
            d.date.day == _selectedDay!.day,
        orElse: () => AvailableDate(id: 0, date: _selectedDay!, quota: 1, booked: 0),
      );

      displayedDates.insert(0, selectedAvailable);

      //* ensure only 3 remain
      if (displayedDates.length > 3) {
        displayedDates = displayedDates.sublist(0, 3);
      }
    }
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
          //* Header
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

          //* Calendar
          TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

            //* Only enable available dates
            enabledDayPredicate: (day) {
              final now = DateTime.now();
              final isPastOrToday =
                  day.isBefore(DateTime(now.year, now.month, now.day + 1));
              final isAvailable = availableDateSet.any((d) =>
                  d.year == day.year &&
                  d.month == day.month &&
                  d.day == day.day);
              return !isPastOrToday && isAvailable;
            },

            onDaySelected: (selectedDay, focusedDay) {
              final picked = widget.availableDates.firstWhere(
                (d) =>
                    d.date.year == selectedDay.year &&
                    d.date.month == selectedDay.month &&
                    d.date.day == selectedDay.day,
                orElse: () => AvailableDate(id: 0, date: selectedDay, quota: 1, booked: 0),
              );

              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;

                //* If picked date not in top 3, insert it dynamically
                final alreadyExists = displayedDates.any((d) =>
                    d.date.year == picked.date.year &&
                    d.date.month == picked.date.month &&
                    d.date.day == picked.date.day);

                if (!alreadyExists) {
                  displayedDates.insert(0, picked);

                  //* ensure only 3 remain after insertion
                  if (displayedDates.length > 3) {
                    displayedDates.removeLast();
                  }
                }
              });

              Navigator.pop(context, picked);
            },

            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),

            calendarStyle: CalendarStyle(
              isTodayHighlighted: true,
              todayDecoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.blue, //* selected date background
                shape: BoxShape.circle,
              ),
              selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              defaultTextStyle: const TextStyle(color: Colors.black),
              disabledTextStyle: TextStyle(color: Colors.grey.shade400),
            ),

            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final isAvailable = availableDateSet.any((d) =>
                    d.year == day.year &&
                    d.month == day.month &&
                    d.day == day.day);

                if (isAvailable) {
                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w500),
                      ),
                    ),
                  );
                }

                return null; //* use default
              },
            ),
          ),
        ],
      ),
    );
  }
}

//* Helper function to open modal
Future<AvailableDate?> openCalendarModal(
  BuildContext context,
  List<AvailableDate> availableDates, {
  DateTime? initialSelectedDay,
}) async {
  final selected = await showModalBottomSheet<AvailableDate>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => CalendarModal(
      availableDates: availableDates,
      initialSelectedDay: initialSelectedDay,
    ),
  );

  return selected; //* return it to the caller
}
