import 'package:flutter/material.dart';

class ParticipantData extends StatefulWidget {
  const ParticipantData({super.key});

  @override
  State<ParticipantData> createState() => _ParticipantDataState();
}

class _ParticipantDataState extends State<ParticipantData> {
  bool _expanded = false;

  final List<Map<String, String>> participants = [
    {
      "name": "John Doe",
      "time": "20:00 WIB - Jakarta, Halte Stasiun Cawang Atas.",
      "phone": "+5537771161121",
      "email": "valerie_hansen@yahoo.com"
    },
    {
      "name": "Margie Mckinney",
      "time": "20:00 WIB - Jakarta, Halte Stasiun Cawang Atas.",
      "phone": "+5537771161121",
      "email": "valerie_hansen@yahoo.com"
    },
    {
      "name": "Rosemarie Bowman",
      "time": "20:00 WIB - Jakarta, Halte Stasiun Cawang Atas.",
      "phone": "+64245455636",
      "email": "ida_marquez@gmail.com"
    },
    {
      "name": "Ellen West",
      "time": "20:00 WIB - Jakarta, Halte Stasiun Cawang Atas.",
      "phone": "+3450804049820",
      "email": "rufus_gilbert@icloud.com"
    },
    {
      "name": "Muriel Miller",
      "time": "20:00 WIB - Jakarta, Halte Stasiun Cawang Atas.",
      "phone": "+3450804049820",
      "email": "ed_welch@yahoo.com"
    },
  ];

  @override
  Widget build(BuildContext context) {
    //* If not expanded, show only first 2
    final visibleParticipants =
        _expanded ? participants : participants.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p["name"]!,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(p["time"]!, style: const TextStyle(fontSize: 13)),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(p["phone"]!, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.email, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(p["email"]!, style: const TextStyle(fontSize: 13)),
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
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                )
              ),
              onPressed: () {
                setState(() {
                  _expanded = !_expanded;
                });
              },
              child: Text(
                _expanded ? "Sembunyikan" : "Peserta Lainnya",
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w300
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
