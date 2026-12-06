import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:job_tracker/app.dart';
import 'package:job_tracker/features/applications/data/in_memory_application_repository.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add application -> change status -> see it in stats',
      (tester) async {
    await tester.pumpWidget(
      App(
        repository: InMemoryApplicationRepository(),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    // Add
    await tester.tap(find.byKey(const Key('addButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('companyField')), 'ACME');
    await tester.enterText(
      find.byKey(const Key('positionField')),
      'Flutter Dev',
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('ACME'), findsOneWidget);

    // Change status
    await tester.tap(find.byType(PopupMenuButton<ApplicationStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interview'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter Dev · Interview'), findsOneWidget);

    // Stats
    await tester.tap(find.byKey(const Key('statsButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('totalCount')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('responseRate'))).data,
      '100%',
    );
  });
}
