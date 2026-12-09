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
}
