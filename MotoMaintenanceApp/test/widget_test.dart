import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moto_maintenance_app/main.dart';
import 'package:moto_maintenance_app/models/motorcycle.dart';
import 'package:moto_maintenance_app/models/notification_item.dart';
import 'package:moto_maintenance_app/models/service_item.dart';
import 'package:moto_maintenance_app/models/spare_part.dart';
import 'package:moto_maintenance_app/models/workshop.dart';

void main() {
  testWidgets('Muestra LoginScreen cuando no hay sesión activa', (WidgetTester tester) async {
    await tester.pumpWidget(const MotoMaintenanceApp());
    expect(find.byType(MotoMaintenanceApp), findsOneWidget);
    expect(find.text('Bienvenido de vuelta'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  test('Motorcycle.fromMap convierte campos y estados de Supabase', () {
    final bike = Motorcycle.fromMap({
      'id': 'm-1',
      'brand': 'Yamaha',
      'model': 'R6',
      'year': 2021,
      'plate': '4F2H-8K',
      'current_km': 18450,
      'status': 'Revisión cercana',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });

    expect(bike.fullName, 'Yamaha R6');
    expect(bike.currentKm, 18450);
    expect(bike.status, BikeStatus.revisionCercana);
  });

  test('ServiceItem.fromMap construye subtítulo según estado', () {
    final overdue = ServiceItem.fromMap(
      {
        'id': 's-1',
        'motorcycle_id': 'm-1',
        'title': 'Pastillas de freno',
        'category': 'Frenos',
        'status': 'Vencido',
        'due_km': 18000,
        'recorded_km': 18000,
        'cost': 1200,
        'service_date': '2026-12-01',
      },
      bikeName: 'Yamaha R6',
      bikeCurrentKm: 18450,
    );

    expect(overdue.status, ServiceStatus.vencido);
    expect(overdue.subtitle, 'Vencido por 450 km');
  });

  test('NotificationItem.fromMap parsea tipo y estado leído', () {
    final notif = NotificationItem.fromMap({
      'id': 'n-1',
      'title': 'Alerta',
      'description': 'Cambio próximo',
      'type': 'warning',
      'is_read': false,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });

    expect(notif.type, NotificationType.warning);
    expect(notif.isRead, isFalse);
  });

  test('Workshop.fromMap y SparePart.fromMap parsean catálogo y ordenan precios', () {
    final ws = Workshop.fromMap({
      'id': 'w-1',
      'name': 'MotoCenter HP',
      'city': 'CDMX',
      'category': 'Mecánica general',
      'address': 'Av. Insurgentes 100',
      'phone': '+52 55 0000 0000',
      'rating': 4.8,
      'has_parts': true,
      'open_now': true,
      'lat': 19.3665,
      'lng': -99.1816,
    });
    expect(ws.name, 'MotoCenter HP');
    expect(ws.hasParts, isTrue);
    expect(ws.lat, 19.3665);
    expect(ws.formattedDistanceFrom(19.3665, -99.1816), '0 m');

    final part = SparePart.fromMap({
      'id': 'p-1',
      'name': 'Pastillas de freno',
      'category': 'Frenos',
      'compatibility': 'Universal',
      'store_offers': [
        {'store_name': 'Tienda B', 'price': 720, 'distance': '3 km', 'in_stock': true, 'rating': 4.7},
        {'store_name': 'Tienda A', 'price': 650, 'distance': '1 km', 'in_stock': true, 'rating': 4.9},
      ],
    });
    expect(part.storesCount, 2);
    expect(part.bestPrice, 650.0);
    expect(part.offers.first.storeName, 'Tienda A');
  });
}
