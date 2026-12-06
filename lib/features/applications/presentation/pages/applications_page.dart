import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/presentation/cubit/applications_cubit.dart';
import 'package:job_tracker/features/applications/presentation/status_label.dart';
import 'package:job_tracker/l10n/app_localizations.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  Future<void> _openForm(BuildContext context, [JobApplication? initial]) async {
    final cubit = context.read<ApplicationsCubit>();
    final result = await context.push<JobApplication>('/form', extra: initial);
    if (result != null) await cubit.save(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('statsButton'),
            icon: const Icon(Icons.bar_chart),
            tooltip: l10n.stats,
            onPressed: () => context.push<void>('/stats'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('addButton'),
        tooltip: l10n.addApplication,
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<ApplicationsCubit, ApplicationsState>(
        builder: (context, state) => switch (state) {
          ApplicationsLoading() =>
            const Center(child: CircularProgressIndicator()),
          ApplicationsEmpty() => Center(child: Text(l10n.emptyState)),
          ApplicationsError(:final message) => Center(child: Text(message)),
          ApplicationsLoaded(:final items) => ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final app = items[i];
                return Dismissible(
                  key: ValueKey(app.id),
                  direction: DismissDirection.endToStart,
                  background: ColoredBox(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Icon(Icons.delete),
                      ),
                    ),
                  ),
                  onDismissed: (_) =>
                      context.read<ApplicationsCubit>().remove(app.id),
                  child: ListTile(
                    title: Text(app.company),
                    subtitle:
                        Text('${app.position} · ${app.status.label(l10n)}'),
                    onTap: () => _openForm(context, app),
                    trailing: PopupMenuButton<ApplicationStatus>(
                      tooltip: l10n.changeStatus,
                      onSelected: (s) =>
                          context.read<ApplicationsCubit>().moveTo(app, s),
                      itemBuilder: (_) => [
                        for (final s in ApplicationStatus.values)
                          PopupMenuItem(value: s, child: Text(s.label(l10n))),
                      ],
                    ),
                  ),
                );
              },
            ),
        },
      ),
    );
  }
}
