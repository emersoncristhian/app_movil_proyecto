enum BikeStatus {
  alDia,
  revisionCercana,
  vencido,
}

class Motorcycle {
  final String id;
  final String brand;
  final String model;
  final int year;
  final String plate;
  int currentKm;
  final String lastUpdated;
  BikeStatus status;
  final String? photoUrl;

  Motorcycle({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.plate,
    required this.currentKm,
    required this.lastUpdated,
    required this.status,
    this.photoUrl,
  });

  String get fullName => '$brand $model';

  String get statusLabel {
    switch (status) {
      case BikeStatus.alDia:
        return 'Al día';
      case BikeStatus.revisionCercana:
        return '1 revisión cerca';
      case BikeStatus.vencido:
        return 'Servicio vencido';
    }
  }

  static BikeStatus statusFromDb(String? value) {
    switch (value) {
      case 'Revisión cercana':
        return BikeStatus.revisionCercana;
      case 'Vencido':
        return BikeStatus.vencido;
      default:
        return BikeStatus.alDia;
    }
  }

  static String statusToDb(BikeStatus status) {
    switch (status) {
      case BikeStatus.alDia:
        return 'Al día';
      case BikeStatus.revisionCercana:
        return 'Revisión cercana';
      case BikeStatus.vencido:
        return 'Vencido';
    }
  }

  factory Motorcycle.fromMap(Map<String, dynamic> map) {
    final updatedRaw = map['updated_at'] as String?;
    String updatedLabel = 'Recién actualizada';
    if (updatedRaw != null) {
      final dt = DateTime.tryParse(updatedRaw)?.toLocal();
      if (dt != null) {
        final diff = DateTime.now().difference(dt);
        if (diff.inMinutes < 60) {
          updatedLabel = 'Actualizado hoy';
        } else if (diff.inDays < 1) {
          updatedLabel = 'Actualizado hoy';
        } else if (diff.inDays == 1) {
          updatedLabel = 'Actualizado ayer';
        } else {
          updatedLabel = 'Hace ${diff.inDays} días';
        }
      }
    }

    return Motorcycle(
      id: map['id'] as String,
      brand: map['brand'] as String? ?? '',
      model: map['model'] as String? ?? '',
      year: (map['year'] as num?)?.toInt() ?? 2024,
      plate: map['plate'] as String? ?? 'S/P',
      currentKm: (map['current_km'] as num?)?.toInt() ?? 0,
      lastUpdated: updatedLabel,
      status: statusFromDb(map['status'] as String?),
      photoUrl: map['photo_url'] as String?,
    );
  }
}
