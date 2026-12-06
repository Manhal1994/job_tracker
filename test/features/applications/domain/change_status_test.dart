import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:job_tracker/features/applications/domain/usecases/change_status.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ApplicationRepository {}

void main() {
  late _MockRepo repo;
  final app = JobApplication(
    id: '1',
    company: 'ACME',
    position: 'Flutter Dev',
    status: ApplicationStatus.applied,
    appliedAt: DateTime(2026),
  );

  setUpAll(() => registerFallbackValue(app));
  setUp(() => repo = _MockRepo());

  test('saves updated status', () async {
    when(() => repo.save(any())).thenAnswer((_) async => const Ok(null));
    await ChangeStatus(repo)(app, ApplicationStatus.interview);
    verify(
      () => repo.save(app.copyWith(status: ApplicationStatus.interview)),
    ).called(1);
  });

  test('does nothing when status is unchanged', () async {
    await ChangeStatus(repo)(app, ApplicationStatus.applied);
    verifyNever(() => repo.save(any()));
  });
}
