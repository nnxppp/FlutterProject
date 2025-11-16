class SampleService {
  static final List<Map<String, dynamic>> _mockData = [
    {
      "sample_name": "sample_name1",
      "sample_title": "soil",
      "organism": "org1",
      "bioproject_id": "0000001",
      "depth": 10,
      "collection_date": "2024-06-24",
    },
    {
      "sample_name": "sample_name2",
      "sample_title": "plant",
      "organism": "org2",
      "bioproject_id": "0000002",
      "depth": 20,
      "collection_date": "2024-08-28",
    },
    {
      "sample_name": "sample_name3",
      "sample_title": "water",
      "organism": "org3",
      "bioproject_id": "0000003",
      "depth": 50,
      "collection_date": "2024-04-13",
    },
    {
      "sample_name": "sample_name4",
      "sample_title": "insect",
      "organism": "org4",
      "bioproject_id": "0000004",
      "depth": 100,
      "collection_date": "2024-03-11",
    },
  ];

  static Future<List<Map<String, dynamic>>> fetchSamples() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockData;
  }

  static Future<List<Map<String, dynamic>>> searchSamples({
    String? sampleName,
    String? sampleTitle,
    String? collectionDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return _mockData.where((item) {
      bool matchName =
          sampleName == null ||
          sampleName.isEmpty ||
          item["sample_name"]!.toLowerCase().contains(sampleName.toLowerCase());
      bool matchTitle =
          sampleTitle == null || item["sample_title"] == sampleTitle;
      bool matchDate =
          collectionDate == null || item["collection_date"] == collectionDate;
      return matchName && matchTitle && matchDate;
    }).toList();
  }
}
