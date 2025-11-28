import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sample_model.dart';

class SampleProvider extends ChangeNotifier {
  List<Sample> _allSamples = [];
  List<Sample> _filteredSamples = [];
  List<Map<String, String>> _collectors = [];

  bool _loading = false;
  String? _errorMessage;

  String _searchName = '';
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedCollectorId;

  List<Sample> get sampleData => _filteredSamples;
  List<Map<String, String>> get collectors => _collectors;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;

  String get searchName => _searchName;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String? get selectedCollectorId => _selectedCollectorId;

  SampleProvider() {
    initData();
  }

  Future<void> initData() async {
    await fetchCollectors();
    await fetchSamples();
  }

  Future<void> fetchCollectors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('https://mccc-api.onrender.com/users'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _collectors = data
            .map((e) => {'id': e['_id'].toString(), 'name': e['name'].toString()})
            .toList();
        _collectors.insert(0, {'id': '', 'name': 'All Collectors'});
        notifyListeners();
      }
    } catch (e) {
      print("Warning: Could not fetch collectors ($e)");
    }
  }

  Future<void> fetchSamples() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      Map<String, String> queryParams = {};
      if (_startDate != null) queryParams['startDate'] = DateFormat('yyyy-MM-dd').format(_startDate!);
      if (_endDate != null) queryParams['endDate'] = DateFormat('yyyy-MM-dd').format(_endDate!);
      if (_selectedCollectorId != null && _selectedCollectorId!.isNotEmpty) queryParams['collectorId'] = _selectedCollectorId!;

      final uri = Uri.parse('https://mccc-api.onrender.com/samples').replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _allSamples = data.map((e) => Sample.fromJson(e)).toList();
        _applyClientSideFilters();
      } else {
        _errorMessage = 'โหลดข้อมูลไม่สำเร็จ: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _applyClientSideFilters() {
    if (_searchName.isEmpty) _filteredSamples = List.from(_allSamples);
    else _filteredSamples = _allSamples.where((sample) => sample.sampName.toLowerCase().contains(_searchName.toLowerCase())).toList();
  }

  void setSearchName(String query) {
    _searchName = query;
    _applyClientSideFilters();
    notifyListeners();
  }

  void setCollector(String? id) {
    _selectedCollectorId = id;
    notifyListeners();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void clearFilters() {
    _searchName = '';
    _startDate = null;
    _endDate = null;
    _selectedCollectorId = null;
    fetchSamples();
  }
}
