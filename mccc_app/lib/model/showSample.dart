class SampleModel {
  // Sample Info
  final String id;
  final String? sampName;
  final String? sampTitle;
  final String? description;
  final String? organism;
  final String? envMedium;
  final String? collectMeth;
  final String? depth;
  final String? isolSource;
  final String? sampCollectDevice;
  final String? sampSize;
  final String? bioprojectId;
  final DateTime? collectionDate;
  final List<String>? pictures;

  // Environment Info
  final List<double>? geoLatlon;
  final double? alt;
  final String? addressSubdistrict;
  final String? addressDistrict;
  final String? addressProvince;
  final double? temp;
  final double? humidity;
  final double? precpt;
  final double? annualTemp;
  final double? annualPrecpt;
  final String? slopeAspect;
  final double? slopeGradient;
  final String? soilHorizon;

  // Area History
  final String? agrochemAddition;
  final String? cropRotation;
  final String? curLandUse;
  final String? curVegetation;
  final String? curVegetationMeth;
  final String? drainageClass;
  final String? extremeEvent;
  final String? fire;
  final String? flooding;
  final String? previousLandUse;
  final String? previousLandUseMeth;

  // Collected By
  final String? collectedById;
  final String? collectedByName;

  // Timestamps
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SampleModel({
    required this.id,
    this.sampName,
    this.sampTitle,
    this.description,
    this.organism,
    this.envMedium,
    this.collectMeth,
    this.depth,
    this.isolSource,
    this.sampCollectDevice,
    this.sampSize,
    this.bioprojectId,
    this.collectionDate,
    this.pictures,
    this.geoLatlon,
    this.alt,
    this.addressSubdistrict,
    this.addressDistrict,
    this.addressProvince,
    this.temp,
    this.humidity,
    this.precpt,
    this.annualTemp,
    this.annualPrecpt,
    this.slopeAspect,
    this.slopeGradient,
    this.soilHorizon,
    this.agrochemAddition,
    this.cropRotation,
    this.curLandUse,
    this.curVegetation,
    this.curVegetationMeth,
    this.drainageClass,
    this.extremeEvent,
    this.fire,
    this.flooding,
    this.previousLandUse,
    this.previousLandUseMeth,
    this.collectedById,
    this.collectedByName,
    this.createdAt,
    this.updatedAt,
  });

  factory SampleModel.fromJson(Map<String, dynamic> json) {
    final sampleInfo = json['sample_info'] ?? {};
    final envInfo = json['environment_info'] ?? {};
    final address = envInfo['address'] ?? {};
    final climate = envInfo['climate_info'] ?? {};
    final areaHistory = json['area_history'] ?? {};
    final collectedBy = json['collected_by'] ?? {};

    return SampleModel(
      id: json['_id'] ?? '',
      sampName: sampleInfo['samp_name'],
      sampTitle: sampleInfo['samp_title'],
      description: sampleInfo['desc_samp'],
      organism: sampleInfo['organism'],
      envMedium: sampleInfo['env_medium'],
      collectMeth: sampleInfo['collect_meth'],
      depth: sampleInfo['depth']?.toString(),
      isolSource: sampleInfo['isol_source'],
      sampCollectDevice: sampleInfo['samp_collect_device'],
      sampSize: sampleInfo['samp_size']?.toString(),
      bioprojectId: sampleInfo['bioproject_id'],
      collectionDate: sampleInfo['collection_date'] != null
          ? DateTime.tryParse(sampleInfo['collection_date'])
          : null,
      pictures: sampleInfo['picture'] != null
          ? List<String>.from(sampleInfo['picture'].map((e) => e.toString()))
          : [],

      // Environment Info
      geoLatlon: envInfo['geo_latlon'] != null
          ? List<double>.from(envInfo['geo_latlon'].map((e) => e.toDouble()))
          : null,
      alt: (envInfo['alt'] != null) ? (envInfo['alt'].toDouble()) : null,
      addressSubdistrict: address['subdistrict'],
      addressDistrict: address['district'],
      addressProvince: address['province'],
      temp: climate['temp']?.toDouble(),
      humidity: climate['humidity']?.toDouble(),
      precpt: climate['precpt']?.toDouble(),
      annualTemp: envInfo['annual_temp']?.toDouble(),
      annualPrecpt: envInfo['annual_precpt']?.toDouble(),
      slopeAspect: envInfo['slope_aspect'],
      slopeGradient: envInfo['slope_gradient']?.toDouble(),
      soilHorizon: envInfo['soil_horizon'],

      // Area History
      agrochemAddition: areaHistory['agrochem_addition'],
      cropRotation: areaHistory['crop_rotation'],
      curLandUse: areaHistory['cur_land_use'],
      curVegetation: areaHistory['cur_vegetation'],
      curVegetationMeth: areaHistory['cur_vegetation_meth'],
      drainageClass: areaHistory['drainage_class'],
      extremeEvent: areaHistory['extreme_event'],
      fire: areaHistory['fire'],
      flooding: areaHistory['flooding'],
      previousLandUse: areaHistory['previous_land_use'],
      previousLandUseMeth: areaHistory['previous_land_use_meth'],

      // Collected By
      collectedById: collectedBy['_id'],
      collectedByName: collectedBy['name'],

      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }
}
