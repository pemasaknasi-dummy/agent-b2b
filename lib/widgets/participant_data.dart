import 'package:flutter/material.dart';

class ParticipantData extends StatefulWidget {
  final List<Map<String, dynamic>> participants;

  const ParticipantData({super.key, required this.participants});

  @override
  State<ParticipantData> createState() => _ParticipantDataState();
}

class _ParticipantDataState extends State<ParticipantData> {
  bool _expanded = false;

  bool _isValidParticipant(Map<String, dynamic> p) {
    //* Participant considered valid if at least one of these is filled
    return (p["name"]?.toString().trim().isNotEmpty ?? false) ||
           (p["phone"]?.toString().trim().isNotEmpty ?? false) ||
           (p["email"]?.toString().trim().isNotEmpty ?? false);
  }

  @override
  Widget build(BuildContext context) {
    //* Filter valid participants
    final validParticipants =
        widget.participants.where((p) => _isValidParticipant(p)).toList();

    //* Show only 2 participants if not expanded
    final visibleParticipants =
        _expanded ? validParticipants : validParticipants.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 16, top: 16, right: 16),
            child: const Text(
              "Daftar Peserta",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),

          //* Participant List
          Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
            ),
            child: Column(
              children: List.generate(visibleParticipants.length, (index) {
                final p = visibleParticipants[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p["name"] ?? "-",
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  (p["meetingPoint"] != null && p["meetingPoint"] != "-")
                                      ? "${p["meetingPoint"] ?? "-"}"
                                      : "-",
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.phone_outlined,
                                  size: 16),
                              const SizedBox(width: 6),
                              Text(
                                p["phone"] ?? "-",
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.email_outlined,
                                  size: 16),
                              const SizedBox(width: 6),
                              Text(
                                p["email"] ?? "-",
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (index != visibleParticipants.length - 1)
                      const Divider(height: 1),
                  ],
                );
              }),
            ),
          ),

          //* Expand / Collapse Button
          if (widget.participants.length > 2)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                child: Text(
                  _expanded ? "Sembunyikan" : "Peserta Lainnya",
                  style: const TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w300),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
