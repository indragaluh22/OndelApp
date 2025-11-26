// lib/pages/pemesanan_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'pemesanan_detail_page.dart';

class PemesananPage extends StatefulWidget {
  final String produkNama;
  final String produkId;

  const PemesananPage({
    super.key,
    required this.produkNama,
    required this.produkId,
  });

  @override
  State<PemesananPage> createState() => _PemesananPageState();
}

class _PemesananPageState extends State<PemesananPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController teleponController = TextEditingController();
  final TextEditingController acaraController = TextEditingController();
  final TextEditingController tanggalController = TextEditingController();
  final TextEditingController waktuMulaiController = TextEditingController();
  final TextEditingController waktuSelesaiController = TextEditingController();
  final TextEditingController lokasiController = TextEditingController();

  bool _loading = false;
  String currentUserId = "";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // =====================================================
  // 🔹 GENERATE USER ID Format 2025 + timestamp
  // =====================================================
  String generateUserIdNow() {
    final now = DateTime.now();
    final y = "2025";
    final M = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');

    return "U$y$M$d$h$m$s";
  }

  // =====================================================
  // 🔹 LOAD DATA USER
  // =====================================================
  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    final savedId = prefs.getString("userId");

    setState(() {
      namaController.text = prefs.getString("nama") ?? "";
      teleponController.text = prefs.getString("telepon") ?? "";
      currentUserId = savedId ?? generateUserIdNow();
    });

    if (savedId == null) {
      await prefs.setString("userId", currentUserId);
    }
  }

  // =====================================================
  // 🔹 GENERATE ID PESANAN: Ondel + ddmmyyyy + Huruf Acak
  // =====================================================
  String generateIdPemesanan() {
    final now = DateTime.now();

    final d = now.day.toString().padLeft(2, '0');
    final M = now.month.toString().padLeft(2, '0');
    final y = now.year.toString();

    const letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    final randomLetter = letters[now.millisecond % letters.length];

    return "Ondel${d}${M}${y}$randomLetter";
  }

  // =====================================================
  // 🔹 PILIH TANGGAL
  // =====================================================
  Future<void> _pilihTanggal() async {
    final DateTime? hasil = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (hasil != null) {
      tanggalController.text =
          "${hasil.day.toString().padLeft(2, '0')}-${hasil.month.toString().padLeft(2, '0')}-${hasil.year}";
    }
  }

  // =====================================================
  // 🔹 PILIH JAM MULAI
  // =====================================================
  Future<void> _pilihWaktuMulai() async {
    final TimeOfDay? hasil =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());

    if (hasil != null) {
      waktuMulaiController.text =
          "${hasil.hour.toString().padLeft(2, '0')}:${hasil.minute.toString().padLeft(2, '0')} WIB";
    }
  }

  // =====================================================
  // 🔹 PILIH JAM SELESAI
  // =====================================================
  Future<void> _pilihWaktuSelesai() async {
    final TimeOfDay? hasil =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());

    if (hasil != null) {
      waktuSelesaiController.text =
          "${hasil.hour.toString().padLeft(2, '0')}:${hasil.minute.toString().padLeft(2, '0')} WIB";
    }
  }

  // =====================================================
  // 🔹 WAKTU PEMESANAN OTOMATIS
  // =====================================================
  String getWaktuPemesanan() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')}-"
        "${now.month.toString().padLeft(2, '0')}-"
        "${now.year} "
        "${now.hour.toString().padLeft(2, '0')}:"
        "${now.minute.toString().padLeft(2, '0')} WIB";
  }

  // =====================================================
  // 🔹 KIRIM PEMESANAN KE MOCKAPI
  // =====================================================
  Future<void> _kirimPemesanan() async {
    if (namaController.text.isEmpty ||
        teleponController.text.isEmpty ||
        acaraController.text.isEmpty ||
        tanggalController.text.isEmpty ||
        waktuMulaiController.text.isEmpty ||
        waktuSelesaiController.text.isEmpty ||
        lokasiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    final waktuGabungan =
        "${waktuMulaiController.text} - ${waktuSelesaiController.text}";

    setState(() => _loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("userId") ?? currentUserId;

      final idPesananBaru = generateIdPemesanan();

      final data = {
        "id": idPesananBaru, // <= ID Pesanan custom
        "id_produk": widget.produkId,
        "produk": widget.produkNama,
        "nama": namaController.text.trim(),
        "telepon": teleponController.text.trim(),
        "acara": acaraController.text.trim(),
        "tanggal": tanggalController.text.trim(),
        "waktu": waktuGabungan,
        "lokasi": lokasiController.text.trim(),
        "status": "Menunggu Konfirmasi",
        "userId": userId,
        "waktu_pemesanan": getWaktuPemesanan(),
      };

      final res = await ApiService.postData(data);

      if (res.statusCode == 201 || res.statusCode == 200) {
        List<String> riwayat = prefs.getStringList("riwayat_pemesanan") ?? [];
        riwayat.add(jsonEncode(data));
        await prefs.setStringList("riwayat_pemesanan", riwayat);

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PemesananDetailPage(
              idPemesanan: idPesananBaru,
              detail: data,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengirim: ${res.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Kesalahan: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  // =====================================================
  // 🔹 INPUT WIDGET
  // =====================================================
  Widget _input(
    String label,
    TextEditingController c,
    IconData icon, {
    bool readOnly = false,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        readOnly: readOnly,
        controller: c,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // =====================================================
  // 🔹 UI
  // =====================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Pemesanan"),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input("Nama Pemesan", namaController, Icons.person),
            _input("Nomor Telepon", teleponController, Icons.phone,
                type: TextInputType.phone),
            _input("Nama Acara", acaraController, Icons.event),

            // TANGGAL
            GestureDetector(
              onTap: _pilihTanggal,
              child: AbsorbPointer(
                child: _input(
                    "Tanggal Acara", tanggalController, Icons.date_range,
                    readOnly: true),
              ),
            ),

            // JAM MULAI
            GestureDetector(
              onTap: _pilihWaktuMulai,
              child: AbsorbPointer(
                child: _input(
                    "Jam Mulai", waktuMulaiController, Icons.access_time,
                    readOnly: true),
              ),
            ),

            // JAM SELESAI
            GestureDetector(
              onTap: _pilihWaktuSelesai,
              child: AbsorbPointer(
                child: _input("Jam Selesai", waktuSelesaiController,
                    Icons.access_time_filled,
                    readOnly: true),
              ),
            ),

            _input("Lokasi Acara", lokasiController, Icons.location_on),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _kirimPemesanan,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send),
                label: Text(_loading ? "Mengirim..." : "Order Sekarang"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffdf323b),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
