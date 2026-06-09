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
    final validParticipants = widget.participants.where((p) => _isValidParticipant(p)).toList();

    //* Show only 2 participants if not expanded
    final visibleParticipants = _expanded ? validParticipants : validParticipants.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 16, top: 16, right: 16, bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Text(
              "Daftar Peserta",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 5),

          //* Participant cards
          ...List.generate(visibleParticipants.length, (index) {
            final p = visibleParticipants[index];
            return Padding(
              padding: EdgeInsets.fromLTRB(
                0,
                0,
                0,
                index == visibleParticipants.length - 1 ? 5 : 5,
              ),
              child: _buildParticipantCard(p),
            );
          }),

          //* Expand / Collapse button
          if (validParticipants.length > 2)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Color(0XFF25A6DD),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(side: BorderSide.none),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(
                    _expanded ? "Sembunyikan" : "Peserta Lainnya",
                    style: TextStyle(
                      color: Color(0XFF25A6DD),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildParticipantCard(Map<String, dynamic> p) {
    final String name = p["name"] ?? "-";
    final String email =
        (p["email"] == null || p["email"].toString().trim().isEmpty)
            ? "-"
            : p["email"];
    final String phone = _formatPhone(p["phone"]?.toString() ?? "-");
    // final String category = _buildCategory(p);
    final String meetingPoint = _extractMeetingPointName(
        p["meetingPoint"]?.toString() ?? "-");
 
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //* Avatar + Name row
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EFF6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person,
                  size: 22,
                  color: Color(0xFF1B75BC),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
 
          const SizedBox(height: 12),
 
          //* Info grid — 2 columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //* Left column: email + phone
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoCell(Icons.email_outlined, email),
                    const SizedBox(height: 6),
                    _infoCell(Icons.phone_outlined, phone),
                  ],
                ),
              ),
 
              //* Right column: category + meeting point
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // _infoCell(Icons.flag_circle_outlined, category),
                    // const SizedBox(height: 6),
                    _infoCell(Icons.location_on_outlined, meetingPoint),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
 
  Widget _infoCell(IconData icon, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ),
      ],
    );
  }
 
  // String _buildCategory(Map<String, dynamic> p) {
  //   final ageGroup = p["ageGroup"]?.toString();
  //   final nationality = p["nationality"]?.toString();
  //   if (ageGroup != null && nationality != null) {
  //     return "$ageGroup ($nationality)";
  //   }
  //   if (ageGroup != null) return ageGroup;
  //   return "-";
  // }
 
  String _extractMeetingPointName(String raw) {
    if (raw == "-" || raw.isEmpty) return "-";
    final idx = raw.indexOf(" - ");
    if (idx != -1) return raw.substring(idx + 3).trim();
    return raw;
  }
 
  String _formatPhone(String raw) {
    if (raw == "-" || raw.isEmpty) return "-";
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return raw;
 
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
