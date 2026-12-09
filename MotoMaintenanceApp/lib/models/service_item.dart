enum ServiceStatus {
  alDia,
  revisionCercana,
  vencido,
  completado,
}

class ServiceItem {
  final String id;
  final String bikeId;
  final String bikeName;
  final String title;
  final String subtitle;
  final ServiceStatus status;
  final int dueKm;
  final int currentKm;
  final double cost;
  final String date;
  final String notes;
  final String category;

  ServiceItem({
    required this.id,
    required this.bikeId,
    required this.bikeName,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.dueKm,
    required this.currentKm,
    this.cost = 0.0,
    required this.date,
    this.notes = '',
    this.category = 'General',
  });

  String get statusLabel {
    switch (status) {
      case ServiceStatus.alDia:
        return 'AL DÍA';
      case ServiceStatus.revisionCercana:
        return 'CERCA';
      case ServiceStatus.vencido:
        return 'VENCIDO';
      case ServiceStatus.completado:
        return 'Completado';
    }
  }
}
