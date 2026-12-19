import 'package:flutter/material.dart';
import 'package:example/services/sample_service.dart';
import 'package:example/models/sample.dart';

class ShowsampleProviders with ChangeNotifier {
  List<SampleModel> sampleList = [];
  SampleModel? selectedSample;

  bool loading = false;

  /// à¹‚à¸«à¸¥à¸”à¸£à¸²à¸¢à¸à¸²à¸£ sample (à¹„à¸¡à¹ˆà¸¡à¸µ lab)
  Future<void> loadSamples() async {
    loading = true;
    notifyListeners();

    try {
      final data = await SampleService.fetchAllSamplesRaw();

      if (data != null) {
        sampleList = data
            .map<SampleModel>((e) => SampleModel.fromJson(e))
            .toList();
      }
    } catch (e) {
      debugPrint("Error loading samples: $e");
      sampleList = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// à¹‚à¸«à¸¥à¸” sample à¸£à¸²à¸¢à¸•à¸±à¸§ (à¸¡à¸µ lab)
  Future<void> loadSampleDetail(String sampName) async {
  loading = true;
  notifyListeners();

  try {
    // âœ… à¹ƒà¸Šà¹‰ raw json
    final data = await SampleService.fetchSampleByNameRaw(sampName);

    if (data != null) {
      selectedSample = SampleModel.fromJson(data);

      debugPrint("===== SAMPLE DEBUG =====");
      debugPrint(selectedSample.toString());
      debugPrint(selectedSample?.lab.toString());
    } else {
      selectedSample = null;
    }
  } catch (e) {
    debugPrint("Error fetching sample detail: $e");
    selectedSample = null;
  } finally {
    loading = false;
    notifyListeners();
  }
}

}
