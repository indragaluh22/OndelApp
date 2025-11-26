import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import '../providers/theme_provider.dart';
import '../widgets/sidebar.dart';
import 'pemesanan_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String namaPengguna = "Pengguna";
  String searchQuery = "";

  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;
  bool _isPlaying = false;

  // Produk
  final List<Map<String, dynamic>> galeriList = [
    {
      "id": "p001",
      "file": "images/IMG-20250925-WA0009.jpg",
      "nama": "Ondel-Ondel Kuning Putih",
      "deskripsi":
          "Ceria & mewah — cocok untuk acara ulang tahun atau budaya sekolah."
    },
    {
      "id": "p002",
      "file": "images/IMG-20250925-WA0008.jpg",
      "nama": "Ondel-Ondel Oren Putih",
      "deskripsi": "Cerah dan elegan — cocok untuk pernikahan dan festival."
    },
    {
      "id": "p003",
      "file": "images/peci_jilbab.jpg",
      "nama": "Ondel-Ondel Peci Jilbab",
      "deskripsi": "Versi islami modern."
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadNamaPengguna();
    _initVideo();
  }

  Future<void> _loadNamaPengguna() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString('nama') ?? "Pengguna";

    if (!mounted) return;
    setState(() => namaPengguna = nama);
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset('videos/Cindai.mp4');

    try {
      await _videoController.initialize();
      _videoController.setLooping(true);

      _videoController.addListener(() {
        if (mounted) {
          setState(() => _isPlaying = _videoController.value.isPlaying);
        }
      });

      setState(() => _isVideoInitialized = true);
    } catch (e) {
      debugPrint("Video error: $e");
    }
  }

  @override
  void dispose() {
    if (_isVideoInitialized) {
      _videoController.dispose();
    }
    super.dispose();
  }

  void _togglePlayPause() {
    if (!_isVideoInitialized) return;
    _isPlaying ? _videoController.pause() : _videoController.play();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    final isDark = theme.isDarkMode;

    final filteredGaleri = galeriList.where((item) {
      final q = searchQuery.toLowerCase();
      return item["nama"].toLowerCase().contains(q) ||
          item["deskripsi"].toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      drawer: const Sidebar(),
      backgroundColor: isDark ? const Color(0xff121212) : Colors.white,
      appBar: AppBar(
        title: Text("Halo, $namaPengguna 👋"),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 SEARCH BAR
            TextField(
              onChanged: (v) => setState(() => searchQuery = v),
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: "Cari ondel-ondel...",
                hintStyle:
                    TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                prefixIcon: Icon(Icons.search,
                    color: isDark ? Colors.white70 : Colors.black54),
                filled: true,
                fillColor: isDark ? Colors.black26 : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              "🎬 Video Promosi Ondel-Ondel",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),

            const SizedBox(height: 10),

            AspectRatio(
              aspectRatio: _isVideoInitialized
                  ? _videoController.value.aspectRatio
                  : 16 / 9,
              child: _isVideoInitialized
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: VideoPlayer(_videoController),
                          ),
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: GestureDetector(
                              onTap: _togglePlayPause,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black54),
                                child: Icon(
                                  _isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      color: Colors.black12,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
            ),

            const SizedBox(height: 25),

            filteredGaleri.isEmpty
                ? Text(
                    "Tidak ada hasil.",
                    style:
                        TextStyle(color: isDark ? Colors.white : Colors.black),
                  )
                : Column(
                    children: filteredGaleri.map((item) {
                      return Card(
                        color: isDark ? const Color(0xff1e1e1e) : Colors.white,
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12)),
                              child: Image.asset(
                                item["file"],
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 250,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item["nama"],
                                    style: TextStyle(
                                      color:
                                          isDark ? Colors.white : Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    item["deskripsi"],
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PemesananPage(
                                            produkId: item["id"],
                                            produkNama: item["nama"],
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.shopping_cart),
                                    label: const Text("Sewa Sekarang"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xff46e36d),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }
}
