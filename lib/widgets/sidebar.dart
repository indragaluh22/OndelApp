import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/theme_provider.dart';
import '../pages/riwayat_pemesanan_page.dart';
import '../pages/edit_profile_page.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  String nama = "Pengguna";
  String kontak = "";
  bool isGoogle = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final method = prefs.getString('method');
    final namaUser = prefs.getString('nama') ?? "Pengguna";
    final email = prefs.getString('email') ?? "";
    final telepon = prefs.getString('telepon') ?? "";

    setState(() {
      nama = namaUser;
      isGoogle = (method == 'google');
      kontak = isGoogle ? email : telepon;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.redAccent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.person_pin, color: Colors.white, size: 64),
                const SizedBox(height: 8),
                Text(
                  nama,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                if (kontak.isNotEmpty)
                  Text(
                    kontak,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
              ],
            ),
          ),

          // 🔹 Beranda
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Beranda"),
            onTap: () => Navigator.pushReplacementNamed(context, '/home'),
          ),

          // 🔹 Katalog
          ListTile(
            leading: const Icon(Icons.store),
            title: const Text("Katalog"),
            onTap: () => Navigator.pushReplacementNamed(context, '/katalog'),
          ),

          // 🔹 Riwayat
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("Riwayat Pemesanan"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RiwayatPemesananPage()),
              );
            },
          ),

          // 🔹 Edit Profil
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Edit Profil"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfilPage()),
              ).then((_) => _loadUserData());
            },
          ),

          const Divider(),

          // 🌗 Tombol Ubah Tema Manual
          SwitchListTile(
            secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode,
                color: isDark ? Colors.amber : Colors.grey),
            title: Text(isDark ? "Mode Gelap" : "Mode Terang"),
            value: isDark,
            onChanged: (val) => themeProvider.toggleTheme(),
          ),

          const Divider(),

          // 🔹 Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Logout"),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);
              if (!mounted) return;
              Navigator.popUntil(context, (route) => route.isFirst);
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }
}
