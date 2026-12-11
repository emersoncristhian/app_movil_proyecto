class FuelLog {
  final String id;
  final String motorcycleId;
  final String bikeName;
  final int odometerKm;
  final double liters;
  final double totalCost;
  final String fillDate;
  final String notes;

  FuelLog({
    required this.id,
    required this.motorcycleId,
    required this.bikeName,
    required this.odometerKm,
    required this.liters,
    required this.totalCost,
    required this.fillDate,
    this.notes = '',
  });

  factory FuelLog.fromMap(Map<String, dynamic> map) {
    final brand = map['brand'] as String?;
    final model = map['model'] as String?;
    final bikeName = (brand != null && model != null) ? '$brand $model' : 'Moto';

    return FuelLog(
      id: map['id'] as String,
      motorcycleId: map['motorcycle_id'] as String? ?? '',
      bikeName: bikeName,
      odometerKm: (map['odometer_km'] as num?)?.toInt() ?? 0,
      liters: (map['liters'] as num?)?.toDouble() ?? 0.0,
      totalCost: (map['total_cost'] as num?)?.toDouble() ?? 0.0,
      fillDate: map['fill_date'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
    );
  }
}
