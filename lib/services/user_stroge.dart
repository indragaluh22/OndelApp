import 'package:shared_preferences/shared_preferences.dart';

class UserStorage {
  static const _keyNama = 'nama_pengguna';

  // Simpan nama ke penyimpanan lokal
  static Future<void> saveNama(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNama, nama);
  }

  // Ambil nama pengguna
  static Future<String?> getNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNama);
  }

  // Hapus nama saat logout
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyNama);
  }
}
