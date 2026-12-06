import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';

class ChangeStatus {
  const ChangeStatus(this._repository);
  final ApplicationRepository _repository;

  Future<Result<void>> call(
    JobApplication application,
    ApplicationStatus status,
  ) {
    if (application.status == status) return Future.value(const Ok(null));
    return _repository.save(application.copyWith(status: status));
  }
}
