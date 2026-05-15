// Widget tests will be added in Phase 7 alongside the screens.
// Placeholder keeps the test directory intact.
import 'package:flutter_test/flutter_test.dart';
import 'package:university_forum_app/main.dart';

void main() {
  testWidgets('placeholder smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Phase 1 scaffold — app is alive.'), findsOneWidget);
  });
}
