import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitku/app.dart';

void main() {
  testWidgets('HabitKuApp smoke test builds successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: HabitKuApp(),
      ),
    );

    // Verify HabitKu root builds
    expect(find.byType(HabitKuApp), findsOneWidget);
  });
}
