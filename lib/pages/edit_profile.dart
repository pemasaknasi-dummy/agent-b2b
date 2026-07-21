import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/analytics_service.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  String? _photoUrl;
  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _noKtpController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  String? _gender;
  
  int? _userId;
  bool _isKtpFilled = false;
  bool _isGenderFilled = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    AnalyticsService.logViewEditProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _noKtpController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt("userId");

    if (_userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await ApiService.get("/users/me");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _fullNameController.text = data["name"] ?? "";
          _noKtpController.text = data["noKtp"] ?? "";
          _emailController.text = data["email"] ?? "";
          _phoneController.text = data["phone"] ?? "";
          
          //* Check if KTP is filled
          _isKtpFilled = (data["noKtp"] != null && data["noKtp"].toString().isNotEmpty);
          
          if (data["dateOfBirth"] != null && data["dateOfBirth"].toString().isNotEmpty) {
            final rawDob = data["dateOfBirth"].toString();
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
              _dobController.text =
                  "${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.year}";
            }
          }

          _gender = data["gender"] ?? "";
          //* Check if gender is filled
          _isGenderFilled = (data["gender"] != null && data["gender"].toString().isNotEmpty);
          
          _photoUrl = data["photo"];
        });
      }
    } catch (e) {
      _showMessage("Gagal memuat profil");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_userId == null) {
      _showMessage("User ID tidak ditemukan");
      return;
    }

    setState(() => _isSaving = true);

    try {
      //* Upload photo if selected
      String? photoUrl;
      if (_imageFile != null) {
        photoUrl = await ApiService.uploadPhoto(_imageFile!, _userId!);
        if (photoUrl == null) {
          _showMessage("Gagal mengunggah foto");
          setState(() => _isSaving = false);
          return;
        }
      }

      //* Convert date format
      String? formattedDob;
      if (_dobController.text.isNotEmpty) {
        try {
          final parts = _dobController.text.split("/");
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            final dob = DateTime(year, month, day);
            formattedDob =
                "${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}";
          }
        } catch (e) {
          debugPrint("Invalid DOB format");
        }
      }

      final body = {
        "name": _fullNameController.text.trim(),
        "noKtp": _noKtpController.text.trim(),
        "email": _emailController.text.trim(),
        "phone": _phoneController.text.trim(),
        "gender": _gender,
        "dateOfBirth": formattedDob,
        if (photoUrl != null) "photo": photoUrl,
      };

      final response = await ApiService.put("/users/me", body);

      if (response.statusCode == 200) {
        _showMessage("Profil berhasil diperbarui", success: true);
        Navigator.pop(context);
      } else {
        _showMessage("Gagal memperbarui profil (${response.statusCode})");
      }
    } catch (e) {
      _showMessage("Terjadi kesalahan");
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _pickDate() async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 20));

    if (_dobController.text.isNotEmpty) {
      try {
        final parts = _dobController.text.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          initialDate = DateTime(year, month, day);
        }
      } catch (_) {}
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2F80ED),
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
        _dobController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      //* Add delay for camera to prevent crash
      if (source == ImageSource.camera) {
        await Future.delayed(const Duration(milliseconds: 300));
      }

      //* image_picker handles permissions automatically
      //* It will request permissions if needed and show system dialogs
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
        preferredCameraDevice: CameraDevice.rear,
      );
      
      if (pickedFile == null) {
        debugPrint("No image selected or permission denied");
        return;
      }

      if (!mounted) return;

      final file = File(pickedFile.path);
      final fileSizeInBytes = await file.length();
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB > 1) {
        _showMessage("Ukuran foto terlalu besar (maksimum 1MB)");
        return;
      }

      setState(() {
        _imageFile = file;
      });
    } catch (e) {
      debugPrint("Error picking image");
      if (mounted) {
        //* Handle permission errors gracefully
        if (e.toString().contains('permission') || 
            e.toString().contains('Permission') ||
            e.toString().contains('denied')) {
          _showPermissionDeniedDialog(
            source == ImageSource.camera ? "Kamera" : "Galeri"
          );
        } else {
          _showMessage("Gagal memilih foto: ${e.toString()}");
        }
      }
    }
  }

  void _showPermissionDeniedDialog(String permissionName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Izin Diperlukan"),
        content: Text(
          "Aplikasi membutuhkan akses $permissionName untuk mengambil foto. "
          "Mohon aktifkan izin di pengaturan aplikasi.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text("Buka Pengaturan"),
          ),
        ],
      ),
    );
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text("Ambil Foto"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Pilih dari Galeri"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text("Batal"),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: SafeArea(child: FormProfileSkeleton()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Edit Profil",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Ubah Informasi Peserta",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            //* Avatar
            Center(
              child: GestureDetector(
                onTap: _showImagePickerOptions,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (_photoUrl != null ? NetworkImage(_photoUrl!) : null) as ImageProvider?,
                      child: _imageFile == null && _photoUrl == null
                          ? const Icon(Icons.person, size: 60, color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF2F80ED),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            _buildTextField(
              label: "Nama",
              controller: _fullNameController,
              helper: "Pastikan sesuai dengan KTP",
            ),

            _buildTextField(
              label: "Nomor Hp",
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),

            _buildTextField(
              label: "Nomor KTP",
              controller: _noKtpController,
              helper: "Diperuntukkan bagi keperluan pihak asuransi perjalanan",
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              enabled: !_isKtpFilled, // Disable if already filled
            ),

            //* Info box if KTP is filled
            if (_isKtpFilled)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF2F80ED),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Mohon hubungi admin Travel Buddies jika ingin mengubah data KTP pada profil anda",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            _buildDateField(
              label: "Tanggal Lahir",
              controller: _dobController,
            ),

            _buildDropdownField(
              label: "Jenis Kelamin",
              value: _gender == "Male"
                  ? "Laki - laki"
                  : _gender == "Female"
                      ? "Perempuan"
                      : null,
              items: const ["Laki - laki", "Perempuan"],
              onChanged: _isGenderFilled
                  ? null // Disable if already filled
                  : (val) {
                      setState(() {
                        if (val == "Laki - laki") {
                          _gender = "Male";
                        } else if (val == "Perempuan") {
                          _gender = "Female";
                        }
                      });
                    },
              enabled: !_isGenderFilled,
            ),

            // _buildTextField(
            //   label: "Alamat Email",
            //   controller: _emailController,
            //   keyboardType: TextInputType.emailAddress,
            // ),

            const SizedBox(height: 15),

            //* Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0XFF25A6DD),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Simpan",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? helper,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: TextStyle(
            fontSize: 16,
            color: enabled ? Colors.black : Colors.grey.shade500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            labelText: label,
            labelStyle: TextStyle(
              fontSize: 14,
              color: enabled ? const Color(0xFF2F80ED) : Colors.grey,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade100),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade100),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),

        if (helper != null) ...[
          const SizedBox(height: 4),
          Text(
            helper,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          readOnly: true,
          onTap: _pickDate,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            labelText: label,
            labelStyle: TextStyle(
              fontSize: 14,
              color: enabled ? const Color(0xFF2F80ED) : Colors.grey,
            ),
            prefixIcon: const Icon(Icons.calendar_today, size: 20),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade100),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : null,
          onChanged: onChanged,
          items: items
              .map((item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ))
              .toList(),
          style: TextStyle(
            fontSize: 16,
            color: enabled ? Colors.black : Colors.grey.shade500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade100,
            labelText: label,
            labelStyle: TextStyle(
              fontSize: 14,
              color: enabled ? const Color(0xFF2F80ED) : Colors.grey,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade100),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}