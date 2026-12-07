import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/main.dart';

void main() {
  testWidgets('la app arranca y muestra el nombre', (tester) async {
    await tester.pumpWidget(const PuxamApp());
    expect(find.text('Puxam'), findsOneWidget);
  });
}
