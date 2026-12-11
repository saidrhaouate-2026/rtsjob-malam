// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'هاند';

  @override
  String get tagline => 'الحرفي المناسب، بالثمن المناسب، قريب منك.';

  @override
  String get welcomeQuestion => 'كيف تريد استعمال هاند؟';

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
  String get searchHint => 'حاجتك: تسرب، بريز، كليم…';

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
  String get districtHint => 'مثال: ملاباطا، إيبيريا، بني مكادة…';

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

  @override
  String get newRequestTitle => 'طلب جديد';

  @override
  String get tradeLabel => 'الحرفة';

  @override
  String get descriptionLabel => 'صف المشكل';

  @override
  String get descriptionHint =>
      'مثال: تسرب تحت مغسلة المطبخ، الماء يسيل بدون توقف.';

  @override
  String get descriptionInvalid => 'صف المشكل (10 أحرف على الأقل).';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get addVoice => 'رسالة صوتية';

  @override
  String get mediaComingSoon => 'الصور والرسائل الصوتية: قريبا.';

  @override
  String get addressLabel => 'عنوان التدخل';

  @override
  String get addressHint => 'الشارع، الرقم، الحي';

  @override
  String get addressInvalid => 'أدخل عنوان التدخل.';

  @override
  String get useMyLocation => 'استعمل موقعي';

  @override
  String get locationServiceDisabled => 'شغل تحديد الموقع (GPS) في هاتفك.';

  @override
  String get locationPermissionDenied =>
      'اسمح لهاند بالوصول إلى موقعك في إعدادات الهاتف.';

  @override
  String get locationUnavailable => 'تعذر تحديد الموقع. اكتب العنوان يدويا.';

  @override
  String get addressNotFound => 'العنوان غير موجود. وضحه أكثر أو استعمل موقعك.';

  @override
  String get locationFound => 'تم تحديد الموقع';

  @override
  String get whenLabel => 'متى؟';

  @override
  String get whenNow => 'الآن';

  @override
  String get whenToday => 'اليوم';

  @override
  String get whenSchedule => 'حدد موعدا';

  @override
  String get scheduleInvalid =>
      'اختر موعدا في المستقبل (بعد 30 دقيقة على الأقل).';

  @override
  String get priceLabel => 'ثمنك (اختياري)';

  @override
  String get priceHint => 'مثال: 150';

  @override
  String get priceInvalid => 'أدخل ثمنا بين 10 و100000 درهم.';

  @override
  String get priceNote =>
      'اتركه فارغا لتتوصل باقتراحات. اليد العاملة فقط، الأداء نقدا؛ قطع الغيار على حدة.';

  @override
  String get currencyDh => 'درهم';

  @override
  String get sendRequest => 'أرسل الطلب';

  @override
  String get requestSendError =>
      'تعذر إرسال الطلب. تحقق من اتصالك وأعد المحاولة.';

  @override
  String get requestSentTitle => 'طلبك';

  @override
  String get waitingOffers => 'في انتظار عروض الحرفيين…';

  @override
  String offersOpenFor(String time) {
    return 'العروض ممكنة لمدة $time';
  }

  @override
  String get requestExpired => 'انتهت المدة';

  @override
  String get requestExpiredHint => 'انتهت مدة 30 دقيقة لتلقي العروض.';

  @override
  String get offersAppearHere => 'ستظهر عروض الحرفيين هنا.';

  @override
  String get cancelRequest => 'إلغاء الطلب';

  @override
  String get cancelConfirm => 'إلغاء هذا الطلب؟';

  @override
  String get cancelConfirmYes => 'نعم، ألغ';

  @override
  String get keepRequest => 'لا، احتفظ به';

  @override
  String get requestCancelled => 'تم إلغاء الطلب';

  @override
  String get noPriceProposed => 'بدون ثمن مقترح';

  @override
  String get statusOpen => 'في انتظار العروض';

  @override
  String get statusAssigned => 'تم اختيار الحرفي';

  @override
  String get statusOnTheWay => 'في الطريق';

  @override
  String get statusOnSite => 'في عين المكان';

  @override
  String get statusDone => 'منتهي';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get requestNotFound => 'الطلب غير موجود.';

  @override
  String get proposedPrice => 'الثمن المقترح';

  @override
  String get accountPending => 'الحساب في انتظار التحقق';

  @override
  String get accountPendingHint =>
      'فريقنا يتحقق من حسابك. ستتوصل بالطلبات بمجرد التحقق منه.';

  @override
  String get accountSuspended => 'الحساب موقوف';

  @override
  String get accountSuspendedHint =>
      'حسابك لم يعد يتوصل بالطلبات. اتصل بفريق هاند.';

  @override
  String distanceKm(String km) {
    return '$km كلم';
  }

  @override
  String timeLeft(String time) {
    return 'باقي $time';
  }

  @override
  String acceptClientPrice(int price) {
    return 'قبول $price درهم';
  }

  @override
  String get proposeMyPrice => 'اقترح ثمني';

  @override
  String get noClientPriceHint => 'بدون ثمن مقترح: قدم عرضك';

  @override
  String myOfferSummary(int price, int eta) {
    return 'عرضك: $price درهم · $eta دقيقة';
  }

  @override
  String get editMyOffer => 'تعديل عرضي';

  @override
  String get offerWithdrawnLabel => 'تم سحب العرض';

  @override
  String get offerTitle => 'اقترح ثمني';

  @override
  String get yourPrice => 'ثمنك';

  @override
  String clientProposes(int price) {
    return 'الزبون يقترح $price درهم';
  }

  @override
  String get decreasePrice => 'خفض 10 دراهم';

  @override
  String get increasePrice => 'زيادة 10 دراهم';

  @override
  String get etaLabel => 'مدة الوصول';

  @override
  String etaMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get offerMessageLabel => 'رسالة للزبون (اختياري)';

  @override
  String get offerMessageHint => 'مثال: عندي قطع الغيار، يمكنني المجيء الآن.';

  @override
  String get sendOffer => 'أرسل العرض';

  @override
  String get updateOffer => 'حدث العرض';

  @override
  String get withdrawOffer => 'اسحب عرضي';

  @override
  String get offerSent => 'تم إرسال العرض للزبون';

  @override
  String get offerWithdrawn => 'تم سحب العرض';

  @override
  String get offerError => 'تعذر إرسال العرض. تحقق من اتصالك وأعد المحاولة.';

  @override
  String get requestNoLongerOpen => 'هذا الطلب لم يعد يقبل العروض.';

  @override
  String get laborOnlyNote =>
      'ثمن اليد العاملة، يؤدى نقدا في النهاية. قطع الغيار على حدة.';

  @override
  String get goingOnline => 'جاري تحديد موقعك…';

  @override
  String get loadRequestsError => 'تعذر تحميل الطلبات.';

  @override
  String get offersReceived => 'العروض المتوصل بها';

  @override
  String get verifiedBadge => 'موثق';

  @override
  String get newArtisan => 'جديد';

  @override
  String ratingValue(String rating, int count) {
    return '$rating ($count تقييم)';
  }

  @override
  String jobsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تدخلات',
      one: 'تدخل واحد',
      zero: 'لا تدخلات',
    );
    return '$_temp0';
  }

  @override
  String distanceAndEta(String km, int eta) {
    return '$km كلم · يصل خلال $eta دقيقة';
  }

  @override
  String etaOnly(int eta) {
    return 'يصل خلال $eta دقيقة';
  }

  @override
  String get acceptOffer => 'قبول';

  @override
  String get declineOffer => 'رفض';

  @override
  String get acceptConfirmTitle => 'قبول هذا العرض؟';

  @override
  String acceptConfirmBody(String name, int price) {
    return '$name مقابل $price درهم. سيتم رفض العروض الأخرى.';
  }

  @override
  String get acceptError => 'تعذر قبول العرض. أعد المحاولة.';

  @override
  String get offerDeclinedSnack => 'تم رفض العرض';

  @override
  String get artisanChosenTitle => 'الحرفي المختار';

  @override
  String arrivesIn(int eta) {
    return 'يصل خلال حوالي $eta دقيقة';
  }

  @override
  String agreedPrice(int price) {
    return 'الثمن المتفق عليه: $price درهم';
  }

  @override
  String get startCodeTitle => 'رمز البدء';

  @override
  String get startCodeHint =>
      'أعط هذا الرمز للحرفي عند وصوله: سيدخله لبدء التدخل. لا تعطه لأي شخص آخر.';

  @override
  String get missionsTitle => 'المهام المقبولة';

  @override
  String get missionAccepted => 'قبل الزبون عرضك';

  @override
  String get missionHint =>
      'توجه إلى العنوان المذكور. سيعطيك الزبون رمز البدء.';

  @override
  String get trackingComingSoon =>
      'التتبع المفصل (خريطة، مراحل، اتصال) في المرحلة القادمة.';

  @override
  String get stepAccepted => 'مقبولة';

  @override
  String get stepOnTheWay => 'في الطريق';

  @override
  String get stepOnSite => 'في عين المكان';

  @override
  String get stepDone => 'منتهية';

  @override
  String get callButton => 'اتصال';

  @override
  String get whatsappButton => 'واتساب';

  @override
  String get cannotOpenLink => 'تعذر فتح هذا التطبيق على هذا الهاتف.';

  @override
  String get priceDetailTitle => 'تفاصيل الثمن';

  @override
  String get laborLine => 'اليد العاملة';

  @override
  String get partsLine => 'قطع الغيار';

  @override
  String get partsExtra => 'على حدة، حسب الحاجة';

  @override
  String get cashLine => 'الأداء نقدا للحرفي في النهاية.';

  @override
  String get missionTitle => 'المهمة';

  @override
  String get openMission => 'عرض المهمة';

  @override
  String get clientLabel => 'الزبون';

  @override
  String get directionsButton => 'الطريق';

  @override
  String get imOnTheWay => 'أنا في الطريق';

  @override
  String get imArrived => 'وصلت: أدخل الرمز';

  @override
  String get finishJob => 'انتهى التدخل';

  @override
  String get enterCodeTitle => 'رمز البدء';

  @override
  String get enterCodeHint =>
      'اطلب من الزبون الرمز المكون من 4 أرقام الظاهر على هاتفه.';

  @override
  String get wrongCode => 'الرمز غير صحيح. تحقق مع الزبون.';

  @override
  String get confirmButton => 'تأكيد';

  @override
  String get finishConfirmTitle => 'هل انتهى التدخل؟';

  @override
  String finishConfirmBody(int price) {
    return 'ستتم دعوة الزبون لتقييمك. استلم $price درهم نقدا (بالإضافة إلى قطع الغيار إن وجدت).';
  }

  @override
  String statusOnTheWayClient(String name) {
    return '$name في الطريق';
  }

  @override
  String statusOnSiteClient(String name) {
    return '$name في عين المكان';
  }

  @override
  String get statusDoneClient => 'انتهى التدخل';

  @override
  String rateArtisanTitle(String name) {
    return 'قيم $name';
  }

  @override
  String get rateClientTitle => 'قيم الزبون';

  @override
  String get rateCommentHint => 'تعليق؟ (اختياري)';

  @override
  String get sendReview => 'أرسل التقييم';

  @override
  String get reviewThanks => 'شكرا على تقييمك!';

  @override
  String get reviewError => 'تعذر إرسال التقييم. أعد المحاولة.';

  @override
  String starsLabel(int count) {
    return '$count نجوم من 5';
  }

  @override
  String get missionCancelled => 'ألغى الزبون هذا الطلب.';

  @override
  String get doneTodayLabel => 'منتهية';

  @override
  String get adminMode => 'وضع المدير';

  @override
  String get adminTitle => 'الإدارة';

  @override
  String get tabArtisans => 'الحرفيون';

  @override
  String get tabRequests => 'الطلبات';

  @override
  String get filterPending => 'في الانتظار';

  @override
  String get filterApproved => 'موثقون';

  @override
  String get filterSuspended => 'موقوفون';

  @override
  String get noArtisansHere => 'لا يوجد حرفي في هذه اللائحة.';

  @override
  String get cinVerified => 'تم التحقق من البطاقة الوطنية';

  @override
  String get approveArtisan => 'توثيق';

  @override
  String get suspendArtisan => 'إيقاف';

  @override
  String get reactivateArtisan => 'إعادة التفعيل';

  @override
  String joinedOn(String date) {
    return 'سجل في $date';
  }

  @override
  String get last24h => 'آخر 24 ساعة';

  @override
  String get noRecentRequests => 'لا توجد طلبات في آخر 24 ساعة.';

  @override
  String get artisanApprovedSnack => 'تم توثيق الحرفي';

  @override
  String get artisanSuspendedSnack => 'تم إيقاف الحرفي';

  @override
  String suspendConfirmTitle(String name) {
    return 'إيقاف $name؟';
  }

  @override
  String get suspendConfirmBody => 'لن يتوصل بأي طلب حتى إعادة تفعيله.';

  @override
  String get approveNeedsCin => 'تحقق أولا من البطاقة الوطنية للحرفي.';

  @override
  String get unknownName => '(بدون اسم)';

  @override
  String get seeButton => 'عرض';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get removeMedia => 'حذف';

  @override
  String get recordVoice => 'رسالة صوتية';

  @override
  String recordingVoice(String time) {
    return 'جاري التسجيل… $time';
  }

  @override
  String get stopRecording => 'إيقاف';

  @override
  String voiceRecorded(String time) {
    return 'رسالة صوتية ($time)';
  }

  @override
  String get playVoice => 'استماع';

  @override
  String get pauseVoice => 'إيقاف مؤقت';

  @override
  String get micDenied => 'اسمح لهاند باستعمال الميكروفون في إعدادات الهاتف.';

  @override
  String get maxPhotosReached => '3 صور كحد أقصى.';

  @override
  String get mediaHint => 'حتى 3 صور ورسالة صوتية مدتها 60 ثانية.';

  @override
  String get mediaUploadError =>
      'تم إرسال الطلب، لكن تعذر إرفاق الصور أو الرسالة الصوتية.';

  @override
  String get photosTitle => 'الصور';

  @override
  String get profileEarningsTitle => 'الملف والمداخيل';

  @override
  String get verificationsTitle => 'التحقق';

  @override
  String get phoneVerified => 'تم التحقق من الهاتف';

  @override
  String get cinVerifiedLabel => 'تم التحقق من البطاقة الوطنية';

  @override
  String get cinPending => 'البطاقة الوطنية في انتظار التحقق';

  @override
  String get accountApproved => 'الحساب موثق';

  @override
  String get earningsTitle => 'مداخيلي';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get totalJobs => 'التدخلات';

  @override
  String get averageRating => 'متوسط التقييم';

  @override
  String get noRatingYet => 'لا توجد تقييمات بعد';

  @override
  String get aboutTitle => 'التعريف';

  @override
  String get aboutEmpty => 'عرف بنفسك في بضعة أسطر: تخصصاتك، خبرتك…';

  @override
  String yearsExperience(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنوات خبرة',
      one: 'سنة خبرة',
      zero: 'مبتدئ',
    );
    return '$_temp0';
  }

  @override
  String get editAbout => 'تعديل التعريف';

  @override
  String get bioLabel => 'تعريفك';

  @override
  String get yearsLabel => 'سنوات الخبرة';

  @override
  String get portfolioTitle => 'أعمالي';

  @override
  String get portfolioEmpty => 'أضف صورا لأعمالك: تطمئن الزبناء.';

  @override
  String get addPortfolioPhoto => 'إضافة صورة';

  @override
  String get portfolioMax => '6 صور كحد أقصى.';

  @override
  String get reviewsTitle => 'آراء الزبناء';

  @override
  String get noReviewsYet => 'لا توجد آراء بعد.';

  @override
  String get editMyInfo => 'تعديل معلوماتي';

  @override
  String jobsInPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تدخلات',
      one: 'تدخل واحد',
      zero: 'لا تدخلات',
    );
    return '$_temp0';
  }

  @override
  String get tradeMasonry => 'البناء';

  @override
  String get tradeTiling => 'الزليج والبلاط';

  @override
  String get tradePlaster => 'الجبس';

  @override
  String get tradeAluminium => 'الألمنيوم والزجاج';

  @override
  String get tradeIronwork => 'الحدادة واللحام';

  @override
  String get tradeWaterproofing => 'العزل المائي';

  @override
  String get tradeAppliances => 'إصلاح الأجهزة المنزلية';

  @override
  String get tradeGardening => 'البستنة';

  @override
  String get tradeCleaning => 'التنظيف';

  @override
  String get tradeMoving => 'نقل الأثاث';

  @override
  String allTrades(int count) {
    return 'كل الحرف ($count)';
  }

  @override
  String get allTradesTitle => 'اختر حرفة';

  @override
  String get myTrades => 'حرفي';

  @override
  String get cityInvalid => 'اختر مدينتك';

  @override
  String get profilePhoto => 'صورة الملف الشخصي (اختيارية)';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get deleteAccount => 'حذف حسابي';

  @override
  String get deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'سيتم حذف ملفك الشخصي وصورك وبطاقة الحرفي نهائياً، وإلغاء طلباتك المفتوحة. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteAccountConfirm => 'حذف نهائياً';

  @override
  String get deleteAccountDone => 'جارٍ حذف حسابك.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get signUpTitle => 'التسجيل';

  @override
  String get welcomeClientTitle => 'زبون';

  @override
  String get welcomeArtisanTitle => 'حرفي';

  @override
  String get alreadyAccount => 'لديك حساب بالفعل؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUpAsClient => 'تسجيل كزبون';

  @override
  String get signUpAsArtisan => 'تسجيل كحرفي';

  @override
  String get firstNameLabel => 'الاسم الشخصي';

  @override
  String get lastNameLabel => 'الاسم العائلي';

  @override
  String get namePartInvalid => 'أدخل من 1 إلى 30 حرفا.';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get themeAuto => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeAutoHint => 'فاتح في وضع الزبون، داكن في وضع الحرفي.';

  @override
  String get signInSubtitle => 'أدخل رقم هاتفك وكلمة المرور.';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordConfirmLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordTooShort => '8 أحرف على الأقل.';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get createPasswordTitle => 'أنشئ كلمة المرور';

  @override
  String get newPasswordTitle => 'كلمة مرور جديدة';

  @override
  String get passwordExplain =>
      'ستدخل بعد ذلك برقمك وكلمة المرور هذه، دون رمز SMS.';

  @override
  String get passwordSaved => 'تم حفظ كلمة المرور.';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get errorWrongPassword => 'الرقم أو كلمة المرور غير صحيحة.';

  @override
  String get errorWeakPassword => 'كلمة المرور بسيطة جداً. اختر كلمة أطول.';

  @override
  String get errorRecentLogin =>
      'لأمانك، سجّل الخروج ثم استعمل «نسيت كلمة المرور».';

  @override
  String get resetPasswordHint =>
      'سنتحقق من رقمك عبر SMS، ثم تختار كلمة مرور جديدة.';

  @override
  String get clientOnlyNotice =>
      'هذا الرقم مسجل كزبون ولا يمكنه أن يصبح حرفياً. لتقديم خدماتك، سجّل كحرفي برقم آخر.';

  @override
  String get termsAcceptPrefix => 'قرأت وأوافق على ';

  @override
  String get termsConditions => 'شروط الاستخدام';

  @override
  String get termsAnd => ' و';

  @override
  String get termsPrivacy => 'سياسة الخصوصية';

  @override
  String get termsDataConsent =>
      '، بما في ذلك الاحتفاظ بمعطياتي الشخصية لتشغيل الخدمة.';

  @override
  String get termsRequired => 'يجب الموافقة على الشروط للمتابعة.';

  @override
  String get termsTitle => 'شروط الاستخدام';

  @override
  String get termsIntro =>
      'لمواصلة استعمال هاند، يرجى قراءة شروط الاستخدام وسياسة الخصوصية والموافقة عليها.';

  @override
  String get termsAcceptButton => 'موافقة ومتابعة';

  @override
  String get relaunchRequest => 'إعادة نشر طلبي';

  @override
  String relaunchesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يمكنك إعادة النشر $count مرات',
      one: 'يمكنك إعادة النشر مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get noMoreRelaunch =>
      'لا يمكن إعادة نشر هذا الطلب مرة أخرى. يمكنك نشر طلب جديد.';

  @override
  String get requestRelaunched =>
      'تم إعادة نشر الطلب: تم إخبار الحرفيين القريبين.';

  @override
  String get mapTitle => 'الحرفيون بالقرب مني';

  @override
  String get mapOpen => 'عرض الحرفيين بالقرب مني';

  @override
  String get mapApprox =>
      'مواقع تقريبية (± 500 م) للحرفيين المتاحين الآن، على بعد أقل من 10 كم.';

  @override
  String get mapFallbackCenter =>
      'موقع الهاتف غير متوفر: الخريطة متمركزة على طنجة.';

  @override
  String get mapAllTrades => 'الكل';

  @override
  String get mapEmpty =>
      'لا يوجد حرفي متاح بالقرب منك حالياً. انشر طلبك وسيتم إخبار الحرفيين عند اتصالهم.';

  @override
  String get mapRequest => 'اطلب';

  @override
  String get searchNoResult => 'لم أجد: عرض كل الحرف';

  @override
  String get searchNoResultHint => 'انشر طلبك واختر الحرفة.';

  @override
  String get myRequestsTitle => 'طلباتي';

  @override
  String get myRequestsEmpty => 'لم تنشر أي طلب بعد.';

  @override
  String get myJobsTitle => 'تدخلاتي';

  @override
  String get myJobsEmpty => 'لا توجد تدخلات حالياً. اقبل طلباً للبدء.';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get moreOptions => 'خيارات أخرى';

  @override
  String get report => 'إبلاغ';

  @override
  String get block => 'حظر';

  @override
  String get unblock => 'إلغاء الحظر';

  @override
  String blockTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get blockBody =>
      'لن ترى عروضه أو طلباته بعد الآن، ولن يستطيع تقديم عروض لك. يمكنك إلغاء الحظر من ملفك الشخصي.';

  @override
  String get blockedDone => 'تم الحظر.';

  @override
  String get reportTitle => 'لماذا تبلغ؟';

  @override
  String get reportComment => 'تفاصيل (اختياري)';

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportSent => 'شكراً. سيراجع فريق هاند بلاغك.';

  @override
  String get reasonBehavior => 'سلوك غير لائق';

  @override
  String get reasonFraud => 'احتيال أو نصب';

  @override
  String get reasonOffensive => 'محتوى مسيء (صورة، نص، تقييم)';

  @override
  String get reasonFake => 'حساب مزيف';

  @override
  String get reasonNoShow => 'لم يحضر';

  @override
  String get reasonOther => 'آخر';

  @override
  String get blockedUsersTitle => 'الأشخاص المحظورون';

  @override
  String get blockedUsersEmpty => 'لم تحظر أي شخص.';

  @override
  String get tabReports => 'البلاغات';

  @override
  String get reportsEmpty => 'لا توجد بلاغات للمعالجة.';

  @override
  String get markResolved => 'تمت المعالجة';

  @override
  String reportedBy(String uid) {
    return 'أبلغ عنه $uid';
  }

  @override
  String clientOfRequest(String trade) {
    return 'زبون ($trade)';
  }

  @override
  String get reviewAuthor => 'صاحب التقييم';

  @override
  String get sharingPosition =>
      'يتم مشاركة موقعك مع الزبون أثناء الطريق (والشاشة مفتوحة).';

  @override
  String get waitingArtisanPosition => 'في انتظار موقع الحرفي…';

  @override
  String artisanDistance(String km) {
    return 'الحرفي على بعد $km كم';
  }

  @override
  String positionUpdated(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'تم التحديث قبل $minutes دقائق',
      one: 'تم التحديث قبل دقيقة',
      zero: 'تم التحديث الآن',
    );
    return '$_temp0';
  }

  @override
  String get inviteTitle => 'ادعُ أصدقاءك';

  @override
  String get inviteClientHint => 'شارك هاند عبر واتساب أو SMS';

  @override
  String get inviteArtisanHint => 'ادعُ حرفيين آخرين للانضمام إلى هاند';

  @override
  String get inviteSubject => 'هاند: الحرفي المناسب بالثمن المناسب';

  @override
  String inviteMessageClient(String link) {
    return 'أدعوك لتجربة هاند: تنشر حاجتك (سباك، كهربائي، صباغ…)، يقترح عليك الحرفيون القريبون أثمنتهم وتختار. حمّل التطبيق من هنا: $link';
  }

  @override
  String inviteMessageArtisan(String link) {
    return 'واش نتا حرفي؟ مع هاند كتوصل بطلبات الزبناء القريبين منك وكتقترح الثمن ديالك. سجّل من هنا: $link';
  }

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get modeClient => 'وضع الزبون';

  @override
  String get modeArtisan => 'وضع الحرفي';

  @override
  String get continueWithGoogle => 'المتابعة بحساب Google';

  @override
  String get googleHint =>
      'بحساب Gmail الموجود في هاتفك: بدون رمز SMS ولا كلمة مرور.';

  @override
  String get orWithPhone => 'أو برقم هاتفك';

  @override
  String get phoneForCallsLabel => 'رقم هاتفك المحمول';

  @override
  String get phoneForCallsHelp =>
      'يستعمله الزبون والحرفي للاتصال ببعضهما. لا يمكن تغييره بعد ذلك.';

  @override
  String get typePrice => 'أدخل ثمني';

  @override
  String get typePriceTitle => 'ثمنك (اليد العاملة)';

  @override
  String get methodPhone => 'رقم الهاتف';

  @override
  String get methodGoogle => 'البريد الإلكتروني';

  @override
  String get orWord => 'أو';

  @override
  String get feedbackTitle => 'الإبلاغ عن مشكلة';

  @override
  String get feedbackIntro =>
      'خلل، شيء صعب الفهم، أو فكرة؟ اكتب لنا: كل ملاحظة تساعدنا على تحسين «هاند».';

  @override
  String get feedbackBug => 'مشكلة';

  @override
  String get feedbackIdea => 'فكرة';

  @override
  String get feedbackOther => 'أخرى';

  @override
  String get feedbackMessageLabel => 'رسالتك';

  @override
  String get feedbackMessageHint => 'مثال: في شاشة العروض، زر القبول لا يعمل.';

  @override
  String get feedbackTooShort => 'صف المشكلة ببضع كلمات (10 أحرف على الأقل).';

  @override
  String get feedbackAddScreenshot => 'إرفاق لقطة شاشة';

  @override
  String get feedbackScreenshotAdded => 'تم إرفاق لقطة الشاشة';

  @override
  String get feedbackScreenshotHelp =>
      'نصيحة: التقط الشاشة (زر التشغيل + خفض الصوت)، ثم اخترها هنا.';

  @override
  String get feedbackSend => 'إرسال';

  @override
  String get feedbackSent => 'شكراً! تم إرسال رسالتك إلى فريق «هاند».';

  @override
  String get feedbackError =>
      'تعذر إرسال الرسالة. تحقق من الاتصال وأعد المحاولة.';

  @override
  String get tabFeedback => 'الملاحظات';

  @override
  String get feedbackEmpty => 'لا توجد ملاحظات للمعالجة.';

  @override
  String get feedbackSeeScreenshot => 'عرض اللقطة';

  @override
  String get introSkip => 'تخطي';

  @override
  String get introNext => 'التالي';

  @override
  String get introStart => 'ابدأ';

  @override
  String get intro1Title => 'انشر حاجتك';

  @override
  String get intro1Body =>
      'سبّاك، كهربائي، صبّاغ… صف المشكلة بصورة أو رسالة صوتية، واقترح ثمنك إن أردت.';

  @override
  String get intro2Title => 'توصّل بالعروض';

  @override
  String get intro2Body =>
      'يرد عليك الحرفيون القريبون بثمنهم ومدة وصولهم. قارن تقييماتهم وعدد تدخلاتهم.';

  @override
  String get intro3Title => 'اختر وتابع';

  @override
  String get intro3Body =>
      'اقبل العرض الذي يناسبك، تابع الحرفي حتى يصل إليك، ادفع نقداً ثم قيّمه.';

  @override
  String get tabStats => 'إحصائيات';

  @override
  String get statsUsers => 'المسجلون';

  @override
  String get statsRequests => 'الطلبات المنشورة';

  @override
  String get statsJobs => 'التدخلات';

  @override
  String get statsArtisans => 'الحرفيون';

  @override
  String get statsToHandle => 'للمعالجة';

  @override
  String get statsToday => 'اليوم';

  @override
  String get stats7Days => 'آخر 7 أيام';

  @override
  String get statsTotal => 'المجموع';

  @override
  String get statsMatched => 'تم اختيار حرفي';

  @override
  String get statsDone => 'منتهية';

  @override
  String get statsOnline => 'متاحون الآن';

  @override
  String get statsApproved => 'مقبولون';

  @override
  String get statsPending => 'في الانتظار';

  @override
  String get statsPullHint => 'اسحب إلى الأسفل للتحديث.';

  @override
  String get statsError => 'تعذر تحميل الإحصائيات.';

  @override
  String get counterOfferButton => 'اقترح ثمني';

  @override
  String get counterDialogTitle => 'اقترح ثمنك';

  @override
  String counterDialogBody(String name, int price) {
    return '$name يطلب $price درهم. اقترح ثمناً أقل: يمكنه قبوله أو الإبقاء على ثمنه.';
  }

  @override
  String counterLeft(int count) {
    return 'الاقتراحات المتبقية: $count';
  }

  @override
  String get counterSend => 'إرسال اقتراحي';

  @override
  String get counterSentSnack => 'تم إرسال اقتراحك إلى الحرفي.';

  @override
  String counterPendingLabel(int price, String name) {
    return 'اقتراحك: $price درهم · في انتظار رد $name';
  }

  @override
  String counterAcceptedLabel(String name) {
    return '$name قبل ثمنك.';
  }

  @override
  String counterDeclinedLabel(String name) {
    return '$name احتفظ بثمنه.';
  }

  @override
  String get counterError => 'تعذر إرسال الاقتراح. حاول مرة أخرى.';

  @override
  String counterReceived(int price) {
    return 'الزبون يقترح $price درهم';
  }

  @override
  String counterReceivedHint(int price) {
    return 'عرضك: $price درهم. اقبل ثمنه أو احتفظ بثمنك.';
  }

  @override
  String acceptCounter(int price) {
    return 'قبول $price درهم';
  }

  @override
  String get keepMyPrice => 'الإبقاء على ثمني';

  @override
  String get counterAcceptedSnack => 'تم قبول الثمن. يمكن للزبون الآن اختيارك.';

  @override
  String get counterKeptSnack => 'احتفظت بثمنك.';

  @override
  String counterSectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زبناء يقترحون ثمناً آخر',
      one: 'زبون يقترح ثمناً آخر',
    );
    return '$_temp0';
  }

  @override
  String get otherRequestsTitle => 'طلبات أخرى';

  @override
  String get offerAlreadyDeclined => 'عرضك مرفوض مسبقاً';

  @override
  String get offerAlreadyWithdrawn =>
      'لقد سحبت عرضك: لا يمكن إرسال عرض جديد لهذا الطلب.';

  @override
  String declinedOffersTitle(int count) {
    return 'العروض المرفوضة ($count)';
  }

  @override
  String get reconsiderOffer => 'استرجاع هذا العرض';

  @override
  String get offerReconsideredSnack =>
      'تم استرجاع العرض: يمكنك قبوله أو اقتراح ثمنك.';

  @override
  String get artisanOnline => 'متاح';

  @override
  String get artisanOffline => 'غير متصل';

  @override
  String get republishRequest => 'إعادة نشر الطلب';

  @override
  String get republishHint =>
      'سيتم تحضير طلب جديد بنفس المعلومات. أضف صورك أو رسالتك الصوتية من جديد إن لزم.';

  @override
  String get chatWithClient => 'محادثة مع الزبون';

  @override
  String chatWithArtisan(String name) {
    return 'محادثة مع $name';
  }

  @override
  String get askClient => 'اطرح سؤالاً على الزبون';

  @override
  String get messageArtisan => 'رسالة';

  @override
  String get chatHint => 'اكتب رسالة…';

  @override
  String get chatEmptyArtisan =>
      'تحتاج توضيحاً؟ اطرح أسئلتك على الزبون: تفاصيل المشكل، صور، طريقة الوصول…';

  @override
  String get chatEmptyClient => 'لا توجد رسائل بعد.';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatAddPhoto => 'إرسال صورة';

  @override
  String get chatRecordVoice => 'رسالة صوتية';

  @override
  String get chatCancelVoice => 'إلغاء';

  @override
  String get chatSendVoice => 'إرسال الصوت';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get chatVoice => 'رسالة صوتية';

  @override
  String get chatClosed => 'المحادثة مغلقة: هذا الطلب لم يعد جارياً.';

  @override
  String get chatUnavailable => 'هذا الطلب لم يعد متاحاً.';

  @override
  String get chatSendError => 'لم تُرسل الرسالة. تحقق من الاتصال.';

  @override
  String get chatSectionTitle => 'أسئلة الحرفيين';

  @override
  String get chatNew => 'رسالة جديدة';
}
