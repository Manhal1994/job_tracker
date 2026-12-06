import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/core/database/app_database.dart';
import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/data/drift_application_repository.dart';
import 'package:job_tracker/features/applications/data/remote/fake_remote_data_source.dart';
import 'package:job_tracker/features/applications/data/remote/remote_application_data_source.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

JobApplication _app(String id, {String company = 'ACME'}) => JobApplication(
      id: id,
      company: company,
      position: 'Flutter Dev',
      status: ApplicationStatus.applied,
      appliedAt: DateTime(2026, 11, 20),
    );

void main() {
  late AppDatabase db;
  late FakeRemoteDataSource remote;
  late DriftApplicationRepository repo;
  var now = DateTime(2026, 11, 23, 10);

  setUp(() {
    now = DateTime(2026, 11, 23, 10);
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemoteDataSource();
    repo = DriftApplicationRepository(db, remote, clock: () => now);
  });

  tearDown(() => db.close());

  test('save then watchAll returns the application', () async {
    await repo.save(_app('1'));
    expect(await repo.watchAll().first, [_app('1')]);
  });

  test('save updates an existing application', () async {
    await repo.save(_app('1'));
    await repo.save(_app('1', company: 'Other'));
    final items = await repo.watchAll().first;
    expect(items, hasLength(1));
    expect(items.single.company, 'Other');
  });

  test('delete hides the application', () async {
    await repo.save(_app('1'));
    await repo.delete('1');
    expect(await repo.watchAll().first, isEmpty);
  });

  test('onChanged is called after a successful write', () async {
    var calls = 0;
    final r = DriftApplicationRepository(db, remote, onChanged: () => calls++);
    await r.save(_app('1'));
    await r.delete('1');
    expect(calls, 2);
  });

  group('sync', () {
    test('pushes local changes to the remote', () async {
      await repo.save(_app('1'));
      final result = await repo.sync();
      expect(result, isA<Ok<void>>());
      expect(remote.records['1']?.application, _app('1'));
    });

    test('pushes deletions as tombstones', () async {
      await repo.save(_app('1'));
      await repo.sync();
      now = now.add(const Duration(minutes: 1));
      await repo.delete('1');
      await repo.sync();
      expect(remote.records['1']?.deleted, isTrue);
    });

    test('pulls new remote records', () async {
      remote.records['2'] =
          SyncRecord(application: _app('2'), updatedAt: now);
      await repo.sync();
      expect((await repo.watchAll().first).map((a) => a.id), ['2']);
    });

    test('newer remote record wins, older one is ignored', () async {
      await repo.save(_app('1'));
      await repo.sync();

      remote.records['1'] = SyncRecord(
        application: _app('1', company: 'Old'),
        updatedAt: now.subtract(const Duration(days: 1)),
      );
      await repo.sync();
      expect((await repo.watchAll().first).single.company, 'ACME');

      remote.records['1'] = SyncRecord(
        application: _app('1', company: 'New'),
        updatedAt: now.add(const Duration(days: 1)),
      );
      await repo.sync();
      expect((await repo.watchAll().first).single.company, 'New');
    });

    test('offline: keeps local data and returns NetworkFailure', () async {
      await repo.save(_app('1'));
      remote.offline = true;
      final result = await repo.sync();
      expect(result, isA<Err<void>>());
      expect(await repo.watchAll().first, [_app('1')]);

      remote.offline = false;
      await repo.sync();
      expect(remote.records.containsKey('1'), isTrue);
    });
  });
}
