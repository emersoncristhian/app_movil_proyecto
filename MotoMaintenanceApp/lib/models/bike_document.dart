class BikeDocument {
  final String id;
  final String? motorcycleId;
  final String bikeName;
  final String docType;
  final String docNumber;
  final String expiresOn;
  final String notes;

  BikeDocument({
    required this.id,
    this.motorcycleId,
    required this.bikeName,
    required this.docType,
    required this.docNumber,
    required this.expiresOn,
    this.notes = '',
  });

  int get daysLeft {
    final dt = DateTime.tryParse(expiresOn);
    if (dt == null) return 999;
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    return DateTime(dt.year, dt.month, dt.day).difference(base).inDays;
  }

  bool get isExpired => daysLeft < 0;
  bool get isExpiringSoon => daysLeft >= 0 && daysLeft <= 15;

  factory BikeDocument.fromMap(Map<String, dynamic> map) {
    final brand = map['brand'] as String?;
    final model = map['model'] as String?;
    final bikeName = (brand != null && model != null) ? '$brand $model' : 'General';

    return BikeDocument(
      id: map['id'] as String,
      motorcycleId: map['motorcycle_id'] as String?,
      bikeName: bikeName,
      docType: map['doc_type'] as String? ?? 'Documento',
      docNumber: map['doc_number'] as String? ?? '',
      expiresOn: map['expires_on'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
    );
  }
}
