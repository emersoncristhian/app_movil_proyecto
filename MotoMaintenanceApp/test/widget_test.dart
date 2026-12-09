import 'package:flutter_test/flutter_test.dart';
import 'package:moto_maintenance_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MotoMaintenanceApp());
    expect(find.byType(MotoMaintenanceApp), findsOneWidget);
  });
}
