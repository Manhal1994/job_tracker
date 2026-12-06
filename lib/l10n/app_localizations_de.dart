// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Bewerbungs-Tracker';

  @override
  String get addApplication => 'Bewerbung hinzufügen';

  @override
  String get editApplication => 'Bewerbung bearbeiten';

  @override
  String get statusApplied => 'Beworben';

  @override
  String get statusInterview => 'Vorstellungsgespräch';

  @override
  String get statusOffer => 'Angebot';

  @override
  String get statusRejected => 'Abgelehnt';

  @override
  String get emptyState => 'Noch keine Bewerbungen';

  @override
  String get stats => 'Statistik';

  @override
  String get company => 'Unternehmen';

  @override
  String get position => 'Stelle';

  @override
  String get notes => 'Notizen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get requiredField => 'Pflichtfeld';

  @override
  String get responseRate => 'Rückmeldequote';

  @override
  String get totalApplications => 'Bewerbungen gesamt';

  @override
  String get changeStatus => 'Status ändern';

  @override
  String get followUpDate => 'Nachfassdatum';

  @override
  String get perWeek => 'Bewerbungen pro Woche';

  @override
  String get byStatus => 'Nach Status';
}
