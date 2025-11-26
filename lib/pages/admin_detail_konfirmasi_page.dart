import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminDetailKonfirmasiPage extends StatelessWidget {
  final Map<String, dynamic> item;

  const AdminDetailKonfirmasiPage({super.key, required this.item});

  // ===========================================================
  // 🔵 KIRIM PESAN KE PEMILIK VIA WHATSAPP
  // ===========================================================
  Future<void> _hubungiPemilik(BuildContext context) async {
    const owner = "6285711682457"; // nomor pemilik

    final pesan = Uri.encodeComponent("""
📦 *PESANAN MASUK*

🆔 *ID Pesanan*: ${item["id"]}
📌 *ID Produk*: ${item["id_produk"]}
👤 *User ID*: ${item["userId"]}

👨‍💼 Nama: ${item["nama"]}
📞 Telepon: ${item["telepon"]}

🎉 Acara: ${item["acara"]}
📅 Tanggal: ${item["tanggal"]}
⏰ Waktu: ${item["waktu"]}

📍 Lokasi:
${item["lokasi"]}

🕒 Waktu Pemesanan:
${item["waktu_pemesanan"]}

Silahkan diproses 🙏
""");

    final url = "https://wa.me/$owner?text=$pesan";

    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal membuka WhatsApp: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    /// LIST DETAIL YANG AKAN DITAMPILKAN
    final detailList = [
      {"label": "ID Pesanan", "value": item["id"]},
      {"label": "ID Produk", "value": item["id_produk"]},
      {"label": "User ID", "value": item["userId"]},
      {"label": "Nama", "value": item["nama"]},
      {"label": "Telepon", "value": item["telepon"]},
      {"label": "Acara", "value": item["acara"]},
      {"label": "Tanggal Acara", "value": item["tanggal"]},
      {"label": "Waktu Acara", "value": item["waktu"]},
      {"label": "Lokasi", "value": item["lokasi"]},
      {"label": "Waktu Pemesanan", "value": item["waktu_pemesanan"]},
      {"label": "Status", "value": item["status"] ?? "Menunggu Konfirmasi"},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Pesanan"),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // ===========================================================
            //   HEADER ID PESANAN (DITONJOLKAN)
            // ===========================================================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    "ID PESANAN",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item["id"] ?? "-",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===========================================================
            //   DETAIL PEMESANAN
            // ===========================================================
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "📋 Informasi Pemesanan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.redAccent,
                      ),
                    ),
                    const Divider(),

                    // LOOP DETAIL
                    ...detailList.map(
                      (d) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                d["label"]!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: Text(
                                ": ${d["value"] ?? "-"}",
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ===========================================================
            //  TOMBOL WA
            // ===========================================================
            ElevatedButton.icon(
              onPressed: () => _hubungiPemilik(context),
              icon: Image.asset("images/whatsapp.png",
                  width: 20, height: 20, color: Colors.white),
              label: const Text("Hubungi Pemilik via WhatsApp"),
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
}
