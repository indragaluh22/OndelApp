import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_page.dart';
import 'login_google_page.dart';
import 'admin_konfirmasi_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isAdminLogin = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _inputController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // =====================================================================
  // 🔥 LOGIN ADMIN & USER
  // =====================================================================
  Future<void> _login() async {
    final input = _inputController.text.trim();
    final password = _passwordController.text.trim();

    if (input.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ==========================================================
      // 🔸 LOGIN ADMIN
      // ==========================================================
      if (_isAdminLogin) {
        if (input == "admin" && password == "admin123") {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Login Admin Berhasil")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminKonfirmasiPage()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Username/password admin salah")),
          );
        }

        setState(() => _isLoading = false);
        return;
      }

      // ==========================================================
      // 🔸 LOGIN USER BIASA
      // ==========================================================
      final prefs = await SharedPreferences.getInstance();

      final savedEmail = prefs.getString('email');
      final savedPhone = prefs.getString('telepon');
      final savedPassword = prefs.getString('password');
      final savedNama = prefs.getString('nama') ?? "Pengguna";
      final savedUserId = prefs.getString("userId") ?? "";

      final cocokInput = (input == savedEmail) || (input == savedPhone);
      final cocokPassword = (password == savedPassword);

      if (cocokInput && cocokPassword) {
        await prefs.setBool("isLoggedIn", true);
        await prefs.setString("currentUserId", savedUserId);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Login berhasil, selamat datang $savedNama!"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email/Telepon atau Password salah")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _goToGoogleLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginGooglePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              const SizedBox(height: 15),

              // LOGO
              Center(
                child: Image.asset(
                  'images/soo.png',
                  height: 120,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.account_circle,
                    size: 100,
                    color: Colors.red,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  "Selamat Datang di Sewa Ondel-Ondel Betawi",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xffbd3232),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ==========================================================
              // 🔸 SWICTH LOGIN ADMIN
              // ==========================================================
              SwitchListTile(
                title: const Text("Login sebagai Admin"),
                value: _isAdminLogin,
                activeColor: Colors.redAccent,
                onChanged: (v) => setState(() => _isAdminLogin = v),
              ),

              const SizedBox(height: 12),

              // ==========================================================
              // 🔸 INPUT EMAIL / TELEPON / USERNAME ADMIN
              // ==========================================================
              TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  labelText: _isAdminLogin
                      ? "Username Admin"
                      : "Email atau Nomor Telepon",
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // PASSWORD
              TextField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                decoration: InputDecoration(
                  labelText: "Password",
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.redAccent),
                    onPressed: () => setState(
                        () => _isPasswordVisible = !_isPasswordVisible),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // ==========================================================
              // 🔸 LOGIN BUTTON
              // ==========================================================
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isAdminLogin ? "Login Admin" : "Masuk"),
              ),

              const SizedBox(height: 15),

              // ==========================================================
              // 🔸 LOGIN GOOGLE
              // ==========================================================
              if (!_isAdminLogin)
                ElevatedButton.icon(
                  onPressed: _goToGoogleLogin,
                  icon: const Icon(Icons.account_circle),
                  label: const Text("Masuk dengan Google"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // ==========================================================
              // 🔸 KE REGISTER
              // ==========================================================
              if (!_isAdminLogin)
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterPage()),
                      );
                    },
                    child: const Text(
                      "Belum punya akun? Daftar di sini",
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
