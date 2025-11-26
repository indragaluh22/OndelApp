import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'admin_detail_konfirmasi_page.dart';

class AdminKonfirmasiPage extends StatefulWidget {
  const AdminKonfirmasiPage({super.key});

  @override
  State<AdminKonfirmasiPage> createState() => _AdminKonfirmasiPageState();
}

class _AdminKonfirmasiPageState extends State<AdminKonfirmasiPage> {
  List<Map<String, dynamic>> _data = [];
  bool _loading = true;
  String _searchQuery = "";
  String adminEmail = "Admin";

  @override
  void initState() {
    super.initState();
    _loadAdmin();
    _loadLocalPemesanan();
  }

  Future<void> _loadAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      adminEmail = prefs.getString("email") ?? "Admin";
    });
  }

  /// Load pesanan dari SharedPreferences
  Future<void> _loadLocalPemesanan() async {
    setState(() => _loading = true);

    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = prefs.getStringList("riwayat_pemesanan") ?? [];

    final List<Map<String, dynamic>> list = [];
    for (final String item in raw) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          list.add(decoded);
        } else if (decoded is Map) {
          list.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }

    // Urutkan terbaru di atas
    list.sort((a, b) {
      final ta = a['waktu_pemesanan']?.toString() ?? "";
      final tb = b['waktu_pemesanan']?.toString() ?? "";
      return tb.compareTo(ta);
    });

    if (!mounted) return;
    setState(() {
      _data = list;
      _loading = false;
    });
  }

  /// Pencarian: nama / acara / userId / id pesanan
  List<Map<String, dynamic>> get _filtered {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _data;

    return _data.where((p) {
      final nama = (p["nama"] ?? "").toString().toLowerCase();
      final acara = (p["acara"] ?? "").toString().toLowerCase();
      final uid = (p["userId"] ?? "").toString().toLowerCase();
      final idp = (p["id"] ?? "").toString().toLowerCase();

      return nama.contains(q) ||
          acara.contains(q) ||
          uid.contains(q) ||
          idp.contains(q);
    }).toList();
  }

  Future<void> _hapusPemesanan(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Pesanan?"),
        content: const Text("Yakin ingin menghapus pesanan ini?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Hapus")),
        ],
      ),
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = prefs.getStringList("riwayat_pemesanan") ?? [];

    final updated = raw.where((item) {
      try {
        final map = jsonDecode(item);
        final mapId = (map['id'] ?? map['id_pemesanan'] ?? '').toString();
        return mapId != id;
      } catch (_) {
        return true;
      }
    }).toList();

    await prefs.setStringList("riwayat_pemesanan", updated);
    await _loadLocalPemesanan();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text("Pesanan dihapus"), backgroundColor: Colors.green),
    );
  }

  Future<void> _logoutAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Logout berhasil")));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    final list = _filtered;
    final total = list.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Konfirmasi"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLocalPemesanan,
            tooltip: "Refresh",
          ),
        ],
      ),

      // ========================== SIDEBAR ==========================
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: Colors.redAccent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Menu Admin",
                        style: TextStyle(color: Colors.white, fontSize: 20)),
                    const SizedBox(height: 6),
                    Text(adminEmail,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              SwitchListTile(
                title: Text(isDark ? "Mode Gelap" : "Mode Terang"),
                value: isDark,
                activeColor: Colors.amber,
                secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode,
                    color: isDark ? Colors.amber : Colors.grey),
                onChanged: (val) => themeProvider.toggleTheme(),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text("Logout Admin"),
                onTap: _logoutAdmin,
              ),
            ],
          ),
        ),
      ),

      // ========================== BODY ==========================
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ================== SUMMARY ==================
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.list_alt, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          "Total Pesanan: $total",
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),

                // ================== SEARCH BAR ==================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: "Cari nama / acara / userId / id pesanan ...",
                      filled: true,
                      fillColor: isDark ? Colors.grey[900] : Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ================== LIST ==================
                Expanded(
                  child: list.isEmpty
                      ? const Center(child: Text("Belum ada pesanan"))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: list.length,
                          itemBuilder: (_, i) {
                            final p = list[i];

                            final id =
                                (p['id'] ?? p['id_pemesanan'] ?? '').toString();
                            final nama = (p['nama'] ?? '-').toString();
                            final acara = (p['acara'] ?? '-').toString();
                            final tanggal = (p['tanggal'] ?? '-').toString();
                            final userId = (p['userId'] ?? '-').toString();
                            final waktuPemesanan =
                                (p['waktu_pemesanan'] ?? '-').toString();
                            final status =
                                (p['status'] ?? 'Menunggu').toString();

                            Color statusColor = Colors.orange;
                            if (status.toLowerCase() == 'diterima') {
                              statusColor = Colors.green;
                            } else if (status.toLowerCase() == 'ditolak') {
                              statusColor = Colors.red;
                            }

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),

                                // ICON STATUS
                                leading: CircleAvatar(
                                  backgroundColor: statusColor,
                                  child: const Icon(Icons.person,
                                      color: Colors.white),
                                ),

                                // ================== NAMA + ID PESANAN ==================
                                title: Text(
                                  "$nama  •  ($id)",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15),
                                ),

                                // ================== DETAIL ==================
                                subtitle: Text(
                                  "Acara: $acara\n"
                                  "Tanggal: $tanggal\n"
                                  "Dipesan: $waktuPemesanan\n"
                                  "User ID: $userId\n"
                                  "ID Pesanan: $id",
                                  style: const TextStyle(fontSize: 13),
                                ),

                                isThreeLine: true,

                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AdminDetailKonfirmasiPage(
                                                    item: p),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        minimumSize: const Size(86, 36),
                                      ),
                                      child: const Text("Lanjut"),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () => _hapusPemesanan(id),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        minimumSize: const Size(86, 36),
                                      ),
                                      child: const Text("Hapus"),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
