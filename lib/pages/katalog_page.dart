import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'pemesanan_page.dart';
import 'home_page.dart';

class KatalogPage extends StatefulWidget {
  const KatalogPage({super.key});

  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  String searchQuery = "";

  // ===========================================================
  // 🔥 Katalog + ID unik setiap produk
  // ===========================================================
  final List<Map<String, String>> katalog = [
    {
      "id": "P001",
      "nama": "Ondel-Ondel Live Musik 17 Agustusan",
      "video": "videos/rtu.mp4",
      "deskripsi": "Pertunjukan live musik untuk acara 17 Agustus."
    },
    {
      "id": "P002",
      "nama": "Ondel-Ondel Live Musik",
      "video": "videos/Cindai.mp4",
      "deskripsi": "Live musik ondel-ondel untuk berbagai acara."
    },
    {
      "id": "P003",
      "nama": "Ondel-Ondel Kuning Putih-Batik",
      "foto": "images/IMG-20250925-WA0009.jpg",
      "deskripsi": "Cantik dan ceria cocok untuk acara budaya."
    },
    {
      "id": "P004",
      "nama": "Ondel-Ondel Oren Putih-Batik",
      "foto": "images/IMG-20250925-WA0008.jpg",
      "deskripsi": "Kombinasi warna cerah untuk pesta dan festival."
    },
    {
      "id": "P005",
      "nama": "Ondel-Ondel Hijau Putih-Batik",
      "foto": "images/IMG-20250925-WA0007.jpg",
      "deskripsi": "Elegan dan segar untuk berbagai acara formal."
    },
    {
      "id": "P006",
      "nama": "Ondel-Ondel Biru Putih-Batik",
      "foto": "images/IMG-20250925-WA0006.jpg",
      "deskripsi": "Tampilan biru yang menyejukkan."
    },
    {
      "id": "P007",
      "nama": "Ondel-Ondel Merah Putih-Batik",
      "foto": "images/IMG-20250925-WA0013.jpg",
      "deskripsi": "Tema merah putih nasionalis."
    },
    {
      "id": "P008",
      "nama": "Ondel-Ondel Hitam-Oren",
      "foto": "images/hitam_oren.jpg",
      "deskripsi": "Warna kuat dan energik."
    },
    {
      "id": "P009",
      "nama": "Ondel-Ondel Hitam-Pink",
      "foto": "images/hitam_pink.jpg",
      "deskripsi": "Unik dan menarik untuk acara modern."
    },
    {
      "id": "P010",
      "nama": "Ondel-Ondel Hijau-Batik",
      "foto": "images/bajuijo.jpg",
      "deskripsi": "Motif hijau tradisional Betawi."
    },
    {
      "id": "P011",
      "nama": "Ondel-Ondel Merah-Putih",
      "foto": "images/merahputih.jpg",
      "deskripsi": "Cocok untuk acara nasional."
    },
    {
      "id": "P012",
      "nama": "Ondel-Ondel Peci-Jilbab",
      "foto": "images/peci_jilbab.jpg",
      "deskripsi": "Versi modern berbusana islami."
    },
  ];

  final Map<int, VideoPlayerController> _videoControllers = {};

  @override
  void initState() {
    super.initState();
    _initVideos();
  }

  Future<void> _initVideos() async {
    for (int i = 0; i < katalog.length; i++) {
      if (katalog[i].containsKey("video")) {
        final controller = VideoPlayerController.asset(katalog[i]["video"]!);
        await controller.initialize();
        controller.setLooping(true);
        _videoControllers[i] = controller;
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (var c in _videoControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = katalog.where((item) {
      final nama = item["nama"]!.toLowerCase();
      final desk = (item["deskripsi"] ?? "").toLowerCase();
      return nama.contains(searchQuery.toLowerCase()) ||
          desk.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Katalog Ondel-Ondel"),
        backgroundColor: Colors.redAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          TextField(
            onChanged: (v) => setState(() => searchQuery = v),
            decoration: InputDecoration(
              hintText: "Cari produk ondel-ondel...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 15),

          // LIST PRODUK
          ...filtered.map((item) {
            final index = katalog.indexOf(item);
            final videoController = _videoControllers[index];

            return Card(
              elevation: 5,
              margin: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: item.containsKey("foto")
                        ? Image.asset(
                            item["foto"]!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 250,
                          )
                        : videoController != null &&
                                videoController.value.isInitialized
                            ? Stack(
                                children: [
                                  AspectRatio(
                                    aspectRatio:
                                        videoController.value.aspectRatio,
                                    child: VideoPlayer(videoController),
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    right: 10,
                                    child: GestureDetector(
                                      onTap: () {
                                        if (videoController.value.isPlaying) {
                                          videoController.pause();
                                        } else {
                                          videoController.play();
                                        }
                                        setState(() {});
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          videoController.value.isPlaying
                                              ? Icons.pause
                                              : Icons.play_arrow,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Container(
                                height: 250,
                                color: Colors.black12,
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🔥 Menampilkan ID
                        Text(
                          "ID: ${item["id"]}",
                          style:
                              const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 5),

                        Text(
                          item["nama"]!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(item["deskripsi"] ?? "-",
                            style: const TextStyle(fontSize: 14)),

                        const SizedBox(height: 12),

                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PemesananPage(
                                  produkNama: item["nama"]!,
                                  produkId: item["id"]!, // ← 🟢 DIKIRIM
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text("Pesan Sekarang"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff46e36d),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
