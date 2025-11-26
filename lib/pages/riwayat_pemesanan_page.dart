import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'pemesanan_detail_page.dart';

class RiwayatPemesananPage extends StatefulWidget {
  const RiwayatPemesananPage({super.key});

  @override
  State<RiwayatPemesananPage> createState() => _RiwayatPemesananPageState();
}

class _RiwayatPemesananPageState extends State<RiwayatPemesananPage> {
  List _riwayat = [];
  String userId = "";
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // ==================================================
  // 🔹 Ambil userId dari SharedPreferences
  // ==================================================
  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString("userId") ?? "0";
    _getRiwayat();
  }

  // ==================================================
  // 🔹 Ambil data dari MockAPI & filter by userId
  // ==================================================
  Future<void> _getRiwayat() async {
    setState(() => _loading = true);

    final res = await ApiService.getData();

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);

      final filtered = body.where((x) {
        return x["userId"].toString() == userId;
      }).toList();

      setState(() {
        _riwayat = filtered;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memuat data (${res.statusCode})")),
      );
    }
  }

  // ==================================================
  // 🔹 UI LIST RIWAYAT
  // ==================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Pemesanan"),
        backgroundColor: Colors.redAccent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _riwayat.isEmpty
              ? const Center(
                  child: Text(
                    "Belum ada riwayat pemesanan.",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _getRiwayat,
                  child: ListView.builder(
                    itemCount: _riwayat.length,
                    itemBuilder: (_, i) {
                      final p = _riwayat[i];

                      final nama = p["nama"] ?? "Tanpa Nama";
                      final acara = p["acara"] ?? "-";
                      final tanggal = p["tanggal"] ?? "-";
                      final status = p["status"] ?? "Menunggu";
                      final waktuPemesanan = p["waktu_pemesanan"] ?? "-";
                      final pesananUserId = p["userId"] ?? "-";

                      Color warnaStatus = Colors.orange;
                      if (status.toLowerCase() == "diterima") {
                        warnaStatus = Colors.green;
                      } else if (status.toLowerCase() == "ditolak") {
                        warnaStatus = Colors.red;
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: Icon(Icons.receipt_long,
                              size: 32, color: warnaStatus),

                          title: Text(
                            nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          // ========================================
                          // 🔥 User ID Ditambahkan di Subtitle
                          // ========================================
                          subtitle: Text(
                            "Acara: $acara\n"
                            "Tanggal Acara: $tanggal\n"
                            "Dipesan: $waktuPemesanan\n"
                            "User ID: $pesananUserId",
                            style: const TextStyle(fontSize: 13),
                          ),

                          trailing: Text(
                            status,
                            style: TextStyle(
                              color: warnaStatus,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PemesananDetailPage(
                                  idPemesanan: p["id"].toString(),
                                  detail: p,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
