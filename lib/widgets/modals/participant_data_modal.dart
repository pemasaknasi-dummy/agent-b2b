import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_buddies_apps/models/trip.dart';

class ParticipantCategory {
  final String customerType; // "ADULT", "CHILD", "FOREIGN", "FOREIGNCHILD"
  final String nationality; // "WNI" or "WNA"
  final String ageGroup; // "Dewasa" or "Anak-Anak (2-12)"
  final int price;

  const ParticipantCategory({
    required this.customerType,
    required this.nationality,
    required this.ageGroup,
    required this.price,
  });
}

class ParticipantDataModal extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSave;
  final Destination destination;
  final Trip trip;
  final int price;
  final bool isSimpleForm;
  final bool isPrivateTrip;

  const ParticipantDataModal({
    super.key,
    this.initialData,
    required this.onSave,
    required this.destination,
    required this.trip,
    required this.price,
    this.isSimpleForm = false,
    this.isPrivateTrip = false,
  });

  @override
  State<ParticipantDataModal> createState() => _ParticipantDataModalState();
}

class _ParticipantDataModalState extends State<ParticipantDataModal> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ktpController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final FocusNode nameFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode ktpFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode dateFocus = FocusNode();
  final FocusNode genderFocus = FocusNode();
  final FocusNode meepoFocus = FocusNode();

  String? gender;
  String? meetingPoint;
  int? meetingPointId;
  String? selectedDateIso;

  //* Add selected category state
  ParticipantCategory? selectedNationality;

  //* Statically define categories
  List<ParticipantCategory> get _allCategories {
    return [
      ParticipantCategory(
        customerType: "ADULT",
        nationality: "WNI",
        ageGroup: "Dewasa",
        price: widget.price,
      ),
      ParticipantCategory(
        customerType: "CHILD",
        nationality: "WNI",
        ageGroup: "Anak-Anak (0-2 Thn)",
        price: 0,
      ),
      ParticipantCategory(
        customerType: "FOREIGN",
        nationality: "WNA",
        ageGroup: "Dewasa",
        price: 0,
      ),
      ParticipantCategory(
        customerType: "FOREIGNCHILD",
        nationality: "WNA",
        ageGroup: "Anak-Anak (0-2 Thn)",
        price: 0,
      ),
    ];
  }

  List<ParticipantCategory> get _wniCategories =>
      _allCategories.where((c) => c.nationality == "WNI").toList();

  List<ParticipantCategory> get _wnaCategories =>
      _allCategories.where((c) => c.nationality == "WNA").toList();

  bool _isActiveCategory(ParticipantCategory cat) {
    return cat.customerType == "ADULT";
  }

  bool _isValidNik(String nik) {
    if (!RegExp(r'^([a-zA-Z0-9]{8,9}|[a-zA-Z0-9]{16})$').hasMatch(nik))
      return false;

    return true;
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );

    return emailRegex.hasMatch(email);
  }

  bool get isFormValid {
    if (widget.isSimpleForm) {
      return nameController.text.isNotEmpty;
    }

    final bool isKtpValid =
        ktpController.text.isEmpty || _isValidNik(ktpController.text);
    final bool isEmailValid =
        emailController.text.isEmpty || _isValidEmail(emailController.text);

    final baseValid =
        nameController.text.isNotEmpty &&
        phoneController.text.isNotEmpty &&
        isKtpValid &&
        isEmailValid;

    // Only require category selection if categories are available
    if (_allCategories.isNotEmpty) {
      return baseValid && selectedNationality != null;
    }

    return baseValid;
  }

  @override
  void initState() {
    super.initState();

    final adult = _allCategories.firstWhere(
      (c) => c.customerType == "ADULT",
      orElse: () => _allCategories.first,
    );

    selectedNationality = adult;

    if (widget.initialData != null) {
      nameController.text = widget.initialData!["name"] ?? "";
      String initialKtp = widget.initialData!["noKtp"] ?? "";
      if (initialKtp.startsWith("EMPTY-")) {
        initialKtp = "";
      }
      ktpController.text = initialKtp;
      phoneController.text = widget.initialData!["phone"] ?? "";
      emailController.text = widget.initialData!["email"] ?? "";
      gender = widget.initialData!["gender"];
      meetingPointId = widget.initialData!["meetingPointId"];
      meetingPoint = widget.initialData!["meetingPoint"];

      //* Restore selected category from cached data
      final cachedNationality = widget.initialData!["nationality"];
      final cachedAgeGroup = widget.initialData!["ageGroup"];
      if (cachedNationality != null && cachedAgeGroup != null) {
        final allCategories = [..._wniCategories, ..._wnaCategories];
        selectedNationality = allCategories.firstWhere(
          (c) =>
              c.nationality == cachedNationality &&
              c.ageGroup == cachedAgeGroup,
          orElse: () => _wniCategories.first,
        );
      }

      if (selectedNationality != null &&
          !_isActiveCategory(selectedNationality!)) {
        selectedNationality = null;
      }

      //* CRITICAL: We need to format the initial `meetingPoint` state
      //* based on the existence of time, just like we do in the dropdown.
      final initialMeetingPoint = widget.destination.destinationMeetingPoints
          .firstWhere(
            (mp) => mp.id == meetingPointId,
            //* FIXED: Changed to DestinationMeetingPoints
            orElse: () => DestinationMeetingPoints(
              id: -1,
              time: '',
              destinationId: -1,
              meetingPoint: null,
            ),
          );

      if (initialMeetingPoint.id != -1) {
        //* Use the conditional formatter on the found object
        meetingPoint = _formatMeetingPoint(initialMeetingPoint);
      } else {
        //* Fallback if the MP is not found in the list, use the string directly
        meetingPoint = widget.initialData!["meetingPoint"];
      }

      //* Handle both UI and backend formats for DOB
      final rawDob = widget.initialData!["dateOfBirth"].toString();
      if (widget.initialData!["dateOfBirth"] != null &&
          widget.initialData!["dateOfBirth"].toString().isNotEmpty) {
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
    }

    nameController.addListener(_updateState);
    ktpController.addListener(_updateState);
    dobController.addListener(_updateState);
    phoneController.addListener(_updateState);
    emailController.addListener(_updateState);
  }

  @override
  void dispose() {
    nameController.dispose();
    ktpController.dispose();
    dobController.dispose();
    phoneController.dispose();
    emailController.dispose();

    nameFocus.dispose();
    emailFocus.dispose();
    ktpFocus.dispose();
    phoneFocus.dispose();
    dateFocus.dispose();
    genderFocus.dispose();
    meepoFocus.dispose();
    super.dispose();
  }

  void _updateState() {
    setState(() {});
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
        dobController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
        //* Save as ISO date only (yyyy-MM-dd)
        selectedDateIso = picked.toIso8601String().split('T').first;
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
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    color: Color(0xFF998000),
                    size: 25,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Data pribadimu dienkripsi dan hanya digunakan untuk keperluan pemesanan tiket, manifest perjalanan, dan asuransi",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF998000),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            //* Kategori Peserta fields
            // _buildParticipantCategory(),
            // const SizedBox(height: 16),

            //* Form fields
            _buildTextField(
              "Nama Lengkap",
              nameController,
              nameFocus,
              helper: "Pastikan sesuai dengan KTP",
              isMandatory: true,
            ),
            const SizedBox(height: 10),

            if (!widget.isSimpleForm) ...[
              _buildNumberField(
                "Nomor KTP/KIA/Passport",
                ktpController,
                ktpFocus,
                isKtp: true,
                helper:
                    "Diperuntukkan bagi keperluan pihak asuransi perjalanan",
              ),
              const SizedBox(height: 10),

              _buildDateField(dateFocus),
              const SizedBox(height: 10),

              _buildDropdown(
                "Jenis Kelamin",
                ["Laki-laki", "Perempuan"],
                genderFocus,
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
              const SizedBox(height: 10),

              _buildNumberField(
                "Nomor WhatsApp",
                phoneController,
                phoneFocus,
                isPhone: true,
                isMandatory: true,
              ),
              const SizedBox(height: 10),

              _buildTextField(
                "Alamat Email",
                emailController,
                emailFocus,
                isEmail: true,
              ),
              const SizedBox(height: 10),

              _buildDropdown(
                "Meeting Point",
                widget.destination.destinationMeetingPoints
                    .map(_formatMeetingPoint)
                    .toList(),
                meepoFocus,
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
            ] else
              const SizedBox(height: 20),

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
                          "noKtp":
                              (widget.isPrivateTrip &&
                                  ktpController.text.isEmpty)
                              ? "EMPTY-${DateTime.now().millisecondsSinceEpoch}"
                              : ktpController.text,
                          "dateOfBirth": selectedDateIso ?? dobController.text,
                          "phone": phoneController.text,
                          "email": emailController.text,
                          "gender": gender,
                          "meetingPointId": meetingPointId,
                          "meetingPoint": meetingPoint,
                          // "customerType": selectedNationality?.customerType,
                          // "nationality": selectedNationality?.nationality,
                          // "ageGroup": selectedNationality?.ageGroup,
                          // "categoryPrice": selectedNationality?.price,
                        };
                        Navigator.pop(context, data);
                      }
                    : null,
                child: const Text(
                  "Tambahkan",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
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

  //* Participant Category Section
  // Widget _buildParticipantCategory() {
  //   //* Show a loading/empty state if tripPrices hasn't loaded yet
  //   if (_allCategories.isEmpty) {
  //     return const SizedBox.shrink();
  //   }

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const Text(
  //         "Kategori Peserta",
  //         style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  //       ),
  //       const SizedBox(height: 10),

  //       //* WNI group — only shown if there are WNI prices
  //       if (_wniCategories.isNotEmpty) ...[
  //         const Text(
  //           "Warga Negara Indonesia (WNI)",
  //           style: TextStyle(fontSize: 13, color: Colors.black87),
  //         ),
  //         const SizedBox(height: 8),
  //         Row(
  //           children: _wniCategories.map((cat) {
  //             final isLast = cat == _wniCategories.last;
  //             return Expanded(
  //               child: Padding(
  //                 padding: EdgeInsets.only(right: isLast ? 0 : 8),
  //                 child: _buildCategoryCard(cat),
  //               ),
  //             );
  //           }).toList(),
  //         ),
  //         const SizedBox(height: 12),
  //       ],

  //       //* WNA group — only shown if there are WNA prices
  //       if (_wnaCategories.isNotEmpty) ...[
  //         const Text(
  //           "Warga Negara Asing (WNA)",
  //           style: TextStyle(fontSize: 13, color: Colors.black87),
  //         ),
  //         const SizedBox(height: 8),
  //         Row(
  //           children: _wnaCategories.map((cat) {
  //             final isLast = cat == _wnaCategories.last;
  //             return Expanded(
  //               child: Padding(
  //                 padding: EdgeInsets.only(right: isLast ? 0 : 8),
  //                 child: _buildCategoryCard(cat),
  //               ),
  //             );
  //           }).toList(),
  //         ),
  //       ],
  //     ],
  //   );
  // }

  //* Individual category radio card
  // Widget _buildCategoryCard(ParticipantCategory cat) {
  //   final isSelected = selectedNationality?.customerType == cat.customerType;
  //   final isEnabled = _isActiveCategory(cat);
  //   final priceText = isEnabled ? Formatter.formatPrice(widget.price) : "-";

  //   return GestureDetector(
  //     onTap: isEnabled
  //         ? () => setState(() => selectedNationality = cat)
  //         : null,
  //     child: AnimatedContainer(
  //       duration: const Duration(milliseconds: 150),
  //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  //       decoration: BoxDecoration(
  //         color: isEnabled ? Colors.white : Colors.grey.shade100,
  //         borderRadius: BorderRadius.circular(10),
  //         border: Border.all(
  //           color: isSelected
  //               ? Colors.blue
  //               : Colors.grey.shade300,
  //         ),
  //       ),
  //       child: Row(
  //         crossAxisAlignment: CrossAxisAlignment.center,
  //         children: [
  //           //* Radio circle
  //           Container(
  //             width: 20,
  //             height: 20,
  //             margin: const EdgeInsets.only(top: 2),
  //             decoration: BoxDecoration(
  //               shape: BoxShape.circle,
  //               border: Border.all(
  //                 color: isEnabled
  //                     ? (isSelected
  //                         ? Colors.blue
  //                         : Colors.grey.shade400)
  //                     : Colors.grey.shade300,
  //                 width: 2,
  //               ),
  //             ),
  //             child: isSelected && isEnabled
  //                 ? Center(
  //                     child: Container(
  //                       width: 10,
  //                       height: 10,
  //                       decoration: const BoxDecoration(
  //                         color: Colors.blue,
  //                         shape: BoxShape.circle,
  //                       ),
  //                     ),
  //                   )
  //                 : null,
  //           ),
  //           const SizedBox(width: 8),

  //           //* Label and price
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   cat.ageGroup,
  //                   style: TextStyle(
  //                     fontSize: 11,
  //                     fontWeight: FontWeight.w500,
  //                     color: isEnabled ? Colors.black : Colors.grey,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 2),
  //                 Text(
  //                   priceText,
  //                   style: TextStyle(
  //                     fontSize: 12,
  //                     fontWeight: FontWeight.bold,
  //                     color: isEnabled ? Colors.black : Colors.grey,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildLabel(String text, bool isFocused, bool isMandatory) {
    return Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 14,
          color: isFocused ? const Color(0xFF1976D2) : Colors.grey,
        ),
        children: [
          if (isMandatory)
            const TextSpan(
              text: '*',
              style: TextStyle(color: Colors.red),
            ),
          if (!isMandatory)
            const TextSpan(
              text: ' (Opsional)',
              style: TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  //* Helper for TextField
  Widget _buildTextField(
    String label,
    TextEditingController controller,
    FocusNode focusNode, {
    String? helper,
    bool isEmail = false,
    bool isMandatory = false,
  }) {
    final isFocused = focusNode.hasFocus;
    final isInvalidEmail =
        isEmail &&
        controller.text.isNotEmpty &&
        !RegExp(
          r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
        ).hasMatch(controller.text);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              label: _buildLabel(label, isFocused, isMandatory),
              floatingLabelStyle: TextStyle(
                fontSize: 15,
                color: Color(0xFF1976D2),
              ),
              filled: true,
              fillColor: isFocused ? Colors.white : Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: isFocused
                    ? BorderSide(color: Colors.grey.shade300)
                    : BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              errorText: isInvalidEmail ? "Format email tidak valid" : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 16,
              ),
            ),
          ),

          if (helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(
                helper,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ),
        ],
      ),
    );
  }

  //* Helper for Number Field
  Widget _buildNumberField(
    String label,
    TextEditingController controller,
    FocusNode focusNode, {
    String? helper,
    IconData? icon,
    bool isKtp = false,
    bool isPhone = false,
    bool isMandatory = false,
  }) {
    final isFocused = focusNode.hasFocus;
    final isInvalid =
        isKtp &&
        controller.text.isNotEmpty &&
        !RegExp(
          r'^([a-zA-Z0-9]{8,9}|[a-zA-Z0-9]{16})$',
        ).hasMatch(controller.text);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: const TextInputType.numberWithOptions(decimal: false),
            inputFormatters: isKtp
                ? [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                    LengthLimitingTextInputFormatter(16),
                  ]
                : isPhone
                ? [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(13),
                  ]
                : [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              label: _buildLabel(label, isFocused, isMandatory),
              floatingLabelStyle: TextStyle(
                fontSize: 15,
                color: Color(0xFF1976D2),
              ),
              filled: true,
              fillColor: isFocused ? Colors.white : Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: isFocused
                    ? BorderSide(color: Colors.grey.shade300)
                    : BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              prefixIcon: icon != null
                  ? Icon(icon, color: Colors.grey.shade300)
                  : null,
              errorText: isInvalid
                  ? "Minimal Passport 8 digit, KTP/KIA 16 digit"
                  : null,
            ),
          ),
          if (helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(
                helper,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ),
        ],
      ),
    );
  }

  //* Special Date Picker field
  Widget _buildDateField(FocusNode focusNode) {
    final isFocused = focusNode.hasFocus;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: dobController,
        readOnly: true,
        onTap: _pickDate,
        decoration: InputDecoration(
          label: _buildLabel("Tanggal Lahir", isFocused, false),
          floatingLabelStyle: TextStyle(fontSize: 15, color: Color(0xFF1976D2)),
          filled: true,
          fillColor: isFocused ? Colors.white : Colors.grey.shade100,
          prefixIcon: Icon(Icons.calendar_today),
          prefixIconColor: Colors.grey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: isFocused
                ? BorderSide(color: Colors.grey.shade300)
                : BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  //* Helper for Dropdown
  Widget _buildDropdown(
    String label,
    List<String> options,
    FocusNode focusNode, {
    String? value,
    required ValueChanged<String?> onChanged,
    bool isMandatory = false,
  }) {
    final isFocused = focusNode.hasFocus;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: options.contains(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(
          label: _buildLabel(label, isFocused, isMandatory),
          floatingLabelStyle: TextStyle(fontSize: 15, color: Color(0xFF1976D2)),
          filled: true,
          fillColor: isFocused ? Colors.white : Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: isFocused
                ? BorderSide(color: Colors.grey.shade300)
                : BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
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
