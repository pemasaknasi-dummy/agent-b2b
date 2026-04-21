import 'package:flutter/material.dart';

enum TripAssignmentStatus { pending, accepted, rejected }

class AffiliateTripAssign extends StatefulWidget {
  const AffiliateTripAssign({super.key});

  @override
  State<AffiliateTripAssign> createState() => _TripAssignmentPageState();
}

class _TripAssignmentPageState extends State<AffiliateTripAssign> {
  final List<Map<String, dynamic>> _trips = [
    {
      'title': 'Open Trip Labuan Bajo 3D2N',
      'image': 'assets/trip_labuan_bajo.webp',
      'status': TripAssignmentStatus.pending,
    },
    {
      'title': 'Open Trip Labuan Bajo 3D2N',
      'image': 'assets/trip_labuan_bajo.webp',
      'status': TripAssignmentStatus.pending,
    },
    {
      'title': 'Open Trip Labuan Bajo 3D2N',
      'image': 'assets/trip_labuan_bajo.webp',
      'status': TripAssignmentStatus.pending,
    },
  ];

  void _updateStatus(int index, TripAssignmentStatus status) {
    setState(() => _trips[index]['status'] = status);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Trip Assignment",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade300, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Daftar trip kamu dari Travel Buddies",
              style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            ..._trips.asMap().entries.map(
              (entry) => _buildTripCard(entry.key, entry.value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripCard(int index, Map<String, dynamic> trip) {
    final status = trip['status'] as TripAssignmentStatus;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Trip image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 90,
              height: 70,
              color: Colors.grey.shade300,
              child: Image.asset(
                trip['image'],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade300,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Title + buttons
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip['title'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildTerimaButton(index, status),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTolakButton(index, status),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerimaButton(int index, TripAssignmentStatus status) {
    final isAccepted = status == TripAssignmentStatus.accepted;
    final isDisabled = status == TripAssignmentStatus.rejected;

    return OutlinedButton(
      onPressed: isDisabled ? null : () => _updateStatus(index, TripAssignmentStatus.accepted),
      style: OutlinedButton.styleFrom(
        backgroundColor: isAccepted
            ? Color(0xFF0096F3)
            : Colors.transparent,
        side: BorderSide(
          color: isDisabled
              ? Colors.grey.shade300
              : isAccepted
                  ? Color(0xFF0096F3)
                  : Color(0xFF0096F3),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        isAccepted ? "Diterima" : "Terima",
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDisabled
              ? Colors.grey.shade400
              : isAccepted
                  ? Colors.white
                  : Color(0xFF0096F3),
        ),
      ),
    );
  }

  Widget _buildTolakButton(int index, TripAssignmentStatus status) {
    final isRejected = status == TripAssignmentStatus.rejected;
    final isDisabled = status == TripAssignmentStatus.accepted;

    return OutlinedButton(
      onPressed: isDisabled ? null : () => _updateStatus(index, TripAssignmentStatus.rejected),
      style: OutlinedButton.styleFrom(
        backgroundColor: isRejected ? Colors.red : Colors.transparent,
        side: BorderSide(
          color: isDisabled
              ? Colors.grey.shade300
              : isRejected
                  ? Colors.red
                  : const Color(0xFFFFCDD2),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        isRejected ? "Ditolak" : "Tolak",
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDisabled
              ? Colors.grey.shade400
              : isRejected
                  ? Colors.white
                  : Colors.red,
        ),
      ),
    );
  }
}