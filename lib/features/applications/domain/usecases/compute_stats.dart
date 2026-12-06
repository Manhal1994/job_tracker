import 'package:equatable/equatable.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

class ApplicationStats extends Equatable {
  const ApplicationStats({required this.total, required this.responseRate});
  final int total;

  /// Share of applications that got any response (interview/offer/rejected).
  final double responseRate;

  @override
  List<Object?> get props => [total, responseRate];
}

class ComputeStats {
  const ComputeStats();

  ApplicationStats call(List<JobApplication> apps) {
    if (apps.isEmpty) return const ApplicationStats(total: 0, responseRate: 0);
    final responded =
        apps.where((a) => a.status != ApplicationStatus.applied).length;
    return ApplicationStats(
      total: apps.length,
      responseRate: responded / apps.length,
    );
  }
}
