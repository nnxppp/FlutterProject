// ...existing code...
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/sample.dart';
import 'package:intl/intl.dart';

class SampleService {
  static const _base = 'https://mccc-api.onrender.com';

  // ...existing code...
  static Future<List<Map<String, String>>> fetchCollectors(
      String? token) async {
    final uri = Uri.parse('$_base/users');
    final resp = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });

    if (resp.statusCode == 200) {
      final List<dynamic> data = json.decode(resp.body);
      final collectors = data
          .map<Map<String, String>>((u) => {
                'id': u['_id']?.toString() ?? '',
                'name': u['name']?.toString() ?? 'Unknown'
              })
          .toList();
      collectors.insert(0, {'id': '', 'name': 'All'});
      return collectors;
    }
    throw Exception('Failed to load collectors: ${resp.statusCode}');
  }
  // ...existing code...

  static Future<List<Sample>> fetchSamples({
    required String? token,
    DateTime? startDate,
    DateTime? endDate,
    String? collectorId,
    String? name,
    String? title,
    String? organism, // <-- new
    String? envMedium, // <-- new
    String? province, // <-- new
    int? minAlt, // <-- new
    int? maxAlt, // <-- new
  }) async {
    final Map<String, String> qp = {};
    if (startDate != null)
      qp['startDate'] = DateFormat('yyyy-MM-dd').format(startDate);
    if (endDate != null)
      qp['endDate'] = DateFormat('yyyy-MM-dd').format(endDate);
    if (collectorId != null && collectorId.isNotEmpty)
      qp['collectorId'] = collectorId;
    if (name != null && name.isNotEmpty) qp['name'] = name;
    if (title != null && title.isNotEmpty && title != 'All')
      qp['title'] = title;
    if (organism != null && organism.isNotEmpty) qp['organism'] = organism;
    if (envMedium != null && envMedium.isNotEmpty) qp['env_medium'] = envMedium;
    if (province != null && province.isNotEmpty) qp['province'] = province;
    if (minAlt != null) qp['minAlt'] = minAlt.toString();
    if (maxAlt != null) qp['maxAlt'] = maxAlt.toString();

    final uri = Uri.parse('$_base/samples').replace(queryParameters: qp);

    // DEBUG: แสดง URL ที่เรียก
    debugPrint('SampleService.fetchSamples GET -> $uri');

    final resp = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });

    // DEBUG: สถานะและความยาว body
    debugPrint(
        'SampleService.fetchSamples status=${resp.statusCode} bodyLen=${resp.body.length}');

    if (resp.statusCode == 200) {
      final List<dynamic> data = json.decode(resp.body);
     if (data.isNotEmpty) debugPrint('first sample json: ${jsonEncode(data.first)}');
      return data
          .map((j) => Sample.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load samples: ${resp.statusCode}');
  }


  // ...existing code...
  static Future<Sample> fetchSampleById(String id, String? token) async {
    final uri = Uri.parse('$_base/samples/$id');
    final resp = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> j = json.decode(resp.body);
      return Sample.fromJson(j);
    }
    throw Exception('Failed to load sample: ${resp.statusCode}');
  }

  static Future<Sample> fetchSampleByName(String name, String? token) async {
    final uri = Uri.parse('$_base/samples/name/$name');
    final resp = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> j = json.decode(resp.body);
      return Sample.fromJson(j);
    }
    throw Exception('Failed to load sample by name: ${resp.statusCode}');
  }
// ...existing code...
}

// ...existing code...
