import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

abstract interface class ApplicationRepository {
  Stream<List<JobApplication>> watchAll();
  Future<Result<void>> save(JobApplication application);
  Future<Result<void>> delete(String id);

  /// Pushes unsynced local changes to the remote source when online.
  Future<Result<void>> sync();
}
