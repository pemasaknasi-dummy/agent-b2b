import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_buddies_apps/helpers/api_service.dart';
import 'package:travel_buddies_apps/widgets/skeleton_loader.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  bool _isEditing = false;
  bool _isLoading = true;

  final TextEditingController _nameController =
      TextEditingController();
  final TextEditingController _phoneController =
      TextEditingController();
  final TextEditingController _emailController =
      TextEditingController();
  final TextEditingController _dobController =
      TextEditingController();
  String _gender = "";

  int? _userId;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt("userId");

    if (_userId == null) {
      setState(() {
        _isLoading = false; //* stop loading if no userId
      });
      return;
    }

    try {
      final response = await ApiService.get("/users/$_userId");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          _nameController.text = data["name"] ?? "";
          _emailController.text = data["email"] ?? "";
          _phoneController.text = data["phone"] ?? "";
          _dobController.text = data["dateOfBirth"]?.substring(0, 10) ?? "";
          _gender = data["gender"] ?? "";
          _isLoading = false;
        });
      } 
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load profile: $e")),
      );
    }
  }

  Future<void> _updateProfile() async {
    if (_userId == null) {
      setState(() {
        _isLoading = false; //* stop loading if no userId
      });
      return;
    }

    try {
      // Convert _dobController text (dd/MM/yyyy) into proper YYYY-MM-DD format
      String? formattedDob;
      if (_dobController.text.isNotEmpty) {
        try {
          final parts = _dobController.text.split("/");
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            final dob = DateTime(day, month, year);
            formattedDob =
                "${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.year}";
          }
        } catch (e) {
          debugPrint("Invalid DOB format: $e");
        }
      }

      final body = {
        "name": _nameController.text.trim(),
        "email": _emailController.text.trim(),
        "phone": _phoneController.text.trim(),
        "gender": _gender,
        "dateOfBirth": formattedDob, //* formatted or null
      };

      final response = await ApiService.put("/users/$_userId", body);
      if (response.statusCode == 200) {
        setState(() {
          _isEditing = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text("Profil berhasil diperbarui"),
          ),
        );
      } 
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Failed to updating profile: $e")
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)), // default 20 years ago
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
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 75);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("auth_token");
    await prefs.remove("userId");

    Navigator.pushReplacementNamed(context, "login");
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: SafeArea(child: FormProfileSkeleton()),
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
                const Text(
                  "Profil",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                //* Avatar
                CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      _imageFile != null ? FileImage(_imageFile!) : null,
                  backgroundColor: Colors.grey.shade300,
                  child: _imageFile == null
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 8),

                GestureDetector(
                  onTap: _showImagePickerOptions,
                  child: const Text(
                    "Edit Foto",
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                //* Personal Data
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Personal Data",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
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
                  ],
                ),
                const SizedBox(height: 16),

                //* Fields
                _buildTextField("Nama Lengkap", _nameController,
                    enabled: _isEditing),
                _buildTextField("Nomor Telepon", _phoneController,
                    enabled: _isEditing, keyboardType: TextInputType.phone),
                _buildTextField("Alamat Email", _emailController,
                    enabled: _isEditing,
                    keyboardType: TextInputType.emailAddress),
                _buildDateField("Tanggal Lahir", _dobController, enabled: _isEditing, icon: Icons.calendar_today),

                _isEditing
                    ? DropdownButtonFormField<String>(
                        value: _gender.isNotEmpty ? _gender : null,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 14),
                        ),
                        hint: const Text("Jenis Kelamin", style: TextStyle(fontSize: 16)),
                        items: const [
                          DropdownMenuItem(
                            value: "Laki - Laki",
                            child: Text("Laki - Laki"),
                          ),
                          DropdownMenuItem(
                            value: "Perempuan",
                            child: Text("Perempuan"),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _gender = value ?? "";
                          });
                        },
                      )
                    : _buildReadOnlyField(
                        _gender.isNotEmpty ? _gender : "Jenis Kelamin",
                        isDropdown: true),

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
                
                //* Logout Button
                GestureDetector(
                  onTap: () async {
                    await logout(context);
                  },
                  child: const Text(
                    "Keluar Akun",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                ),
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
      bool enabled = false,
      IconData? icon,
      TextInputType keyboardType = TextInputType.text,
    }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: TextField(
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
    );
  }

  // Special Date Picker field
  Widget _buildDateField(
    String label,
    TextEditingController controller, {IconData? icon, bool enabled = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: enabled,
        readOnly: true,
        onTap: _pickDate,
        decoration: InputDecoration(
          hintText: "Tanggal Lahir",
          hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade400),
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
    );
  }

  //* Reusable field widget
  static Widget _buildReadOnlyField(String text, {IconData? icon, bool isDropdown = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
