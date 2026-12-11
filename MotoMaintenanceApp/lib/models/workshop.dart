import 'package:geolocator/geolocator.dart';

class Workshop {
  final String id;
  final String name;
  final String city;
  final double rating;
  final String distance;
  final String category;
  final String address;
  final String phone;
  final bool hasParts;
  final bool openNow;
  final double? lat;
  final double? lng;
  final String source;
  final double x;
  final double y;

  Workshop({
    required this.id,
    required this.name,
    this.city = '',
    required this.rating,
    required this.distance,
    required this.category,
    required this.address,
    required this.phone,
    required this.hasParts,
    required this.openNow,
    this.lat,
    this.lng,
    this.source = 'motokm',
    required this.x,
    required this.y,
  });

  double? distanceMetersFrom(double? userLat, double? userLng) {
    if (userLat == null || userLng == null || lat == null || lng == null) {
      return null;
    }
    return Geolocator.distanceBetween(userLat, userLng, lat!, lng!);
  }

  String formattedDistanceFrom(double? userLat, double? userLng) {
    final meters = distanceMetersFrom(userLat, userLng);
    if (meters == null) return distance;
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000.0;
    return km >= 100 ? '${km.round()} km' : '${km.toStringAsFixed(1)} km';
  }

  factory Workshop.fromMap(Map<String, dynamic> map, {int index = 0}) {
    const pinPositions = [
      (0.65, 0.38),
      (0.25, 0.32),
      (0.52, 0.70),
      (0.75, 0.56),
      (0.32, 0.62),
    ];
    final pos = pinPositions[index % pinPositions.length];

    return Workshop(
      id: map['id'] as String,
      name: map['name'] as String? ?? 'Taller',
      city: map['city'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      distance: '${(1.2 + (index * 0.9)).toStringAsFixed(1)} km',
      category: map['category'] as String? ?? 'Mecánica general',
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      hasParts: map['has_parts'] == true || map['has_parts'] == 1,
      openNow: map['open_now'] == true || map['open_now'] == 1,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      source: map['source'] as String? ?? 'motokm',
      x: pos.$1,
      y: pos.$2,
    );
  }
}
