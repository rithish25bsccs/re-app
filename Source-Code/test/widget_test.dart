import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sitesupervisor/main.dart';

void main() {
  testWidgets('SiteSupervisor app renders login screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SiteSupervisorApp());
    await tester.pumpAndSettle();
    expect(find.text('SiteSupervisor'), findsOneWidget);
  });
}
