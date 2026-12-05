// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ريمونتادا';

  @override
  String get appTagline => 'اكتشف واحجز ملاعب كرة القدم القريبة منك';

  @override
  String get splashTitle => 'ريمونتادا';

  @override
  String get splashTagline => 'لسه الماتش ما خلصش';

  @override
  String get welcomeHeadline => 'العب مباراتك القادمة';

  @override
  String get welcomeSubtitle =>
      'أساس تقني متكامل لاكتشاف الملاعب، الحجز الفوري، وتنظيم المباريات.';

  @override
  String get themeSectionTitle => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get languageSectionTitle => 'اللغة';

  @override
  String get languageSystem => 'النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get designSystemShowcase => 'نظام التصميم';

  @override
  String get typographyShowcase => 'التدرج الطباعي';

  @override
  String get buttonsShowcase => 'أزرار التفاعل';

  @override
  String get primaryAction => 'احجز ملعباً';

  @override
  String get secondaryAction => 'ابحث عن لاعبين';

  @override
  String get outlinedAction => 'استكشف الملاعب';

  @override
  String get searchPitchesHint => 'ابحث عن ملعب أو منطقة أو نادٍ...';

  @override
  String get samplePitchTitle => 'ملعب كامب نو خماسي';

  @override
  String get samplePitchLocation => 'القاهرة الجديدة • نجيل صناعي مضاء';

  @override
  String samplePitchPrice(String price) {
    return '$price / ساعة';
  }

  @override
  String get statusReady => 'البنية جاهزة';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get errorGenericTitle => 'حدث خطأ ما';

  @override
  String get emptyStateTitle => 'لا توجد بيانات بعد';

  @override
  String get notFoundTitle => 'الصفحة غير موجودة';

  @override
  String get notFoundMessage => 'تعذر العثور على المسار المطلوب.';

  @override
  String get goHome => 'العودة للرئيسية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navDiscover => 'استكشاف';

  @override
  String get navBookings => 'الحجوزات';

  @override
  String get navProfile => 'حسابي';
}
