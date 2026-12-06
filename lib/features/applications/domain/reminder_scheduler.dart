import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

abstract interface class ReminderScheduler {
  Future<void> init();

  /// Schedules a follow-up notification at `followUpAt`, or cancels an
  /// existing one when there is no future follow-up date.
  Future<void> schedule(JobApplication application);
  Future<void> cancel(String applicationId);
}
