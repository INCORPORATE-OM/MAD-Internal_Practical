class CampusLocation {
  final String id;
  final String name;
  final String building;
  final int floor;
  final double lat;
  final double lng;
  final String type;
  final List<String> tags;

  const CampusLocation({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    required this.lat,
    required this.lng,
    required this.type,
    required this.tags,
  });

  factory CampusLocation.fromJson(Map<String, dynamic> json) {
    return CampusLocation(
      id: json['id'] as String,
      name: json['name'] as String,
      building: json['building'] as String,
      floor: json['floor'] as int,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      type: json['type'] as String,
      tags: List<String>.from(json['tags'] as List<dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'building': building,
        'floor': floor,
        'lat': lat,
        'lng': lng,
        'type': type,
        'tags': tags,
      };
}
