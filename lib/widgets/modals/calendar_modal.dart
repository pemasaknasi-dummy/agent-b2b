import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class CalendarModal extends StatefulWidget {
  final List<AvailableDate> availableDates;
  final DateTime? initialSelectedDay;

  const CalendarModal({
    super.key,
    required this.availableDates,
    this.initialSelectedDay,
  });

  @override
  State<CalendarModal> createState() => _CalendarModalState();
}

class _CalendarModalState extends State<CalendarModal> {
  late DateTime _focusedDay;
  late DateTime? _selectedDay;
  late Set<DateTime> availableDateSet;

  @override
  void initState() {
    super.initState();
    availableDateSet = widget.availableDates.map((d) => d.date).toSet();
    _selectedDay = widget.initialSelectedDay;
    _focusedDay = _selectedDay ?? DateTime.now();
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

            //* Only allow days that exist in availableDates
            enabledDayPredicate: (day) {
              final now = DateTime.now();
              final isPast = day.isBefore(DateTime(now.year, now.month, now.day));
              final isListed = availableDateSet.any((d) =>
                  d.year == day.year &&
                  d.month == day.month &&
                  d.day == day.day);
              return !isPast && isListed; // only clickable if in availableDates
            },

            onDaySelected: (selectedDay, focusedDay) {
              final picked = widget.availableDates.firstWhere(
                (d) =>
                    d.date.year == selectedDay.year &&
                    d.date.month == selectedDay.month &&
                    d.date.day == selectedDay.day,
                orElse: () =>
                    AvailableDate(id: 0, date: selectedDay, quota: 0, remaining: 0),
              );

              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              //* Return even if remaining == 0 (red)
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
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              disabledTextStyle: TextStyle(color: Colors.grey.shade400),
            ),

            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final now = DateTime.now();
                final isPast = day.isBefore(DateTime(now.year, now.month, now.day));
                if (isPast) return const SizedBox.shrink();

                final available = widget.availableDates.firstWhere(
                  (d) =>
                      d.date.year == day.year &&
                      d.date.month == day.month &&
                      d.date.day == day.day,
                  orElse: () =>
                      AvailableDate(id: 0, date: day, quota: 0, remaining: 0),
                );

                final isListed = availableDateSet.contains(day);
                final remaining = available.remaining;
                final isAvailable = remaining > 0;
                final isFull = remaining == 0 && isListed;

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
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }

                if (isFull) {
                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }

                if (!isListed) {
                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }

                return null;
              },
            ),
          ),
          SizedBox(height: 50),
        ],
      ),
    );
  }
}

//* Helper to open modal
Future<AvailableDate?> openCalendarModal(
  BuildContext context,
  List<AvailableDate> availableDates, {
  DateTime? initialSelectedDay,
}) async {
  return await showModalBottomSheet<AvailableDate>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => CalendarModal(
      availableDates: availableDates,
      initialSelectedDay: initialSelectedDay,
    ),
  );
}
