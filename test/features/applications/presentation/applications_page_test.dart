import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/app.dart';
import 'package:job_tracker/features/applications/data/in_memory_application_repository.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

final _app = JobApplication(
  id: '1',
  company: 'ACME',
  position: 'Flutter Dev',
  status: ApplicationStatus.applied,
  appliedAt: DateTime(2026),
);

void main() {
  testWidgets('shows empty state', (tester) async {
    await tester.pumpWidget(
      App(
        repository: InMemoryApplicationRepository(),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No applications yet'), findsOneWidget);
  });

  testWidgets('shows applications from the repository', (tester) async {
    await tester.pumpWidget(
      App(
        repository: InMemoryApplicationRepository([_app]),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ACME'), findsOneWidget);
    expect(find.text('Flutter Dev · Applied'), findsOneWidget);
  });

  testWidgets('Arabic locale is right-to-left and translated', (tester) async {
    await tester.pumpWidget(
      App(
        repository: InMemoryApplicationRepository(),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لا توجد طلبات بعد'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
  });

  testWidgets('form validates required fields', (tester) async {
    await tester.pumpWidget(
      App(
        repository: InMemoryApplicationRepository(),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(2));
  });
}
