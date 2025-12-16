import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/services/api_service.dart';
import 'package:travel_buddies_apps/services/auth_service.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  String? _photoUrl;
  String? appVersion;
  bool _isEditing = false;
  bool _isLoading = true;

  final TextEditingController _firstNameController =
      TextEditingController();
  // final TextEditingController _lastNameController =
  //     TextEditingController();
  final TextEditingController _noKtpController =
      TextEditingController();
  final TextEditingController _phoneController =
      TextEditingController();
  final TextEditingController _emailController =
      TextEditingController();
  final TextEditingController _dobController =
      TextEditingController();
  String? _gender;
  
  int? _userId;
  String? token;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    loadVersion();
  }

  Future<void> loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    final parts = info.version.split('.');
    parts[2] = info.buildNumber;

    setState(() {
      appVersion = "V${parts.join('.')}";
    });
  }

  Future<void> _fetchProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt("userId");

    // TODO: for debugging get Token
    token = prefs.getString("auth_token");
    // debugPrint(token);

    if (_userId == null) {
      setState(() {
        _isLoading = false; //* stop loading if no userId
      });
      return;
    }

    String mapGenderFromBackend(String g) {
      if (g == "Laki - Laki") return "Male";
      if (g == "Perempuan") return "Female";
      return g;
    }

    try {
      final response = await ApiService.get("/users/$_userId");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _firstNameController.text = data["name"] ?? "";
          // _lastNameController.text = data["lastName"] ?? "";
          _noKtpController.text = data["noKtp"] ?? "";
          _emailController.text = data["email"] ?? "";
          _phoneController.text = data["phone"] ?? "";
          if (data["dateOfBirth"] != null && data["dateOfBirth"].toString().isNotEmpty) {
            final rawDob = data["dateOfBirth"].toString();

            //* Handle both "YYYY-MM-DD" or "DD/MM/YYYY" formats safely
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

          _gender = mapGenderFromBackend(data["gender"] ?? "");
          _photoUrl = data["photo"];
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load profile: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User ID tidak ditemukan")),
      );
      return;
    }

    try {
      setState(() => _isLoading = true);

      //* Upload photo if a new one was selected
      String? photoUrl;
      if (_imageFile != null) {
        photoUrl = await ApiService.uploadPhoto(_imageFile!, _userId!);

        if (photoUrl == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.red,
              content: Text("Gagal mengunggah foto ke server"),
            ),
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      //* Convert _dobController text (dd/MM/yyyy) into "DD/MM/YYYY" format safely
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
                "${dob.year.toString().padLeft(4, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.day.toString().padLeft(2, '0')}";
          }
        } catch (e) {
          debugPrint("Invalid DOB format: $e");
        }
      }

      final body = {
        "name": _firstNameController.text.trim(),
        // "lastName": _lastNameController.text.trim(),
        "noKtp": _noKtpController.text.trim(),
        "email": _emailController.text.trim(),
        "phone": _phoneController.text.trim(),
        "gender": _gender,
        "dateOfBirth": formattedDob,
        if (photoUrl != null) "photo": photoUrl, //* only update photo if uploaded
      };

      final response = await ApiService.put("/users/$_userId", body);


      if (response.statusCode == 200) {
        setState(() {
          _isEditing = false;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text("Profil berhasil diperbarui"),
          ),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Gagal memperbarui profil (${response.statusCode})"),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Error updating profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Terjadi kesalahan saat memperbarui profil: $e"),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 20));

    //* If user already has a date, use that as the initial value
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
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 85);
      if (pickedFile == null) return;

      final file = File(pickedFile.path);

      //* Check file size before allowing preview (max 2 MB)
      final fileSizeInBytes = await file.length();
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB > 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Ukuran foto terlalu besar (maksimum 2MB)"),
          ),
        );
        return;
      }

      //* Only show preview — not upload yet
      setState(() {
        _imageFile = file;
      });
    } catch (e) {
      debugPrint("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memilih foto: $e")),
      );
    }
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("auth_token");
    await prefs.remove("userId");

    Navigator.pushReplacementNamed(context, "login");
  }

  Future<Map<String, String>> getAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    return {
      "version": info.version, // ex: 1.0.0
      "buildNumber": info.buildNumber, // ex: 1
    };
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

  void _showLogoutDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              //* Close icon + Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, size: 22),
                  ),
                  const Text(
                    "Keluar Akun",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 22),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                "Ingin keluar dari akunmu?",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Kamu akan keluar dari akun Travel Buddies. "
                "Semua riwayat perjalanan tetap tersimpan aman.",
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  //* Cancel
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Colors.blue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Batal",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  //* Confirm Logout
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await AuthService.logout(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Keluar",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ));

    if (_isLoading) {
      return const Scaffold(
        body: SafeArea(child: FormProfileSkeleton()),
      );
    }

    //* if not yet logged in
    if (_userId == null || (token?.isEmpty ?? true)) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text(
                  "Profil",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Jelajahi pengalaman baru, mulai dengan masuk "
                  "atau daftar di Travel Buddies.",
                  style: TextStyle(fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 24),

                //* Login Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, "login");
                    },
                    child: const Text(
                      "Masuk Akun atau Daftar",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                //* Links
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const _InAppWebViewPage(
                          title: "Syarat & Ketentuan",
                          url: "https://travelbuddies.co.id/syarat-ketentuan",
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Syarat & Ketentuan",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const _InAppWebViewPage(
                          title: "Kebijakan Privasi",
                          url: "https://travelbuddies.co.id/kebijakan-privasi",
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Kebijakan Privasi",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.blue,
                    ),
                  ),
                ),

                const Spacer(),

                //* Version text centered at bottom
                Center(
                  child: FutureBuilder(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Text("Loading...");

                      final info = snapshot.data!;
                      final parts = info.version.split('.');

                      //* replace patch version with build number
                      parts[2] = info.buildNumber;

                      return Text(
                        "V${info.version}",
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      );
                    },
                  )
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                //* Title
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const Center(
                      child: Text(
                        "Profil",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isEditing = !_isEditing;
                          });
                        },
                        child: Text(
                          _isEditing ? "Batal" : "Edit",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: _isEditing ? Colors.red : Colors.blue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                //* Avatar (with edit toggle)
                GestureDetector(
                  onTap: _isEditing
                      ? _showImagePickerOptions //* only allow when editing
                      : null,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage:
                            _imageFile != null 
                            ? FileImage(_imageFile!)
                            : (_photoUrl != null
                                ? NetworkImage(_photoUrl!)
                                : null) as ImageProvider?,
                        backgroundColor: Colors.grey.shade300,
                        child: _imageFile == null && _photoUrl == null
                            ? const Icon(Icons.person, size: 60, color: Colors.white)
                            : null,
                      ),

                      //* Small camera icon overlay when editing
                      if (_isEditing)
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 18),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                //* Personal Data
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text(
                      "Personal Data",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                //* Fields
                _buildTextField("Nama Lengkap", _firstNameController, helper: "Pastikan sesuai dengan KTP",
                    enabled: _isEditing),
                // _buildTextField("Nama Belakang", _lastNameController, helper: "Pastikan sesuai dengan KTP",
                //     enabled: _isEditing),
                _buildNumberField("Nomor KTP", _noKtpController, helper: "Diperuntukkan bagi keperluan pihak asuransi perjalanan",
                    enabled: _isEditing, keyboardType: TextInputType.phone),
                _buildDateField("Tanggal Lahir", _dobController, enabled: _isEditing, icon: Icons.calendar_today),
                _isEditing
                    ? _buildDropdown(
                        "Jenis Kelamin",
                        ["Laki-laki", "Perempuan"],
                        value: _gender == "Male"
                            ? "Laki-laki"
                            : _gender == "Female"
                                ? "Perempuan"
                                : null,
                        onChanged: (val) {
                          setState(() {
                            if (val == "Laki-laki") {
                              _gender = "Male";
                            } else if (val == "Perempuan") {
                              _gender = "Female";
                            } else {
                              _gender = "";
                            }
                          });
                        },
                      )
                    : _buildReadOnlyField(
                        _gender == "Male"
                            ? "Laki-laki"
                            : _gender == "Female"
                                ? "Perempuan"
                                : "Jenis Kelamin",
                        isDropdown: true,
                      ),
                _buildNumberField("Nomor Telepon", _phoneController,
                    enabled: _isEditing, keyboardType: TextInputType.phone),
                _buildTextField("Alamat Email", _emailController,
                    enabled: _isEditing,
                    keyboardType: TextInputType.emailAddress),

                const SizedBox(height: 24),

                //* Save Button (only when editing)
                if (_isEditing)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        await _updateProfile();
                        //* Show Snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 2),
                            content: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.white),
                                SizedBox(width: 5),
                                Text(
                                  "Data berhasil disimpan",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "Simpan",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 22),
                
                //* Links & Logout Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const _InAppWebViewPage(
                                title: "Syarat & Ketentuan",
                                url: "https://travelbuddies.co.id/syarat-ketentuan",
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          "Syarat & Ketentuan",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const _InAppWebViewPage(
                                title: "Kebijakan Privasi",
                                url: "https://travelbuddies.co.id/kebijakan-privasi",
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          "Kebijakan Privasi",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _showLogoutDialog,
                        child: Text(
                          "Keluar Akun",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.red,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                //* Version Number
                FutureBuilder(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Text("Loading...");

                    final info = snapshot.data!;
                    final parts = info.version.split('.');

                    //* replace patch version with build number
                    parts[2] = info.buildNumber;

                    return Text(
                      "V${info.version}",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey
                      ),
                    );
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  //* Reusable text field widget
  Widget _buildTextField(
    String label,
    TextEditingController controller, {
      String? helper,
      bool enabled = false,
      IconData? icon,
      TextInputType keyboardType = TextInputType.text,
    }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              prefixIcon: icon != null ? Icon(icon, size: 18) : null,
              labelText: label,
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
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

  //* Reusable number field widget
  Widget _buildNumberField(
    String label,
    TextEditingController controller, {
      String? helper,
      bool enabled = false,
      TextInputType keyboardType = TextInputType.number,
    }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              labelText: label,
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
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
  Widget _buildDateField(
    String label,
    TextEditingController controller, {IconData? icon, bool enabled = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        enabled: enabled,
        readOnly: true,
        onTap: _pickDate,
        decoration: InputDecoration(
          labelText: "Tanggal Lahir",
          prefixIcon: icon != null ? Icon(icon, size: 18) : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      
    );
  }

  //* Reusable dropdown field widget
  Widget _buildDropdown(
    String label,
    List<String> options, {
    String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        ),
        items: options
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  //* Reusable field widget
  static Widget _buildReadOnlyField(String text, {IconData? icon, bool isDropdown = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
            ),
          ),
          if (isDropdown) const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
        ],
      ),
    );
  }
}

class _InAppWebViewPage extends StatefulWidget {
  final String title;
  final String url;

  const _InAppWebViewPage({
    required this.title,
    required this.url,
  });

  @override
  State<_InAppWebViewPage> createState() => _InAppWebViewPageState();
}

class _InAppWebViewPageState extends State<_InAppWebViewPage> {
  bool _isLoading = true;
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
