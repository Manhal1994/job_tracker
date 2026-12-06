import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/core/sync/sync_service.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ApplicationRepository {}

void main() {
  late _MockRepo repo;
  late StreamController<List<ConnectivityResult>> connectivity;
  late SyncService sut;

  setUp(() {
    repo = _MockRepo();
    connectivity = StreamController<List<ConnectivityResult>>.broadcast();
    when(() => repo.sync()).thenAnswer((_) async => const Ok<void>(null));
    sut = SyncService(repo, connectivity.stream);
  });

  tearDown(() async {
    await sut.dispose();
    await connectivity.close();
  });

  test('syncs on start', () {
    sut.start();
    verify(() => repo.sync()).called(1);
  });

  test('syncs when connectivity returns, not when it is lost', () async {
    sut.start();
    connectivity.add([ConnectivityResult.none]);
    await Future<void>.delayed(Duration.zero);
    verify(() => repo.sync()).called(1);

    connectivity.add([ConnectivityResult.wifi]);
    await Future<void>.delayed(Duration.zero);
    verify(() => repo.sync()).called(1);
  });

  test('requestSync triggers a sync', () {
    sut.requestSync();
    verify(() => repo.sync()).called(1);
  });
}
