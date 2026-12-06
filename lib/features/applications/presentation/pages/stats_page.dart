import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/usecases/applications_per_week.dart';
import 'package:job_tracker/features/applications/domain/usecases/compute_stats.dart';
import 'package:job_tracker/features/applications/presentation/cubit/applications_cubit.dart';
import 'package:job_tracker/features/applications/presentation/status_label.dart';
import 'package:job_tracker/l10n/app_localizations.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  static FlTitlesData _titles(Widget Function(int index) label) =>
      FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: label(value.toInt()),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ApplicationsCubit>().state;
    final items = state is ApplicationsLoaded ? state.items : <JobApplication>[];
    final stats = const ComputeStats()(items);
    final weeks = const ApplicationsPerWeek()(items, now: DateTime.now());
    int count(ApplicationStatus s) => items.where((a) => a.status == s).length;
    final headline = Theme.of(context).textTheme.headlineMedium;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stats)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.totalApplications),
          Text('${stats.total}', key: const Key('totalCount'), style: headline),
          const SizedBox(height: 16),
          Text(l10n.responseRate),
          Text(
            '${(stats.responseRate * 100).round()}%',
            key: const Key('responseRate'),
            style: headline,
          ),
          const SizedBox(height: 24),
          Text(l10n.perWeek),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                barGroups: [
                  for (var i = 0; i < weeks.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: weeks[i].count.toDouble(),
                          width: 14,
                        ),
                      ],
                    ),
                ],
                titlesData: _titles(
                  (i) => Text(
                    '${weeks[i].weekStart.day}/${weeks[i].weekStart.month}',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.byStatus),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                barGroups: [
                  for (final s in ApplicationStatus.values)
                    BarChartGroupData(
                      x: s.index,
                      barRods: [
                        BarChartRodData(toY: count(s).toDouble(), width: 22),
                      ],
                    ),
                ],
                titlesData: _titles(
                  (i) => Text(
                    ApplicationStatus.values[i].label(l10n),
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
