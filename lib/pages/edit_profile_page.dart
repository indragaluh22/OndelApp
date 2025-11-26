import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfilPage extends StatefulWidget {
  const EditProfilPage({super.key});

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String? _fotoPath;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _namaController.text = prefs.getString("nama") ?? "";
      _teleponController.text = prefs.getString("telepon") ?? "";
      _emailController.text = prefs.getString("email") ?? "";
      _fotoPath = prefs.getString("fotoProfil");
    });
  }

  // ===================== PILIH FOTO ============================
  Future<void> _pilihFoto() async {
    final picker = ImagePicker();
    final file =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (file != null) {
      setState(() => _fotoPath = file.path);
    }
  }

  // ===================== SIMPAN DATA ============================
  Future<void> _simpanProfil() async {
    final nama = _namaController.text.trim();
    final telepon = _teleponController.text.trim();
    final email = _emailController.text.trim();

    if (nama.isEmpty || telepon.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama dan telepon wajib diisi!")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("nama", nama);
      await prefs.setString("telepon", telepon);
      await prefs.setString("email", email);

      if (_fotoPath != null) {
        await prefs.setString("fotoProfil", _fotoPath!);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profil berhasil diperbarui"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context); // kembali ke halaman sebelumnya (Home/Sidebar)
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menyimpan: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ===================== UI ============================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profil"),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // FOTO PROFIL
            GestureDetector(
              onTap: _pilihFoto,
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.redAccent.withOpacity(0.3),
                backgroundImage: _fotoPath != null
                    ? FileImage(File(_fotoPath!))
                    : const AssetImage("images/iconprofil.png")
                        as ImageProvider,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.edit, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            _buildInput("Nama", _namaController, Icons.person),
            _buildInput("Nomor Telepon", _teleponController, Icons.phone,
                inputType: TextInputType.phone),
            _buildInput("Email (opsional)", _emailController, Icons.email,
                inputType: TextInputType.emailAddress),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: _loading ? null : _simpanProfil,
              icon: const Icon(Icons.save),
              label: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      "Simpan Perubahan",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== WIDGET INPUT ============================

  Widget _buildInput(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType inputType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
