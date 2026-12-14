/// Model of the GeoJSON answer of the USGS Earthquake API.
class EarthquakeModel {
  EarthquakeModel({this.type, this.metadata, this.features, this.bbox});

  factory EarthquakeModel.fromJson(Map<String, dynamic> json) =>
      EarthquakeModel(
        type: json['type'] as String?,
        metadata: json['metadata'] == null
            ? null
            : Metadata.fromJson(json['metadata'] as Map<String, dynamic>),
        features: (json['features'] as List<dynamic>?)
            ?.map((e) => Feature.fromJson(e as Map<String, dynamic>))
            .toList(),
        bbox: (json['bbox'] as List<dynamic>?)
            ?.map((e) => (e as num).toDouble())
            .toList(),
      );

  final String? type;
  final Metadata? metadata;
  final List<Feature>? features;
  final List<double>? bbox;
}

class Metadata {
  Metadata({this.title, this.count});

  factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
    title: json['title'] as String?,
    count: (json['count'] as num?)?.toInt(),
  );

  final String? title;
  final int? count;
}

class Feature {
  Feature({this.id, this.properties});

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
    id: json['id'] as String?,
    properties: json['properties'] == null
        ? null
        : Properties.fromJson(json['properties'] as Map<String, dynamic>),
  );

  final String? id;
  final Properties? properties;
}

class Properties {
  Properties({
    this.mag,
    this.place,
    this.time,
    this.updated,
    this.alert,
    this.title,
  });

  factory Properties.fromJson(Map<String, dynamic> json) => Properties(
    mag: json['mag'] as num?,
    place: json['place'] as String?,
    time: (json['time'] as num?)?.toInt(),
    updated: (json['updated'] as num?)?.toInt(),
    alert: json['alert'] as String?,
    title: json['title'] as String?,
  );

  final num? mag;
  final String? place;
  final int? time;
  final int? updated;
  final String? alert;
  final String? title;
}
