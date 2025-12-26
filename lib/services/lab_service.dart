

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:example/models/labSample.dart';

class LabService {
  final String baseUrl;
  final String token;

  LabService({required this.baseUrl, required this.token});

  /// GET /samples/name/:name/lab
  Future<LabSample?> getLab(String sampleName) async {
    final res = await http.get(
      Uri.parse('$baseUrl/samples/name/$sampleName/lab'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode == 200) {
      return LabSample.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  /// PUT /samples/name/:name/lab
  Future<bool> saveLab(String sampleName, LabSample lab) async {
    if (!lab.hasData) return false;

    final res = await http.put(
      Uri.parse('$baseUrl/samples/name/$sampleName/lab'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(lab.toJson()),
    );

    return res.statusCode == 200;
  }
}
