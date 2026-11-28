// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'معلم';

  @override
  String get tagline => 'الحرفي المناسب، بالثمن المناسب، قريب منك.';

  @override
  String get welcomeTitle => 'مرحبا';

  @override
  String get welcomeQuestion => 'كيف تريد استعمال معلم؟';

  @override
  String get iAmClient => 'أبحث عن حرفي';

  @override
  String get iAmClientHint => 'انشر طلبك وتوصل بالعروض';

  @override
  String get iAmArtisan => 'أنا حرفي';

  @override
  String get iAmArtisanHint => 'توصل بالطلبات القريبة منك';

  @override
  String get language => 'اللغة';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get switchToArtisan => 'الانتقال إلى وضع الحرفي';

  @override
  String get switchToClient => 'الانتقال إلى وضع الزبون';

  @override
  String get comingSoon => 'قريبا';

  @override
  String get hello => 'مرحبا';

  @override
  String get whatDoYouNeed => 'ماذا تحتاج؟';

  @override
  String get searchHint => 'ابحث عن خدمة…';

  @override
  String get voiceSearch => 'بحث صوتي';

  @override
  String get urgentHelp => 'إصلاح مستعجل';

  @override
  String get urgentHelpSubtitle => 'حرفي متاح الآن';

  @override
  String get lastRequest => 'آخر طلب';

  @override
  String get noRequestYet => 'لم تنشر أي طلب بعد.';

  @override
  String get tradePlumbing => 'الترصيص';

  @override
  String get tradeElectricity => 'الكهرباء';

  @override
  String get tradePainting => 'الصباغة';

  @override
  String get tradeCarpentry => 'النجارة';

  @override
  String get tradeAirConditioning => 'التكييف';

  @override
  String get tradeLocksmith => 'الأقفال';

  @override
  String get nearbyRequests => 'طلبات قريبة';

  @override
  String get available => 'متاح';

  @override
  String get offline => 'غير متصل';

  @override
  String get todaySummary => 'اليوم';

  @override
  String get todayEarnings => 'المداخيل';

  @override
  String get todayJobs => 'التدخلات';

  @override
  String priceInDirhams(int amount) {
    return '$amount درهم';
  }

  @override
  String get noNearbyRequests => 'لا توجد طلبات حاليا.';

  @override
  String get goOnlineHint => 'اختر « متاح » لتتوصل بالطلبات.';

  @override
  String get waitingRequestsHint => 'ستظهر الطلبات الجديدة هنا.';
}
