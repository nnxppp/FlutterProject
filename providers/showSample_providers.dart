import 'package:flutter/material.dart';
import '../model/showSample.dart';

class ShowsampleProviders with ChangeNotifier {
  List<ShowSample> sampleList = [
    ShowSample(
      sampleName: "Sample 1",
      title: "Title 1",
      organism: "Organism 1",
      bioProjectId: "BP123",
      depth: "10m",
      collectionDate: "2023-01-01",
      latitudeAndLongitude: "12.34, 56.78",
      description: "Description of Sample 1",
      environmental: "Marine",
      isolation: "Method A",
      collection: "Collection A",
    ),
  ];

  List<ShowSample> get getSampleList {
    return sampleList;
  }

  void addSample(ShowSample sample) {
    sampleList.add(sample);
    notifyListeners();
  }
}
