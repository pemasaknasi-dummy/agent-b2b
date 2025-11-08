import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/models/trip.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class OrderDetailModal extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSave;
  final Destination destination;

  const OrderDetailModal({super.key, this.initialData, required this.onSave, required this.destination});

  @override
  State<OrderDetailModal> createState() => _OrderDetailModalState();
}

class _OrderDetailModalState extends State<OrderDetailModal> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ktpController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  DestinationMeetingPoints? selectedMeetingPoint;
  String? gender;
  String? meetingPoint;
  int? meetingPointId;

  bool get isFormValid =>
    nameController.text.isNotEmpty &&
    ktpController.text.isNotEmpty &&
    dobController.text.isNotEmpty &&
    phoneController.text.isNotEmpty &&
    emailController.text.isNotEmpty &&
    gender != null &&
    meetingPointId != null;

  @override
  void initState() {
    super.initState();

    if (widget.initialData != null) {
      nameController.text = widget.initialData!["name"] ?? "";
      ktpController.text = widget.initialData!["noKtp"] ?? "";
      dobController.text = widget.initialData!["dateOfBirth"] ?? "";
      phoneController.text = widget.initialData!["phone"] ?? "";
      emailController.text = widget.initialData!["email"] ?? "";
      gender = widget.initialData!["gender"];
      meetingPointId = widget.initialData!["meetingPointId"];
      meetingPoint = widget.initialData!["meetingPoint"];
    }

    //* Set default meeting point kalau hanya ada 1
    // if (widget.destination.destinationMeetingPoints.length == 1) {
    //   final mp = widget.destination.destinationMeetingPoints.first;
    //   meetingPointId = mp.id;
    //   meetingPoint = "${mp.time} WIB - ${mp.meetingPoint?.location}";
    // }

    _fetchUserData();

    nameController.addListener(_updateState);
    ktpController.addListener(_updateState);
    dobController.addListener(_updateState);
    phoneController.addListener(_updateState);
    emailController.addListener(_updateState);
  }

  Future<void> _fetchUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("userId");
      final token = prefs.getString("auth_token");

      if (userId == null || token == null || token.isEmpty) {
        print("No valid userId or token found");
        return;
      }

      final user = await ApiService.getCurrentUser(userId);

      if (user != null) {
        setState(() {
          nameController.text = user["name"] ?? "";
          emailController.text = user["email"] ?? "";
          phoneController.text = user["phone"] ?? "";
          ktpController.text = user["noKtp"] ?? "";

          //* Handle both "YYYY-MM-DD" or "DD/MM/YYYY" formats safely
          final rawDob = user["dateOfBirth"].toString();
          if (user["dateOfBirth"] != null && user["dateOfBirth"].toString().isNotEmpty) {
            DateTime? dob;
            if (rawDob.contains('-')) {
              dob = DateTime.tryParse(rawDob);
            } else if (rawDob.contains('/')) {
              final parts = rawDob.split('/');
              if (parts.length == 3) {
                final day = int.tryParse(parts[0]);
                final month = int.tryParse(parts[1]);
                final year = int.tryParse(parts[2]);
                if (day != null && month != null && year != null) {
                  dob = DateTime(year, month, day);
                }
              }
            }

            if (dob != null) {
              dobController.text =
                  "${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.year}";
            }
          }
          gender = user["gender"] ?? "";
        });
      } else {
        print("No user data found");
      }
    } catch (e) {
      print("Failed to fetch user data: $e");
    }
  }

  void _updateState() {
    setState(() {});
  }

  @override
  void dispose() {
    nameController.dispose();
    ktpController.dispose();
    dobController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dobController.text =
            "${picked.day}/${picked.month}/${picked.year}";
      });
    }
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
                                "Data Pemesan",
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
                          _buildDateField(),
                          _buildDropdown(
                            "Jenis Kelamin",
                            ["Laki - Laki", "Perempuan"],
                            value: gender,
                            onChanged: (val) {
                              setState(() {
                                gender = val;
                              });
                            },
                          ),
                          _buildNumberField(context, "Nomor Ponsel", phoneController),
                          _buildTextField(context, "Alamat Email", emailController),
                          _buildDropdown(
                            "Pilih lokasi meeting point",
                            widget.destination.destinationMeetingPoints
                                .map((mp) => "${mp.time} WIB - ${mp.meetingPoint?.location}")
                                .toList(),
                            value: meetingPoint,
                            onChanged: (val) {
                              final selected = widget.destination.destinationMeetingPoints
                                  .firstWhere((mp) =>
                                      "${mp.time} WIB - ${mp.meetingPoint?.location}" ==
                                      val);
                              setState(() {
                                meetingPoint = val;
                                meetingPointId = selected.id;
                                selectedMeetingPoint = selected;
                              });
                            },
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
                                    final data = {
                                      "name": nameController.text,
                                      "noKtp": ktpController.text,
                                      "dateOfBirth": dobController.text,
                                      "phone": phoneController.text,
                                      "email": emailController.text,
                                      "gender": gender,
                                      "meetingPoint": selectedMeetingPoint?.meetingPoint?.location,
                                      "meetingPointTime": selectedMeetingPoint?.time,
                                      "meetingPointId": selectedMeetingPoint?.id,
                                    };

                                    widget.onSave(data);
                                    Navigator.pop(context);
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
      ),
    );
  }

  //* Helper for TextField
  static Widget _buildTextField(
    BuildContext context,
    String label,
    TextEditingController controller,{
    String? helper,
    IconData? icon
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
                labelText: label,
                labelStyle: TextStyle(fontSize: 15, color: Colors.grey),
                prefixIcon: icon != null ? Icon(icon, color: Colors.grey.shade300) : null,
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
    String label,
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
                  ? TextInputType.number
                  : TextInputType.text,
              textInputAction: TextInputAction.done,
              inputFormatters: isNumber
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : [],
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(fontSize: 15, color: Colors.grey),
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

  //* Special Date Picker field
  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: dobController,
        readOnly: true,
        onTap: _pickDate,
        decoration: InputDecoration(
          labelText: "Tanggal Lahir",
          labelStyle: TextStyle(fontSize: 15, color: Colors.grey),
          prefixIcon: const Icon(Icons.calendar_today, color: Colors.grey),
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
    );
  }

  //* Helper for Dropdown
  static Widget _buildDropdown(
    String label,
    List<String> options, {
    String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 15, color: Colors.grey),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black),
          ),
        ),
        items: options
          .map((value) => DropdownMenuItem(value: value, child: Text(value)))
          .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
