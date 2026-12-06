// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Job Tracker';

  @override
  String get addApplication => 'Add application';

  @override
  String get editApplication => 'Edit application';

  @override
  String get statusApplied => 'Applied';

  @override
  String get statusInterview => 'Interview';

  @override
  String get statusOffer => 'Offer';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get emptyState => 'No applications yet';

  @override
  String get stats => 'Statistics';

  @override
  String get company => 'Company';

  @override
  String get position => 'Position';

  @override
  String get notes => 'Notes';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get requiredField => 'Required';

  @override
  String get responseRate => 'Response rate';

  @override
  String get totalApplications => 'Total applications';

  @override
  String get changeStatus => 'Change status';

  @override
  String get followUpDate => 'Follow-up date';

  @override
  String get perWeek => 'Applications per week';

  @override
  String get byStatus => 'By status';
}
