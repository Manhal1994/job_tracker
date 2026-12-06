import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/usecases/compute_stats.dart';

JobApplication _app(String id, ApplicationStatus s) => JobApplication(
      id: id,
      company: 'ACME',
      position: 'Flutter Dev',
      status: s,
      appliedAt: DateTime(2026),
    );

void main() {
  const sut = ComputeStats();

  test('empty list gives zero stats', () {
    expect(sut([]), const ApplicationStats(total: 0, responseRate: 0));
  });

  test('response rate counts everything except applied', () {
    final stats = sut([
      _app('1', ApplicationStatus.applied),
      _app('2', ApplicationStatus.interview),
      _app('3', ApplicationStatus.rejected),
      _app('4', ApplicationStatus.applied),
    ]);
    expect(stats.total, 4);
    expect(stats.responseRate, 0.5);
  });
}
