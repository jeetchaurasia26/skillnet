import 'package:flutter_test/flutter_test.dart';
import 'package:skillnet/app.dart';

void main() {
  testWidgets('SkillNet app smoke test', (WidgetTester tester) async {
    // Basic smoke test — just verifies the app widget tree renders without crashing.
    // Full integration tests are in the integration_test/ directory.
    await tester.pumpWidget(const SkillNetApp());
    expect(find.byType(SkillNetApp), findsOneWidget);
  });
}
