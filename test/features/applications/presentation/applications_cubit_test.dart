import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:job_tracker/features/applications/domain/usecases/change_status.dart';
import 'package:job_tracker/features/applications/presentation/cubit/applications_cubit.dart';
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

  setUp(() => repo = _MockRepo());

  blocTest<ApplicationsCubit, ApplicationsState>(
    'emits Empty when repository has no items',
    setUp: () => when(() => repo.watchAll())
        .thenAnswer((_) => Stream.value(const [])),
    build: () => ApplicationsCubit(repo, ChangeStatus(repo)),
    act: (c) => c.start(),
    expect: () => [const ApplicationsEmpty()],
  );

  blocTest<ApplicationsCubit, ApplicationsState>(
    'emits Loaded when repository has items',
    setUp: () =>
        when(() => repo.watchAll()).thenAnswer((_) => Stream.value([app])),
    build: () => ApplicationsCubit(repo, ChangeStatus(repo)),
    act: (c) => c.start(),
    expect: () => [ApplicationsLoaded([app])],
  );
}
