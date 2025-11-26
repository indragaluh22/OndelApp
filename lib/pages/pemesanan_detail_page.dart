// lib/pages/pemesanan_detail_page.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PemesananDetailPage extends StatefulWidget {
  final String idPemesanan;
  final Map<String, dynamic> detail;

  const PemesananDetailPage({
    super.key,
    required this.idPemesanan,
    required this.detail,
  });

  @override
  State<PemesananDetailPage> createState() => _PemesananDetailPageState();
}

class _PemesananDetailPageState extends State<PemesananDetailPage> {
  late Map<String, dynamic> data;

  @override
  void initState() {
    super.initState();
    data = widget.detail;
  }

  // ===========================================================
  // 🔵 KIRIM KE ADMIN
  // ===========================================================
  Future<void> _kirimKeAdmin() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Pesanan telah dikirim ke Admin untuk konfirmasi."),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ===========================================================
  // 🧾 GENERATE PDF STRUK
  // ===========================================================
  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final waktuTampil = data["waktu"] ?? "-";

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(8),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  "STRUK PEMESANAN",
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Divider(),
              _text("ID Pesanan : ${widget.idPemesanan}"),
              _text("ID Produk : ${data["id_produk"]}"),
              _text("Produk : ${data["produk"]}"),
              _text("Nama Pemesan : ${data["nama"]}"),
              _text("Telepon : ${data["telepon"]}"),
              _text("Acara : ${data["acara"]}"),
              _text("Tanggal : ${data["tanggal"]}"),
              _text("Waktu : $waktuTampil"),
              _text("Lokasi : ${data["lokasi"]}"),
              _text("Waktu Pemesanan : ${data["waktu_pemesanan"]}"),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  "Terima Kasih!",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _text(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3), child: pw.Text(text));

  Future<void> _printStruk() async {
    final pdf = await _generatePdf();
    await Printing.layoutPdf(onLayout: (_) => pdf);
  }

  // ===========================================================
  // UI
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    final waktuTampil = data["waktu"] ?? "-";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Pemesanan"),
        backgroundColor: Colors.redAccent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _printStruk,
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.print, color: Colors.white),
        label: const Text("Print Struk", style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===========================================================
          // 🔴 TAMPILAN ID PESANAN UTAMA (lebih besar & jelas)
          // ===========================================================
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.redAccent, width: 1.2),
            ),
            child: Column(
              children: [
                const Text(
                  "ID PESANAN",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.idPemesanan,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ===========================================================
          // CARD DETAIL PESANAN
          // ===========================================================
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "Struk Pemesanan",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _row("ID Pesanan", widget.idPemesanan),
                  _row("ID Produk", data["id_produk"]),
                  _row("Produk", data["produk"]),
                  _row("Nama Pemesan", data["nama"]),
                  _row("Telepon", data["telepon"]),
                  _row("Acara", data["acara"]),
                  _row("Tanggal", data["tanggal"]),
                  _row("Waktu", waktuTampil),
                  _row("Lokasi", data["lokasi"]),
                  _row("Waktu Pemesanan", data["waktu_pemesanan"]),
                  _row("Status", "Menunggu Konfirmasi Admin"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _kirimKeAdmin,
            icon: const Icon(Icons.send),
            label: const Text("Kirim ke Admin Konfirmasi"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: const Size(double.infinity, 48),
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Pesananmu telah disimpan dan dikirim ke admin untuk konfirmasi.\n"
              "Silahkan tunggu admin menghubungi kamu untuk proses selanjutnya.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, dynamic v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v.toString(),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
