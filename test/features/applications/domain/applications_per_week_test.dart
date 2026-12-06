import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/usecases/applications_per_week.dart';

JobApplication _at(String id, DateTime d) => JobApplication(
      id: id,
      company: 'ACME',
      position: 'Dev',
      status: ApplicationStatus.applied,
      appliedAt: d,
    );

void main() {
  // 2026-11-25 is a Wednesday; its week starts Monday 2026-11-23.
  final now = DateTime(2026, 11, 25);

  test('returns the requested number of weeks, oldest first', () {
    final result = const ApplicationsPerWeek()([], now: now);
    expect(result, hasLength(8));
    expect(result.last.weekStart, DateTime(2026, 11, 23));
    expect(result.first.weekStart, DateTime(2026, 10, 5));
  });

  test('groups applications by Monday-based week', () {
    final result = const ApplicationsPerWeek()(
      [
        _at('1', DateTime(2026, 11, 23)), // Monday
        _at('2', DateTime(2026, 11, 29)), // Sunday, same week
        _at('3', DateTime(2026, 11, 16)), // previous week
      ],
      now: now,
    );
    expect(result.last, WeekCount(DateTime(2026, 11, 23), 2));
    expect(result[result.length - 2], WeekCount(DateTime(2026, 11, 16), 1));
  });
}
