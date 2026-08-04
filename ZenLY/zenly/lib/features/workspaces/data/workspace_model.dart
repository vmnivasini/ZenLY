class Workspace {
  final String id;
  final String name;
  final String description;
  final String type;
  final double lat;
  final double lng;
  final String address;
  final List<String> photos;
  final String noiseLevel;
  final int internetSpeedMbps;
  final int seatingCapacity;
  final int currentCrowd;
  final String openingHours;
  final double averageRating;

  Workspace({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.lat,
    required this.lng,
    required this.address,
    required this.photos,
    required this.noiseLevel,
    required this.internetSpeedMbps,
    required this.seatingCapacity,
    required this.currentCrowd,
    required this.openingHours,
    required this.averageRating,
  });

  factory Workspace.fromJson(Map<String, dynamic> json) {
    return Workspace(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      type: json['type'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      address: json['address'] as String,
      photos: List<String>.from(json['photos'] ?? []),
      noiseLevel: json['noise_level'] as String,
      internetSpeedMbps: json['internet_speed_mbps'] as int? ?? 0,
      seatingCapacity: json['seating_capacity'] as int? ?? 0,
      currentCrowd: json['current_crowd'] as int? ?? 0,
      openingHours: json['opening_hours'] as String? ?? '',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
