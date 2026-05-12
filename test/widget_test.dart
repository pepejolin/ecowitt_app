import 'package:flutter_test/flutter_test.dart';
import 'package:ecowitt_app/main.dart';

void main() {
  testWidgets('App loads setup screen', (WidgetTester tester) async {
    await tester.pumpWidget(const EcowittApp());
    expect(find.text('Configuración'), findsOneWidget);
  });
}
