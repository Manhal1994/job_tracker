import 'package:equatable/equatable.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

class WeekCount extends Equatable {
  const WeekCount(this.weekStart, this.count);

  /// Monday (00:00) of the week.
  final DateTime weekStart;
  final int count;

  @override
  List<Object?> get props => [weekStart, count];
}

class ApplicationsPerWeek {
  const ApplicationsPerWeek({this.weeks = 8});

  final int weeks;

  static DateTime _monday(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));

  /// Counts per week for the last [weeks] weeks, oldest first.
  List<WeekCount> call(List<JobApplication> apps, {required DateTime now}) {
    final current = _monday(now);
    return [
      for (var i = weeks - 1; i >= 0; i--)
        () {
          final start =
              DateTime(current.year, current.month, current.day - 7 * i);
          final count = apps.where((a) => _monday(a.appliedAt) == start).length;
          return WeekCount(start, count);
        }(),
    ];
  }
}
