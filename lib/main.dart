import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/login_google_page.dart';
import 'pages/home_page.dart';
import 'pages/katalog_page.dart';
import 'pages/riwayat_pemesanan_page.dart';
import 'pages/admin_konfirmasi_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const OndelOndelApp(),
    ),
  );
}

class OndelOndelApp extends StatelessWidget {
  const OndelOndelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Sewa Ondel-Ondel Betawi',
      debugShowCheckedModeBanner: false,

      // 🌗 MODE TEMA (Gelap / Terang)
      themeMode: themeProvider.themeMode,

      // 🌞 TEMA TERANG
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: Colors.grey.shade50,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xffe24f45),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 4,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // 🌙 TEMA GELAP
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xff121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xffb71c1c),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardTheme(
          color: const Color(0xff1e1e1e),
          elevation: 2,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // 🚀 HALAMAN AWAL
      home: const SplashPage(),

      // 📌 ROUTES
      routes: {
        '/splash': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
        '/login-google': (context) => const LoginGooglePage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/katalog': (context) => const KatalogPage(),
        '/riwayat': (context) => const RiwayatPemesananPage(),
        '/admin': (context) => const AdminKonfirmasiPage(),
      },
    );
  }
}
