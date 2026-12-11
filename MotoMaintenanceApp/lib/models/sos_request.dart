class SosRequest {
  final String id;
  final String bikeLabel;
  final String issueType;
  final String notes;
  final double? lat;
  final double? lng;
  final String locationLabel;
  final String status;
  final String responderName;
  final String createdAt;

  SosRequest({
    required this.id,
    required this.bikeLabel,
    required this.issueType,
    required this.notes,
    this.lat,
    this.lng,
    required this.locationLabel,
    required this.status,
    this.responderName = '',
    required this.createdAt,
  });

  factory SosRequest.fromMap(Map<String, dynamic> map) {
    return SosRequest(
      id: map['id'] as String,
      bikeLabel: map['bike_label'] as String? ?? '',
      issueType: map['issue_type'] as String? ?? 'Falla en ruta',
      notes: map['notes'] as String? ?? '',
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      locationLabel: map['location_label'] as String? ?? '',
      status: map['status'] as String? ?? 'Abierta',
      responderName: map['responder_name'] as String? ?? '',
      createdAt: map['created_at'] as String? ?? '',
    );
  }
}
