import 'package:flutter_test/flutter_test.dart';
import 'package:fynger/app/app.dart';

void main() {
  testWidgets('shows firebase unavailable fallback when bootstrap is offline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(firebaseReady: false));

    expect(find.text('Connect Fynger to Firebase'), findsOneWidget);
    expect(find.textContaining('Instagram-style experience'), findsOneWidget);
  });
}
