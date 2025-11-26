import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;

  double _progress = 0;

  @override
  void initState() {
    super.initState();

    // ✨ Animasi teks berkedip
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _blinkAnimation = Tween(begin: 0.3, end: 1.0).animate(_blinkController);

    // 🚀 Progress 0 - 100%
    Timer.periodic(const Duration(milliseconds: 50), (timer) async {
      setState(() => _progress += 2.5);

      if (_progress >= 100) {
        timer.cancel();

        final prefs = await SharedPreferences.getInstance();
        final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => isLoggedIn ? const HomePage() : const LoginPage(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffc1717),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🎭 Logo selalu tampil
            Image.asset(
              'images/soo.png',
              height: 120,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.account_circle,
                size: 90,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            // 🏷 Nama aplikasi
            const Text(
              "Sewa Ondel-Ondel Betawi",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 25),

            // 🔢 Persentase 0–100%
            Text(
              "${_progress.toInt()}%",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // 🔄 Progress bar (opsional)
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                value: _progress / 100,
                backgroundColor: Colors.white30,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            // ✨ Teks berkedip
            FadeTransition(
              opacity: _blinkAnimation,
              child: const Text(
                "Memuat data...",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
