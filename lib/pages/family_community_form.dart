import 'package:flutter/material.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class FamilyCommunityForm extends StatefulWidget {
  const FamilyCommunityForm({super.key});

  @override
  State<FamilyCommunityForm> createState() => _FamilyCommunityFormState();
}

class _FamilyCommunityFormState extends State<FamilyCommunityForm> {
  final _formKey = GlobalKey<FormState>();

  //* Controllers
  final nameController = TextEditingController();
  final whatsappController = TextEditingController();
  final destinationController = TextEditingController();
  final dateController = TextEditingController();
  final totalParticipantController = TextEditingController();
  final notesController = TextEditingController();

  String? selectedDuration;
  final List<String> durationOptions = [
    "1 Hari",
    "2 Hari",
    "3 Hari",
    "4 Hari",
    "5 Hari",
    "6 Hari",
    "7 Hari",
    "8 Hari",
    "9 Hari",
    "10 Hari",
  ];

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    //* Validate dropdown
    if (selectedDuration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Durasi trip wajib dipilih"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    //* Extract only the number from duration (e.g., "3 Hari 2 Malam" -> 3)
    int? durationDays;
    if (selectedDuration != null) {
      final match = RegExp(r'(\d+)').firstMatch(selectedDuration!);
      if (match != null) {
        durationDays = int.parse(match.group(1)!);
      }
    }

    final body = {
      "name": nameController.text.trim(),
      "phone": whatsappController.text.trim(),
      "destination": destinationController.text.trim(),
      "departDate": dateController.text.trim(),
      "days": durationDays,
      "totalParticipant": int.tryParse(totalParticipantController.text.trim()),
      "note": notesController.text.trim(),
    };

    final response = await ApiService.createPrivateTripLead(body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Request berhasil dikirim!")),
      );
      Navigator.pushReplacementNamed(context, "successFormFamilyCommunity");
    } else {
      print("Error: ${response.body}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengirim data")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: const Color(0xffF3F4F6),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          centerTitle: true,
          title: Text(
            "Atur Liburan Sesukamu",
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),

        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              //* Top Header Content
              Container(
                color: Colors.white,
                margin: EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Family & Community Getaway",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Untuk grup, perusahaan, keluarga besar, dan komunitas.",
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),

                    //* Images Grid
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset("assets/banner_form_family_community.png"),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Wujudkan liburan atau acara kelompok yang seru dan berkesan. Kami bantu rencanakan perjalanan sesuai kebutuhan dan anggaran, sehingga Anda tinggal menikmati momen bersama.",
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Tertarik mengadakan acara atau liburan bersama?",
                    ),
                    const Text(
                      "Isi formulir di bawah ini untuk mulai merencanakan!",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              //* Form
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),

                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      formLabel("Nama", isRequired: true),
                      const SizedBox(height: 6),
                      formInput(nameController, "Masukkan nama", validator: true),
                      const SizedBox(height: 14),

                      formLabel("Nomor Whatsapp", isRequired: true),
                      const SizedBox(height: 6),
                      formInput(whatsappController, "Masukkan nomor whatsapp", validator: true),
                      const SizedBox(height: 14),

                      formLabel("Destinasi Liburan", isRequired: true),
                      const SizedBox(height: 6),
                      formInput(destinationController, "Masukkan nama destinasi liburan", validator: true),
                      const SizedBox(height: 14),

                      formLabel("Tanggal Keberangkatan", isRequired: true),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () async {
                          final pick = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (pick != null) {
                            dateController.text = pick.toIso8601String().substring(0, 10);
                          }
                        },
                        child: AbsorbPointer(
                          child: formInput(dateController, "Masukkan tanggal keberangkatan", validator: true, icon: Icons.calendar_today),
                        ),
                      ),
                      const SizedBox(height: 14),

                      formLabel("Durasi Trip", isRequired: true),
                      const SizedBox(height: 6),
                      formDropdown(
                        value: selectedDuration,
                        hint: "Pilih durasi trip",
                        items: durationOptions,
                        validator: true,
                        onChanged: (value) {
                          setState(() {
                            selectedDuration = value;
                          });
                        },
                      ),
                      const SizedBox(height: 14),

                      formLabel("Jumlah Peserta"),
                      const SizedBox(height: 6),
                      formInput(totalParticipantController, "Masukkan jumlah peserta"),
                      const SizedBox(height: 14),

                      formLabel("Catatan"),
                      const SizedBox(height: 6),
                      formInput(notesController, "Masukkan catatan", maxLines: 4),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff2D90FF),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Kirim",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  //* Reusable label widget
  Widget formLabel(String label, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: "*",
              style: TextStyle(
                color: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  //* Reusable input widget
  Widget formInput(
    TextEditingController controller,
    String hint, {
    bool validator = false,
    int maxLines = 1,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator
          ? (value) {
              if (value == null || value.isEmpty) {
                return "Bagian ini wajib diisi";
              }
              return null;
            }
          : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: const Color(0xffF7F7F7),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xffE5E7EB)),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  //* Reusable dropdown widget
  Widget formDropdown({
    bool validator = false,
    required String? value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      validator: validator
          ? (value) {
              if (value == null || value.isEmpty) {
                return "Bagian ini wajib diisi";
              }
              return null;
            }
          : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        filled: true,
        fillColor: const Color(0xffF7F7F7),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xffE5E7EB)),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      icon: const Icon(Icons.keyboard_arrow_down),
      isExpanded: true,
      menuMaxHeight: 250,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
