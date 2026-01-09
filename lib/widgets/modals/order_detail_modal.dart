import 'dart:convert';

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
  int? _userId;
  bool isUpdating = false;
  bool isLoading = true;

  bool get isFormValid =>
    nameController.text.isNotEmpty &&
    ktpController.text.isNotEmpty &&
    dobController.text.isNotEmpty &&
    phoneController.text.isNotEmpty &&
    emailController.text.isNotEmpty &&
    gender != null;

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
      _userId = prefs.getInt("userId");
      final token = prefs.getString("auth_token");

      if (_userId == null || token == null || token.isEmpty) {
        print("No valid userId or token found");
        return;
      }

      final user = await ApiService.get("/users/$_userId");

      if (user.statusCode == 200) {
        final data = json.decode(user.body);
        setState(() {
          nameController.text = data["name"] ?? "";
          emailController.text = data["email"] ?? "";
          phoneController.text = data["phone"] ?? "";
          ktpController.text = data["noKtp"] ?? "";

          //* Handle both "YYYY-MM-DD" or "DD/MM/YYYY" formats safely
          final rawDob = data["dateOfBirth"].toString();
          if (data["dateOfBirth"] != null && data["dateOfBirth"].toString().isNotEmpty) {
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
          gender = data["gender"] ?? "";
        });
      } else {
        print("No user data found");
      }
    } catch (e) {
      print("Failed to fetch user data: $e");
    }
  }

  Future<void> _updateUserProfile() async {
    setState(() {
      isUpdating = true;
    });

    try {
      setState(() => isLoading = true);

      //* Convert date from DD/MM/YYYY to YYYY-MM-DD for API
      String formattedDate = dobController.text;
      if (dobController.text.contains('/')) {
        final parts = dobController.text.split('/');
        if (parts.length == 3) {
          formattedDate = "${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}";
        }
      }

      final updateData = {
        "name": nameController.text,
        "noKtp": ktpController.text,
        "dateOfBirth": formattedDate,
        "phone": phoneController.text,
        "email": emailController.text,
        "gender": gender,
      };

      final response = await ApiService.put("/users/$_userId", updateData);
        
        //* Prepare data for order
        final orderData = {
          "name": nameController.text,
          "noKtp": ktpController.text,
          "dateOfBirth": dobController.text,
          "phone": phoneController.text,
          "email": emailController.text,
          "gender": gender,
        };

        widget.onSave(orderData);
        
        if (response.statusCode == 200) {
          setState(() {
            isUpdating = false;
            isLoading = false;
          });

          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Data berhasil disimpan"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text("Gagal memperbarui profil (${response.statusCode})"),
            ),
          );
        }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Failed to update user profile: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal memperbarui profil: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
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
                          _buildNumberField(context, "Nomor Ponsel", phoneController),
                          _buildTextField(context, "Alamat Email", emailController),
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
                              onPressed: (isFormValid && !isUpdating)
                                ? _updateUserProfile
                                : null,
                              child: isUpdating
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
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
    return Padding(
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
    return Padding(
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
