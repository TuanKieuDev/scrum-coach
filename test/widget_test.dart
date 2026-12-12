import 'package:flutter_test/flutter_test.dart';
import 'package:scrum_exam_prep/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ScrumExamApp());
    expect(find.byType(ScrumExamApp), findsOneWidget);
  });
}
