import 'package:drift/drift.dart';
import 'package:job_tracker/core/database/app_database.dart';
import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/data/local/application_mapper.dart';
import 'package:job_tracker/features/applications/data/remote/remote_application_data_source.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';

/// Local SQLite (Drift) is the source of truth. The UI only reads from it.
/// Changes are marked `synced = false` and pushed by [sync]; conflicts are
/// resolved with last-write-wins on `updatedAt`.
class DriftApplicationRepository implements ApplicationRepository {
  DriftApplicationRepository(
    this._db,
    this._remote, {
    DateTime Function()? clock,
    void Function()? onChanged,
  })  : _clock = clock ?? DateTime.now,
        _onChanged = onChanged;

  final AppDatabase _db;
  final RemoteApplicationDataSource _remote;
  final DateTime Function() _clock;
  final void Function()? _onChanged;

  @override
  Stream<List<JobApplication>> watchAll() {
    final query = _db.select(_db.applications)
      ..where((t) => t.deleted.equals(false))
      ..orderBy([(t) => OrderingTerm.desc(t.appliedAt)]);
    return query.watch().map((rows) => rows.map(rowToEntity).toList());
  }

  @override
  Future<Result<void>> save(JobApplication application) => _write(() async {
        await _db.into(_db.applications).insertOnConflictUpdate(
              toCompanion(application, updatedAt: _clock()),
            );
      });

  @override
  Future<Result<void>> delete(String id) => _write(() async {
        await (_db.update(_db.applications)..where((t) => t.id.equals(id)))
            .write(
          ApplicationsCompanion(
            deleted: const Value(true),
            synced: const Value(false),
            updatedAt: Value(_clock()),
          ),
        );
      });

  Future<Result<void>> _write(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
    _onChanged?.call();
    return const Ok<void>(null);
  }

  @override
  Future<Result<void>> sync() async {
    try {
      final dirty = await (_db.select(_db.applications)
            ..where((t) => t.synced.equals(false)))
          .get();
      if (dirty.isNotEmpty) {
        await _remote.push(dirty.map(rowToRecord).toList());
        for (final row in dirty) {
          // Only mark rows that were not edited again while pushing.
          await (_db.update(_db.applications)
                ..where(
                  (t) =>
                      t.id.equals(row.id) & t.updatedAt.equals(row.updatedAt),
                ))
              .write(const ApplicationsCompanion(synced: Value(true)));
        }
      }

      final remoteRecords = await _remote.pull();
      await _db.transaction(() async {
        for (final r in remoteRecords) {
          final local = await (_db.select(_db.applications)
                ..where((t) => t.id.equals(r.application.id)))
              .getSingleOrNull();
          if (local == null || r.updatedAt.isAfter(local.updatedAt)) {
            await _db.into(_db.applications).insertOnConflictUpdate(
                  toCompanion(
                    r.application,
                    updatedAt: r.updatedAt,
                    deleted: r.deleted,
                    synced: true,
                  ),
                );
          }
        }
      });
      return const Ok<void>(null);
    } on Exception catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }
}
