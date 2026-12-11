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

  static ServiceStatus statusFromDb(String? value) {
    switch (value) {
      case 'Al día':
        return ServiceStatus.alDia;
      case 'Revisión cercana':
        return ServiceStatus.revisionCercana;
      case 'Vencido':
        return ServiceStatus.vencido;
      default:
        return ServiceStatus.completado;
    }
  }

  static String statusToDb(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.alDia:
        return 'Al día';
      case ServiceStatus.revisionCercana:
        return 'Revisión cercana';
      case ServiceStatus.vencido:
        return 'Vencido';
      case ServiceStatus.completado:
        return 'Completado';
    }
  }

  factory ServiceItem.fromMap(
    Map<String, dynamic> map, {
    required String bikeName,
    required int bikeCurrentKm,
  }) {
    final status = statusFromDb(map['status'] as String?);
    final recordedKm = (map['recorded_km'] as num?)?.toInt() ?? 0;
    final dueKm = (map['due_km'] as num?)?.toInt() ?? recordedKm;
    final dateStr = (map['service_date'] as String?) ?? '';

    String subtitle;
    if (status == ServiceStatus.completado) {
      subtitle = '$bikeName · $dateStr · $recordedKm km';
    } else if (status == ServiceStatus.vencido) {
      final over = bikeCurrentKm - dueKm;
      subtitle = over > 0
          ? 'Vencido por $over km'
          : 'Mantenimiento vencido';
    } else if (status == ServiceStatus.revisionCercana) {
      final left = dueKm - bikeCurrentKm;
      subtitle = left > 0 ? 'Revisión en $left km' : 'Revisión próxima';
    } else {
      subtitle = 'Al día · $bikeCurrentKm km';
    }

    return ServiceItem(
      id: map['id'] as String,
      bikeId: map['motorcycle_id'] as String,
      bikeName: bikeName,
      title: map['title'] as String? ?? 'Servicio',
      subtitle: subtitle,
      status: status,
      dueKm: dueKm,
      currentKm: bikeCurrentKm,
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      date: dateStr,
      notes: map['notes'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
    );
  }
}
