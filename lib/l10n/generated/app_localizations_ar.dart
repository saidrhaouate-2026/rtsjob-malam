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

  @override
  String get phoneTitle => 'رقم هاتفك';

  @override
  String get phoneSubtitle => 'سنرسل لك رمزا عبر رسالة قصيرة للتحقق من رقمك.';

  @override
  String get phoneLabel => 'رقم الهاتف المحمول';

  @override
  String get phoneHint => '6 12 34 56 78';

  @override
  String get phoneInvalid => 'أدخل رقم هاتف مغربي صحيح (06 أو 07).';

  @override
  String get sendCode => 'توصل بالرمز';

  @override
  String get codeTitle => 'أدخل الرمز';

  @override
  String codeSentTo(String phone) {
    return 'تم إرسال الرمز إلى $phone';
  }

  @override
  String get codeLabel => 'رمز من 6 أرقام';

  @override
  String get verify => 'تأكيد';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ثانية';
  }

  @override
  String get changeNumber => 'تغيير الرقم';

  @override
  String get errorInvalidPhone => 'هذا الرقم غير صحيح.';

  @override
  String get errorInvalidCode => 'الرمز غير صحيح. تحقق وأعد المحاولة.';

  @override
  String get errorSessionExpired => 'انتهت صلاحية الرمز. اطلب رمزا جديدا.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة. أعد المحاولة بعد بضع دقائق.';

  @override
  String get errorNetwork => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errorUnknown => 'حدث خطأ. أعد المحاولة.';

  @override
  String get profileTitle => 'ملفك الشخصي';

  @override
  String get myProfile => 'ملفي';

  @override
  String get nameLabel => 'الاسم الكامل';

  @override
  String get nameInvalid => 'أدخل اسمك (من 2 إلى 50 حرفا).';

  @override
  String get phoneReadOnlyLabel => 'الهاتف';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get districtLabel => 'الحي';

  @override
  String get districtHint => 'مثال: المعاريف، الحي الحسني، سيدي معروف…';

  @override
  String get districtInvalid => 'أدخل حيك.';

  @override
  String get tradesLabel => 'حرفك';

  @override
  String get tradesInvalid => 'اختر حرفة واحدة على الأقل.';

  @override
  String get artisanPendingNote =>
      'سيتم التحقق من حسابك كحرفي من طرف فريقنا قبل أن تتوصل بالطلبات.';

  @override
  String get finishSignUp => 'إنهاء التسجيل';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم حفظ الملف';

  @override
  String get saveError => 'تعذر الحفظ. تحقق من اتصالك وأعد المحاولة.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String helloName(String name) {
    return 'مرحبا $name';
  }
}
