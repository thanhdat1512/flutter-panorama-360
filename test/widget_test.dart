import 'package:flutter_test/flutter_test.dart';
import 'package:test_360/main.dart';

void main() {
  testWidgets('App loads and displays Explore 360 Spaces header', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Explore 360 Spaces'), findsOneWidget);
  });
}
