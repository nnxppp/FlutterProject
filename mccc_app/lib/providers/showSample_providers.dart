import 'package:flutter/material.dart';
import 'package:example/service/sample_service.dart';
import 'package:example/model/showSample.dart';

class SampleProvider with ChangeNotifier {
  List<SampleModel> sampleList = [];
  SampleModel? selectedSample;
  bool loading = false;

  /// โหลดทั้งหมด
  Future<void> loadSamples() async {
    loading = true;
    notifyListeners();

    final data = await sampleService.fetchAllSamples();
    print("DATA FROM API = $data");

    if (data != null) {
      sampleList = data.map<SampleModel>((e) => SampleModel.fromJson(e)).toList();
    }

    loading = false;
    notifyListeners();
  }

  /// โหลดตัวเดียว
  Future<void> loadSampleDetail(String sampName) async {
    loading = true;
    notifyListeners();

    try {
      final data = await sampleService.fetchSampleByName(sampName);
      print("DATA FROM API = $data");

      if (data != null && data["message"] == null) {
        selectedSample = SampleModel.fromJson(data);
      } else {
        selectedSample = null;
        print("Sample not found");
      }
    } catch (e) {
      selectedSample = null;
      print("Error fetching sample: $e");
    } finally {
      loading = false;
      // ตรวจสอบก่อน notifyListeners() ป้องกัน error
      if (hasListeners) {
        notifyListeners();
      }
    }
  }
}
