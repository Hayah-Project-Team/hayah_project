import 'package:flutter_test/flutter_test.dart';

import 'package:hayah_project/core/widgets/hayah_app.dart';

void main() {
  testWidgets('shows the initial donor eligibility questionnaire', (tester) async {
    await tester.pumpWidget(const HayahApp());

    expect(find.text('التقييم الطبي المبدئي'), findsOneWidget);
    expect(find.text('استبيان الأهلية السريع'), findsOneWidget);
    expect(find.text('١. متى كانت آخر مرة تبرعت فيها بالدم؟'), findsOneWidget);
    expect(find.text('عرض المستشفيات ومواعيد بنك الدم'), findsOneWidget);
    expect(find.textContaining('مؤهل مبدئيًا للتبرع'), findsOneWidget);
  });

  testWidgets('updates the preliminary result when a health answer changes', (
    tester,
  ) async {
    await tester.pumpWidget(const HayahApp());

    await tester.tap(find.text('نعم'));
    await tester.pumpAndSettle();

    expect(find.textContaining('قد لا تكون مؤهلًا للتبرع'), findsOneWidget);
  });
}
