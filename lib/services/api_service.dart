import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://6904f70d6b8dabde4965b3df.mockapi.io/api/v1/pemesanan';

  static Future<http.Response> getData() async {
    return await http.get(Uri.parse(baseUrl));
  }

  static Future<Map<String, dynamic>?> getDataById(String id) async {
    if (id.isEmpty) return null;

    final res = await http.get(Uri.parse("$baseUrl/$id"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return null;
  }

  /// 🔹 POST DATA (INI YANG HILANG)
  static Future<http.Response> postData(Map<String, dynamic> data) async {
    try {
      return await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
    } catch (e) {
      throw Exception("POST error: $e");
    }
  }

  static Future<bool> updatePemesanan(
      String id, Map<String, dynamic> data) async {
    try {
      final res = await http.patch(
        Uri.parse("$baseUrl/$id"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (res.statusCode == 200 || res.statusCode == 201) return true;

      final put = await http.put(
        Uri.parse("$baseUrl/$id"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return put.statusCode == 200 || put.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateStatus(String id, String status) async {
    return await updatePemesanan(id, {
      "status": status,
      "updatedAt": DateTime.now().toIso8601String(),
    });
  }

  static Future<bool> deleteData(String id) async {
    final res = await http.delete(Uri.parse("$baseUrl/$id"));
    return res.statusCode == 200;
  }
}
