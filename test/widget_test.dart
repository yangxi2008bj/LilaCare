import 'package:flutter_test/flutter_test.dart';
import 'package:lila_care/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LilaCareApp());
    expect(find.text('LilaCare'), findsOneWidget);
  });
}
