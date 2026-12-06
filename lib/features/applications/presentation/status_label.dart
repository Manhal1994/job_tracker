import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/l10n/app_localizations.dart';

extension ApplicationStatusLabel on ApplicationStatus {
  String label(AppLocalizations l10n) => switch (this) {
        ApplicationStatus.applied => l10n.statusApplied,
        ApplicationStatus.interview => l10n.statusInterview,
        ApplicationStatus.offer => l10n.statusOffer,
        ApplicationStatus.rejected => l10n.statusRejected,
      };
}
