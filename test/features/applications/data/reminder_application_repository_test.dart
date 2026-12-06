import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/data/reminder_application_repository.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/reminder_scheduler.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ApplicationRepository {}

class _MockScheduler extends Mock implements ReminderScheduler {}

void main() {
  late _MockRepo inner;
  late _MockScheduler scheduler;
  late ReminderApplicationRepository sut;
  final app = JobApplication(
    id: '1',
    company: 'ACME',
    position: 'Dev',
    status: ApplicationStatus.applied,
    appliedAt: DateTime(2026),
  );

  setUpAll(() => registerFallbackValue(app));
  setUp(() {
    inner = _MockRepo();
    scheduler = _MockScheduler();
    sut = ReminderApplicationRepository(inner, scheduler);
    when(() => scheduler.schedule(any())).thenAnswer((_) async {});
    when(() => scheduler.cancel(any())).thenAnswer((_) async {});
  });

  test('schedules a reminder after a successful save', () async {
    when(() => inner.save(any())).thenAnswer((_) async => const Ok<void>(null));
    await sut.save(app);
    verify(() => scheduler.schedule(app)).called(1);
  });

  test('does not schedule when save fails', () async {
    when(() => inner.save(any()))
        .thenAnswer((_) async => const Err<void>(StorageFailure('x')));
    final result = await sut.save(app);
    expect(result, isA<Err<void>>());
    verifyNever(() => scheduler.schedule(any()));
  });

  test('cancels the reminder after delete', () async {
    when(() => inner.delete(any()))
        .thenAnswer((_) async => const Ok<void>(null));
    await sut.delete('1');
    verify(() => scheduler.cancel('1')).called(1);
  });

  test('a failing scheduler does not fail the save', () async {
    when(() => inner.save(any())).thenAnswer((_) async => const Ok<void>(null));
    when(() => scheduler.schedule(any())).thenThrow(Exception('boom'));
    expect(await sut.save(app), isA<Ok<void>>());
  });
}
