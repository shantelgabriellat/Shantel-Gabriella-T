import 'package:flutter_test/flutter_test.dart';
import 'package:sports_event_registration/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SportsEventApp());
    expect(find.text('Sports Event Registration'), findsOneWidget);
    expect(find.text('Choose a Sport'), findsOneWidget);
  });
}
