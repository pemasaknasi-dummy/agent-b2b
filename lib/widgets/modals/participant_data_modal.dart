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
  final TextEditingController dobController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String? gender;
  String? meetingPoint;
  int? meetingPointId;
  String? selectedDateIso;

  bool _isValidNik(String nik) {
    if (!RegExp(r'^\d{16}$').hasMatch(nik)) return false;

    return true;
  }

  bool _isValidPhone(String phone) {
    return RegExp(r'^\d{10,13}$').hasMatch(phone);
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );

    return emailRegex.hasMatch(email);
  }

  bool get isFormValid =>
    nameController.text.isNotEmpty &&
    _isValidNik(ktpController.text) &&
    dobController.text.isNotEmpty &&
    _isValidPhone(phoneController.text) &&
    _isValidEmail(emailController.text) &&
    gender != null &&
    meetingPointId != null;

  @override
  void initState() {
    super.initState();

    if (widget.initialData != null) {
      nameController.text = widget.initialData!["name"] ?? "";
      ktpController.text = widget.initialData!["noKtp"] ?? "";
      phoneController.text = widget.initialData!["phone"] ?? "";
      emailController.text = widget.initialData!["email"] ?? "";
      gender = widget.initialData!["gender"];
      meetingPointId = widget.initialData!["meetingPointId"];
      meetingPoint = widget.initialData!["meetingPoint"];

      //* CRITICAL: We need to format the initial `meetingPoint` state 
      //* based on the existence of time, just like we do in the dropdown.
      final initialMeetingPoint = widget.destination.destinationMeetingPoints
          .firstWhere(
            (mp) => mp.id == meetingPointId,
            //* FIXED: Changed to DestinationMeetingPoints
            orElse: () => DestinationMeetingPoints(id: -1, time: '', destinationId: -1, meetingPoint: null), 
          );
      
      if (initialMeetingPoint.id != -1) {
          //* Use the conditional formatter on the found object
          meetingPoint = _formatMeetingPoint(initialMeetingPoint);
      } else {
          //* Fallback if the MP is not found in the list, use the string directly
          meetingPoint = widget.initialData!["meetingPoint"];
      }

      //* Handle both UI and backend formats for DOB
      final dob = widget.initialData!["dateOfBirth"];
      if (dob != null && dob.toString().contains("T")) {
        final parsed = DateTime.tryParse(dob);
        if (parsed != null) {
          dobController.text =
              "${parsed.day}/${parsed.month}/${parsed.year}";
          selectedDateIso = parsed.toUtc().toIso8601String();
        }
      } else {
        dobController.text = dob ?? "";
      }
    }

    nameController.addListener(_updateState);
    ktpController.addListener(_updateState);
    dobController.addListener(_updateState);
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
    dobController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  String _formatMeetingPoint(DestinationMeetingPoints mp) {
    //* Safely get the location, providing a fallback if meetingPoint is null
    final location = mp.meetingPoint?.location ?? 'Lokasi tidak tersedia';
    
    //* Check if time is null or an empty string
    if (mp.time.isNotEmpty) {
      //* If time exists, display the full format: "HH:MM WIB - Location"
      return "${mp.time} WIB - $location";
    } else {
      //* If time is missing or empty, display only the location
      return location;
    }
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
        dobController.text = "${picked.day}/${picked.month}/${picked.year}";
        //* Save as ISO date only (yyyy-MM-dd)
        selectedDateIso =
            "${picked.toIso8601String().split('T').first}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          Divider(height: 1, color: Colors.grey.shade200),
          _buildScrollableContent(context),

          // Extra bottom padding for better scrolling
          const SizedBox(height: 35),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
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
    );
  }

  Widget _buildScrollableContent(BuildContext context) {
    return Flexible(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            _buildNumberField(
              context,
              "Nomor KTP",
              ktpController,
              isKtp: true,
              helper: "Diperuntukkan bagi keperluan pihak asuransi perjalanan"
            ),
            _buildDateField(),
            _buildDropdown(
              "Jenis Kelamin",
              ["Laki-laki", "Perempuan"],
              value: gender == "Male"
                  ? "Laki-laki"
                  : gender == "Female"
                      ? "Perempuan"
                      : null,
              onChanged: (val) {
                setState(() {
                  if (val == "Laki-laki") {
                    gender = "Male";
                  } else if (val == "Perempuan") {
                    gender = "Female";
                  } else {
                    gender = null;
                  }
                });
              },
            ),
            _buildNumberField(
              context,
              "Nomor Ponsel",
              phoneController,
              isPhone: true,
            ),
            _buildTextField(
              context,
              "Alamat Email",
              emailController,
              isEmail: true,
            ),
            _buildDropdown(
              "Pilih lokasi meeting point",
              widget.destination.destinationMeetingPoints
                  .map(_formatMeetingPoint)
                  .toList(),
              value: meetingPoint,
              onChanged: (val) {
                final selected = widget.destination.destinationMeetingPoints
                    .firstWhere((mp) => _formatMeetingPoint(mp) == val);
                setState(() {
                  meetingPointId = selected.id;
                  meetingPoint =
                      "${selected.time} WIB - ${selected.meetingPoint?.location}";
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
                        "dateOfBirth": selectedDateIso ?? dobController.text,
                        "phone": phoneController.text,
                        "email": emailController.text,
                        "gender": gender,
                        "meetingPointId": meetingPointId,
                        "meetingPoint": meetingPoint,
                      };
                      Navigator.pop(context, data);
                    }
                  : null,
                child: const Text(
                  "Tambahkan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),

            //* Keyboard safe spacing
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }

  //* Helper for TextField
  static Widget _buildTextField(
    BuildContext context,
    String label,
    TextEditingController controller, {
    String? helper,
    bool isEmail = false,
  }) {
    final isInvalidEmail = isEmail && controller.text.isNotEmpty &&
      !RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
          .hasMatch(controller.text);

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
                errorText: isInvalidEmail ? "Format email tidak valid" : null,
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
    bool isKtp = false,
    bool isPhone = false,
  }) {
    final isInvalid = isKtp && controller.text.isNotEmpty && !RegExp(r'^\d{16}$').hasMatch(controller.text);
    final isInvalidPhone = isPhone && controller.text.isNotEmpty && !RegExp(r'^\d{10,13}$').hasMatch(controller.text);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: false),
              inputFormatters: isKtp
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ]
                  : isPhone
                      ? [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(13),
                        ]
                      : [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(fontSize: 15, color: Colors.grey),
                errorText: isInvalid
                    ? "Nomor KTP harus 16 digit"
                    : isInvalidPhone
                        ? "Nomor handphone harus 10-13 digit"
                        : null,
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
    required ValueChanged<String?> onChanged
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
