import 'package:flutter_test/flutter_test.dart';
import 'package:sports_event_registration/main.dart';

void main() {
  testWidgets('App renders student dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const StanesActivityHub());
    expect(find.text('Student Dashboard'), findsOneWidget);
  });
}
