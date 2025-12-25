// ...existing code...
import 'dart:convert';

class Sample {
  final String id;
  final String sampName;
  final String sampTitle;
  final DateTime? collectionDate;
  final String collectedBy;
  final String collectedByName;
  final String? pictureUrl;
  final String? organism;
  final String? bioprojectId;

  // keep raw nested objects so UI/search can use them
  final Map<String, dynamic>? sampleInfo;
  final Map<String, dynamic>? environmentInfo;

  Sample({
    required this.id,
    required this.sampName,
    required this.sampTitle,
    this.collectionDate,
    required this.collectedBy,
    required this.collectedByName,
    this.pictureUrl,
    this.organism,
    this.bioprojectId,
    this.sampleInfo,
    this.environmentInfo,
  });

  factory Sample.fromJson(Map<String, dynamic> json) {
    // support both snake_case and camelCase
    final sampleInfo = (json['sample_info'] as Map<String, dynamic>?) ??
        (json['sampleInfo'] as Map<String, dynamic>?);

    final environmentInfo = (json['environment_info'] as Map<String, dynamic>?) ??
        (json['environmentInfo'] as Map<String, dynamic>?);

    // collection date
    DateTime? collectionDate;
    try {
      final col = sampleInfo?['collection_date'] ?? sampleInfo?['collectionDate'];
      if (col != null) collectionDate = DateTime.parse(col.toString());
    } catch (_) {}

    // first picture if exists
    String? pictureUrl;
    try {
      final pics = sampleInfo?['picture'] as List<dynamic>?;
      if (pics != null && pics.isNotEmpty) pictureUrl = pics.first?.toString();
    } catch (_) {}

    // organism - prefer sampleInfo, fallback to top-level
    String? organism = sampleInfo?['organism']?.toString() ??
        sampleInfo?['Organism']?.toString() ??
        json['organism']?.toString();

    // samp title (from sampleInfo) and samp name
    final sampTitle = sampleInfo?['samp_title']?.toString() ??
        sampleInfo?['sampTitle']?.toString() ??
        json['sample_info']?['samp_title']?.toString() ??
        json['sampleInfo']?['samp_title']?.toString() ??
        '';

    final sampName = json['samp_name']?.toString() ??
        json['sampName']?.toString() ??
        '';

    // collected_by can be object or id
    String collectedBy = '';
    String collectedByName = '';
    try {
      final cb = json['collected_by'];
      if (cb == null) {
        collectedBy = json['collected_by']?.toString() ?? '';
      } else if (cb is Map) {
        collectedBy = cb['_id']?.toString() ?? cb['id']?.toString() ?? '';
        collectedByName = cb['name']?.toString() ?? '';
      } else {
        collectedBy = cb.toString();
      }
      // fallback name
      collectedByName = collectedByName.isNotEmpty
          ? collectedByName
          : (json['collected_by_name']?.toString() ?? json['collectedByName']?.toString() ?? '');
    } catch (_) {}

    // bioproject id
    final bioprojectId = sampleInfo?['bioproject_id']?.toString() ??
        sampleInfo?['bioprojectId']?.toString() ??
        json['bioproject_id']?.toString() ??
        json['bioprojectId']?.toString();

    return Sample(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      sampName: sampName,
      sampTitle: sampTitle,
      collectionDate: collectionDate,
      collectedBy: collectedBy,
      collectedByName: collectedByName,
      pictureUrl: pictureUrl,
      organism: organism,
      bioprojectId: bioprojectId,
      sampleInfo: sampleInfo,
      environmentInfo: environmentInfo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'samp_name': sampName,
      'sample_info': sampleInfo,
      'environment_info': environmentInfo,
      'collected_by': collectedBy,
      'collected_by_name': collectedByName,
    };
  }
}
// ...existing code...