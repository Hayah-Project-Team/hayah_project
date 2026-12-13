import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hayah_project/screens/eligibility_screen.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

void main() {
  testWidgets('shows the initial donor eligibility questionnaire', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const EligibilityScreen()));

    expect(find.text('التقييم الطبي المبدئي'), findsOneWidget);
    expect(find.text('استبيان الأهلية السريع'), findsOneWidget);
    expect(find.text('١. متى كانت آخر مرة تبرعت فيها بالدم؟'), findsOneWidget);
    expect(find.text('عرض المستشفيات ومواعيد بنك الدم'), findsOneWidget);
    expect(find.textContaining('مؤهل مبدئيًا للتبرع'), findsOneWidget);
  });

  testWidgets('updates the preliminary result when a health answer changes', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const EligibilityScreen()));

    await tester.tap(find.text('نعم'));
    await tester.pumpAndSettle();

    expect(find.textContaining('قد لا تكون مؤهلًا للتبرع'), findsOneWidget);
  });
}
