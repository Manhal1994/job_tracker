@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/app.dart';
import 'package:job_tracker/features/applications/data/in_memory_application_repository.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

final _seed = [
  JobApplication(
    id: '1',
    company: 'ACME GmbH',
    position: 'Flutter Developer',
    status: ApplicationStatus.interview,
    appliedAt: DateTime(2026, 11, 20),
  ),
  JobApplication(
    id: '2',
    company: 'Beispiel AG',
    position: 'Mobile Engineer',
    status: ApplicationStatus.applied,
    appliedAt: DateTime(2026, 11, 18),
  ),
];

Future<void> _pumpApp(WidgetTester tester, String locale) async {
  tester.view
    ..physicalSize = const Size(800, 1400)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    App(
      repository: InMemoryApplicationRepository(_seed),
      locale: Locale(locale),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Create/update with: flutter test --update-goldens --tags golden
  for (final locale in ['en', 'ar']) {
    testWidgets('list screen ($locale)', (tester) async {
      await _pumpApp(tester, locale);
      await expectLater(
        find.byType(App),
        matchesGoldenFile('goldens/list_$locale.png'),
      );
    });

    testWidgets('form screen ($locale)', (tester) async {
      await _pumpApp(tester, locale);
      await tester.tap(find.byKey(const Key('addButton')));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(App),
        matchesGoldenFile('goldens/form_$locale.png'),
      );
    });
  }
}
