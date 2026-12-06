// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'متتبع الوظائف';

  @override
  String get addApplication => 'إضافة طلب توظيف';

  @override
  String get editApplication => 'تعديل الطلب';

  @override
  String get statusApplied => 'تم التقديم';

  @override
  String get statusInterview => 'مقابلة';

  @override
  String get statusOffer => 'عرض';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get emptyState => 'لا توجد طلبات بعد';

  @override
  String get stats => 'الإحصائيات';

  @override
  String get company => 'الشركة';

  @override
  String get position => 'الوظيفة';

  @override
  String get notes => 'ملاحظات';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get responseRate => 'نسبة الرد';

  @override
  String get totalApplications => 'إجمالي الطلبات';

  @override
  String get changeStatus => 'تغيير الحالة';

  @override
  String get followUpDate => 'تاريخ المتابعة';

  @override
  String get perWeek => 'الطلبات أسبوعياً';

  @override
  String get byStatus => 'حسب الحالة';
}
