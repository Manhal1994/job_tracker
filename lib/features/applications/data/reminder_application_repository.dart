import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/reminder_scheduler.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';

/// Decorator: keeps notifications in step with saved/deleted applications
/// without the Cubit or the database knowing about notifications.
class ReminderApplicationRepository implements ApplicationRepository {
  ReminderApplicationRepository(this._inner, this._scheduler);

  final ApplicationRepository _inner;
  final ReminderScheduler _scheduler;

  @override
  Stream<List<JobApplication>> watchAll() => _inner.watchAll();

  @override
  Future<Result<void>> save(JobApplication application) async {
    final result = await _inner.save(application);
    if (result is Ok<void>) {
      await _safely(() => _scheduler.schedule(application));
    }
    return result;
  }

  @override
  Future<Result<void>> delete(String id) async {
    final result = await _inner.delete(id);
    if (result is Ok<void>) {
      await _safely(() => _scheduler.cancel(id));
    }
    return result;
  }

  @override
  Future<Result<void>> sync() => _inner.sync();

  /// A notification problem must never make saving fail.
  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } on Exception {
      // Ignored on purpose.
    }
  }
}
