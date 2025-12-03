import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class sampleService {
  static const String baseUrl = "https://mccc-api.onrender.com";

  /// ดึงรายการ Sample ทั้งหมด
  static Future<List<dynamic>?> fetchAllSamples() async {
    try {
      final resp = await http.get(
        Uri.parse("$baseUrl/samples"),
        headers: {"Content-Type": "application/json"},
      );

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body);
      } else {
        print("Error: ${resp.statusCode}");
        print(resp.body);
      }
    } catch (e) {
      print("Exception: $e");
    }

    return null;
  }

  /// ดึง Sample ตามชื่อ
  static Future<Map<String, dynamic>?> fetchSampleByName(String sampName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("auth_token");

      final resp = await http.get(
        Uri.parse("$baseUrl/samples/name/$sampName"),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token",
        },
      ).timeout(const Duration(seconds: 10));

      print("STATUS: ${resp.statusCode}");
      print("RESP BODY: ${resp.body}");

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body);
      } else {
        print("API ERROR ${resp.statusCode}");
        print(resp.body);
      }
    } catch (e) {
      print("Exception: $e");
    }
    return null;
  }
}
