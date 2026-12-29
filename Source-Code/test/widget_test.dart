import 'package:flutter_test/flutter_test.dart';
import 'package:sitesupervisor/main.dart';

void main() {
  testWidgets('SiteSupervisor app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const SiteSupervisorApp());
    expect(find.text('SiteSupervisor'), findsOneWidget);
  });
}
