import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  String? _selectedMethod; // telepon | google

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 🔥 Generate UserID Format:
  // U2025 + bulan + tanggal + jam + menit + detik
  String _generateUserId() {
    final now = DateTime.now();

    const year = 2025; // TAHUN FIX 2025 SESUAI PERMINTAAN

    String two(n) => n.toString().padLeft(2, '0');

    final bulan = two(now.month);
    final tanggal = two(now.day);
    final jam = two(now.hour);
    final menit = two(now.minute);
    final detik = two(now.second);

    return "U$year$bulan$tanggal$jam$menit$detik";
  }

  Future<void> _daftar() async {
    final nama = _namaController.text.trim();
    final telepon = _teleponController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final userId = _generateUserId(); // pengguna baru

    if (_selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih metode pendaftaran")),
      );
      return;
    }

    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama wajib diisi")),
      );
      return;
    }

    if (_selectedMethod == "telepon") {
      if (telepon.isEmpty || password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Telepon & password wajib")),
        );
        return;
      }
    }

    if (_selectedMethod == "google") {
      if (email.isEmpty || password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email & password wajib")),
        );
        return;
      }
    }

    final prefs = await SharedPreferences.getInstance();

    // SIMPAN DATA USER
    await prefs.setString("nama", nama);
    await prefs.setString("password", password);
    await prefs.setString("method", _selectedMethod!);
    await prefs.setString("userId", userId); // simpan ID unik 2025

    if (_selectedMethod == "telepon") {
      await prefs.setString("telepon", telepon);
      await prefs.remove("email");
    } else {
      await prefs.setString("email", email);
      await prefs.remove("telepon");
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "Pendaftaran via ${_selectedMethod!.toUpperCase()} berhasil!\nUserID: $userId"),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pushReplacementNamed(context, "/login");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text("Daftar Akun"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const SizedBox(height: 15),
            Center(
              child: Image.asset(
                'images/soo.png',
                height: 100,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.account_circle,
                  size: 90,
                  color: Colors.red,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pilih Metode
            const Text(
              "Pilih Metode Pendaftaran:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChoiceChip(
                  label: const Text("Telepon"),
                  selected: _selectedMethod == "telepon",
                  selectedColor: Colors.redAccent,
                  onSelected: (_) =>
                      setState(() => _selectedMethod = "telepon"),
                ),
                ChoiceChip(
                  label: const Text("Google"),
                  selected: _selectedMethod == "google",
                  selectedColor: Colors.redAccent,
                  onSelected: (_) => setState(() => _selectedMethod = "google"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // NAMA
            TextField(
              controller: _namaController,
              decoration: InputDecoration(
                labelText: "Nama Lengkap",
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // TELEPON
            if (_selectedMethod == "telepon")
              TextField(
                controller: _teleponController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Nomor Telepon",
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

            // EMAIL
            if (_selectedMethod == "google")
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Email Google",
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

            const SizedBox(height: 15),

            // PASSWORD
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: "Password",
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: _daftar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Daftar"),
            ),

            const SizedBox(height: 15),

            Center(
              child: TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, "/login"),
                child: const Text(
                  "Sudah punya akun? Masuk di sini",
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
