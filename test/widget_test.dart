import 'package:flutter_test/flutter_test.dart';
import 'package:jurnal_harian123/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const JurnalHarianApp());
    expect(find.text('Jurnal Harian'), findsOneWidget);
  });
}
