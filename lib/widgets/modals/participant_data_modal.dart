import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class ParticipantDataModal extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSave;
  final Destination destination;

  const ParticipantDataModal({super.key, this.initialData, required this.onSave, required this.destination});

  @override
  State<ParticipantDataModal> createState() => _ParticipantDataModalState();
}

class _ParticipantDataModalState extends State<ParticipantDataModal> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ktpController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String? gender;
  String? meetingPoint;

  bool get isFormValid =>
    nameController.text.isNotEmpty &&
    ktpController.text.isNotEmpty &&
    phoneController.text.isNotEmpty &&
    emailController.text.isNotEmpty &&
    gender != null &&
    meetingPoint != null;

  @override
  void initState() {
    super.initState();

    if (widget.initialData != null) {
      nameController.text = widget.initialData!["name"] ?? "";
      ktpController.text = widget.initialData!["noKtp"] ?? "";
      phoneController.text = widget.initialData!["phone"] ?? "";
      emailController.text = widget.initialData!["email"] ?? "";
      gender = widget.initialData!["gender"];
      meetingPoint = widget.initialData!["meetingPoint"];
    }

    //* Set default meeting point kalau hanya ada 1
    if (widget.destination.meetingPoints.length == 1) {
      final mp = widget.destination.meetingPoints.first;
      meetingPoint = "${mp.time} WIB - ${mp.location}";
    }

    nameController.addListener(_updateState);
    ktpController.addListener(_updateState);
    phoneController.addListener(_updateState);
    emailController.addListener(_updateState);
  }

  void _updateState() {
    setState(() {});
  }

  @override
  void dispose() {
    nameController.dispose();
    ktpController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                color: Colors.black54,
              ),
            ),
            Positioned(
              top: 20,
              left: 0,
              right: 0,
              bottom: 0,
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.88,
                minChildSize: 0.5,
                maxChildSize: 0.9,
                builder: (context, scrollController) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 35,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //* Close button & title
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.close, size: 28),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const Text(
                                "Data Peserta",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 40),
                            ],
                          ),
                          const SizedBox(height: 8),

                          //* Info box
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              "Data Anda digunakan hanya untuk administrasi dan pendataan selama perjalanan.",
                              style: TextStyle(fontSize: 13, color: Colors.black87),
                            ),
                          ),
                          const SizedBox(height: 16),

                          //* Form fields
                          _buildTextField(context, "Nama Lengkap", nameController, helper: "Pastikan sesuai dengan KTP"),
                          _buildNumberField(context, "Nomor KTP", ktpController, helper: "Diperuntukkan bagi keperluan pihak asuransi perjalanan"),
                          _buildDropdown(
                            "Jenis Kelamin",
                            ["Laki-laki", "Perempuan"],
                            value: gender == "male"
                                ? "Laki-laki"
                                : gender == "female"
                                    ? "Perempuan"
                                    : null,
                            onChanged: (val) {
                              setState(() {
                                if (val == "Laki-laki") {
                                  gender = "male";
                                } else if (val == "Perempuan") {
                                  gender = "female";
                                } else {
                                  gender = null;
                                }
                              });
                            },
                          ),
                          _buildNumberField(context, "Nomor Ponsel", phoneController),
                          _buildTextField(context, "Alamat Email", emailController),
                          _buildDropdown(
                            "Pilih lokasi meeting point",
                            widget.destination.meetingPoints
                                .map((mp) => "${mp.time} WIB - ${mp.location}")
                                .toList(),
                            value: meetingPoint,
                            onChanged: (val) {
                              setState(() => meetingPoint = val);
                            }
                          ),
                          const Text(
                            "Agar mudah, meeting point bisa disesuaikan dengan lokasi peserta yang paling dekat",
                            style: TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                          const SizedBox(height: 30),

                          //* Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isFormValid ? Colors.blue : Colors.grey,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: isFormValid
                                ? () {
                                    Navigator.pop(context, {
                                      "name": nameController.text,
                                      "noKtp": ktpController.text,
                                      "phone": phoneController.text,
                                      "email": emailController.text,
                                      "gender": gender,
                                      "meetingPoint": meetingPoint,
                                    });
                                  }
                                : null,
                              child: const Text(
                                "Tambahkan",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        )
      )
    );
  }

  //* Helper for TextField
  static Widget _buildTextField(
    BuildContext context,
    String hint,
    TextEditingController controller, {
    String? helper
    }) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade400),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.black),
                ),
              ),
            ),
            if (helper != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  helper,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
          ],
        ),
      ),
    );
  }

  //* Helper for Number Field
  static Widget _buildNumberField(
    BuildContext context,
    String hint,
    TextEditingController controller, {
    String? helper,
    IconData? icon,
    bool isNumber = true,
  }) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: isNumber
                  ? const TextInputType.numberWithOptions(decimal: false)
                  : TextInputType.text,
              inputFormatters: isNumber
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : [],
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade400),
                prefixIcon:
                    icon != null ? Icon(icon, color: Colors.grey.shade300) : null,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.black),
                ),
              ),
            ),
            if (helper != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  helper,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
          ],
        ),
      ),
    );
  }

  //* Helper for Dropdown
  static Widget _buildDropdown(
    String hint,
    List<String> options, {
    String? value,
    required ValueChanged<String?> onChanged
    }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black),
          ),
        ),
        hint: Text(hint, style: TextStyle(color: Colors.grey.shade400)),
        style: const TextStyle(fontSize: 14, color: Colors.black),
        items: options
          .map((value) => DropdownMenuItem(value: value, child: Text(value)))
          .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
