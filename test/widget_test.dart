import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:diwan_jordan/main.dart';

void main() {
  testWidgets('يعرض التطبيق صفحة الترحيب باتجاه من اليمين إلى اليسار', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DiwanJordanApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('ديوان النشامى'), findsOneWidget);
    expect(find.text('دخول كضيف'), findsOneWidget);
    expect(find.text('دخول المسؤولين'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('ديوان النشامى'))),
      TextDirection.rtl,
    );
  });
}
