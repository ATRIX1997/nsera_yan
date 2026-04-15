class FavoriteDestination {
  const FavoriteDestination({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.addressText,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;
  final String? addressText;

  static FavoriteDestination fromJson(Map<String, dynamic> json) {
    return FavoriteDestination(
      id: json['id'] as String,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      addressText: json['addressText'] as String?,
    );
  }
}
