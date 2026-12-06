// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'LifeReel';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get continueButton => 'Devam';

  @override
  String get continueAction => 'Devam Et';

  @override
  String get back => 'Geri';

  @override
  String get goBack => 'Geri Dön';

  @override
  String get create => 'Oluştur';

  @override
  String get save => 'Kaydet';

  @override
  String get add => 'Ekle';

  @override
  String get delete => 'Sil';

  @override
  String get replace => 'Değiştir';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get shareFilm => 'Filmi Paylaş';

  @override
  String get recreateFilm => 'Yeniden Oluştur';

  @override
  String get createFilm => 'Filmi Oluştur';

  @override
  String get tapPosterToWatch => 'İzlemek için afişe dokunun';

  @override
  String get processing => 'İşleniyor…';

  @override
  String get later => 'Sonra';

  @override
  String get review => 'İncele';

  @override
  String versionLabel(String version) {
    return 'LifeReel v$version';
  }

  @override
  String filmStepSemantics(String stepLabel, int currentStep, int totalSteps) {
    return 'Film adımı: $stepLabel ($currentStep/$totalSteps)';
  }

  @override
  String get channelDefaultName => 'Hayatım';

  @override
  String get language => 'Dil';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get today => 'Bugün';

  @override
  String get films => 'Filmler';

  @override
  String get active => 'Aktif';

  @override
  String get none => 'Yok';

  @override
  String get yearly => 'Yıllık';

  @override
  String get monthly => 'Aylık';

  @override
  String get bestValue => 'En iyi değer';

  @override
  String get plusLabel => 'Plus';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingStartToday => 'Bugünden başla';

  @override
  String get onboardingTagline => 'Her gün bir saniye.';

  @override
  String get onboardingDayTitle => 'Bir gün. Bir saniye.';

  @override
  String get onboardingDayBody =>
      'Fotoğraf veya video seç,\n1 sn\'lik pencereyi kaydır, kaydet.';

  @override
  String get onboardingMonthTitle => 'Ayın sonunda film hazır.';

  @override
  String get onboardingMonthBody => 'Eksik günler atlanır.\nFilm yine oluşur.';

  @override
  String get onboardingPlusTeaser =>
      'Yıllık film, fon müziği ve yüksek kaliteli dışa aktarma.';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsLayoutMonth => 'Ay';

  @override
  String get settingsLayoutList => 'Liste';

  @override
  String get settingsLayoutHintMonth => 'Tek ay. Kısa adlar yana kayar.';

  @override
  String get settingsLayoutHintYear => 'Aylar üst üste, günleri açık.';

  @override
  String get settingsChannelView => 'Kanal Görünümü';

  @override
  String get settingsChannelViewName => 'İsim';

  @override
  String get settingsChannelViewAvatar => 'Avatar';

  @override
  String get settingsChannelViewNameHint =>
      'Kanal butonlarında kanal adı metin olarak gösterilir.';

  @override
  String get settingsChannelViewAvatarHint =>
      'Kanal butonlarında profil resmi veya baş harf gösterilir.';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsSubscription => 'Abonelik';

  @override
  String get settingsPlusActive => 'LifeReel Plus (Aktif)';

  @override
  String get settingsUpgradeToPlus => 'LifeReel Plus\'a Geç';

  @override
  String get settingsDeveloper => 'Geliştirici';

  @override
  String get settingsShowOnboarding => 'Tanıtımı baştan göster (Onboarding)';

  @override
  String get settingsAddDemoDays => 'Demo günleri ekle';

  @override
  String get settingsMotorPoc => 'Motor PoC';

  @override
  String get settingsUnlockPlus => 'Plus kilidini aç';

  @override
  String get settingsLockFeatures => 'Özellikleri kilitle';

  @override
  String get plusReasonDiscoverBenefits => 'Tüm Plus avantajlarını keşfet';

  @override
  String get seedStarting => 'Başlıyor…';

  @override
  String calendarYearFilmUnavailableTitle(int year) {
    return '$year Yıllık Filmi Hazır Değil';
  }

  @override
  String get calendarYearFilmUnavailableBody =>
      'Yıllık film oluşturabilmek için bu yıla ait en az 1 ayın filminin önceden oluşturulmuş olması gerekir.';

  @override
  String calendarYearFilmUnavailableHint(int year) {
    return 'Henüz $year yılına ait hazır bir aylık film bulunmuyor. Önce aylık filmleri oluşturmalısınız.';
  }

  @override
  String calendarCreateMonthFilmCta(String monthName) {
    return '$monthName Filmini Oluştur';
  }

  @override
  String get calendarAddSecondToday => 'Bugüne Saniye Ekle';

  @override
  String get calendarAddSecondTodayLower => 'Bugüne saniye ekle';

  @override
  String calendarEmptyMonthTitle(String monthName) {
    return '$monthName Boş';
  }

  @override
  String get calendarEmptyMonthBody =>
      'Aylık film oluşturabilmek için bu aya ait en az 1 günün doldurulmuş olması gerekir.';

  @override
  String get calendarEmptyMonthHint =>
      'Henüz an kaydetmediniz. Hemen bugünden bir saniye ekleyerek başlayabilirsiniz.';

  @override
  String get calendarEmptyChannelHint =>
      'Bu kanal boş. Bugünden bir saniye ekle.';

  @override
  String calendarMonthFilmMenuItem(String monthName) {
    return 'Aylık film ($monthName)';
  }

  @override
  String calendarYearFilmMenuItem(int year) {
    return '$year yıllık film';
  }

  @override
  String calendarBannerJobMessage(String dayId, String message) {
    return '$dayId · $message';
  }

  @override
  String get dayCellFutureBlocked => 'Gelecek günlere an eklenemez.';

  @override
  String dayCellSemanticsFuture(String dayLabel) {
    return '$dayLabel, henüz gelmedi';
  }

  @override
  String dayCellSemanticsSaved(String dayLabel) {
    return '$dayLabel, an kaydedildi';
  }

  @override
  String dayCellSemanticsTodayEmpty(String dayLabel) {
    return '$dayLabel, bugün boş';
  }

  @override
  String dayCellSemanticsEmpty(String dayLabel) {
    return '$dayLabel, boş gün';
  }

  @override
  String get channelBarManage => 'Kanallar';

  @override
  String get monthJanuary => 'Ocak';

  @override
  String get monthFebruary => 'Şubat';

  @override
  String get monthMarch => 'Mart';

  @override
  String get monthApril => 'Nisan';

  @override
  String get monthMay => 'Mayıs';

  @override
  String get monthJune => 'Haziran';

  @override
  String get monthJuly => 'Temmuz';

  @override
  String get monthAugust => 'Ağustos';

  @override
  String get monthSeptember => 'Eylül';

  @override
  String get monthOctober => 'Ekim';

  @override
  String get monthNovember => 'Kasım';

  @override
  String get monthDecember => 'Aralık';

  @override
  String get monthShortJanuary => 'Oca';

  @override
  String get monthShortFebruary => 'Şub';

  @override
  String get monthShortMarch => 'Mar';

  @override
  String get monthShortApril => 'Nis';

  @override
  String get monthShortMay => 'May';

  @override
  String get monthShortJune => 'Haz';

  @override
  String get monthShortJuly => 'Tem';

  @override
  String get monthShortAugust => 'Ağu';

  @override
  String get monthShortSeptember => 'Eyl';

  @override
  String get monthShortOctober => 'Eki';

  @override
  String get monthShortNovember => 'Kas';

  @override
  String get monthShortDecember => 'Ara';

  @override
  String get weekdayMondayShort => 'Pt';

  @override
  String get weekdayTuesdayShort => 'Sa';

  @override
  String get weekdayWednesdayShort => 'Ça';

  @override
  String get weekdayThursdayShort => 'Pe';

  @override
  String get weekdayFridayShort => 'Cu';

  @override
  String get weekdaySaturdayShort => 'Ct';

  @override
  String get weekdaySundayShort => 'Pz';

  @override
  String dateMonthYearFormat(String monthName, int year) {
    return '$monthName $year';
  }

  @override
  String dateDayMonthYearFormat(int day, String monthName, int year) {
    return '$day $monthName $year';
  }

  @override
  String dateDayMonthFormat(int day, String monthName) {
    return '$day $monthName';
  }

  @override
  String dateDayShortMonthFormat(int day, String monthName) {
    return '$day $monthName';
  }

  @override
  String get channelsManageTitle => 'Kanalları Yönet';

  @override
  String get channelsCreateTitle => 'Yeni Kanal Ekle';

  @override
  String get channelsEditTitle => 'Kanalı Düzenle';

  @override
  String get channelsEditHint =>
      'Kanalın üzerine dokunarak adını, avatarını veya rengini düzenleyebilirsiniz.';

  @override
  String get channelsCreateButton => 'Yeni Kanal Oluştur';

  @override
  String channelsUpdateMessage(String channelName) {
    return '$channelName kanalı güncellendi';
  }

  @override
  String get channelsDeleteMinOne => 'En az bir kanal bulunmalıdır.';

  @override
  String channelsDeleteConfirmTitle(String channelName) {
    return '$channelName silinsin mi?';
  }

  @override
  String get channelsDeleteConfirmBody =>
      'Bu kanala ait kaydedilmiş tüm anlar ve video klipleri cihazınızdan silinecektir.';

  @override
  String channelsDeletedMessage(String channelName) {
    return '$channelName kanalı silindi';
  }

  @override
  String get channelsActiveBadge => 'Aktif';

  @override
  String channelsMomentCount(int count) {
    return '$count an kaydedildi';
  }

  @override
  String get channelsEditTooltip => 'Kanalı Düzenle';

  @override
  String get channelsDefaultBadge => 'Varsayılan';

  @override
  String get channelsDeleteTooltip => 'Kanalı Sil';

  @override
  String get channelsAvatarPickGallery => 'Galeriden Seç';

  @override
  String get channelsAvatarPickCamera => 'Kamerayla Çek';

  @override
  String get channelsAvatarRemove => 'Avatarı Kaldır';

  @override
  String get channelsAvatarTapHint => 'Avatarı değiştirmek için dokunun';

  @override
  String get channelsNameLabel => 'Kanal Adı';

  @override
  String get channelsNameHint => 'Örn. Aile, Seyahat, Spor';

  @override
  String get channelsColorLabel => 'Kanal Rengi';

  @override
  String get channelsCreatePlusReason => 'Yeni kanal için Plus';

  @override
  String get addMomentPickTitle => 'Bir saniye seç';

  @override
  String get addMomentPickBody =>
      'Fotoğraflar 1 saniyeyi paylaşır. Video için 1 saniyelik pencereyi kaydırırsın.';

  @override
  String get addMomentGalleryVideoTitle => 'Galeriden Video';

  @override
  String get addMomentGalleryVideoSubtitle => '1 sn kırp';

  @override
  String get addMomentGalleryPhotoTitle => 'Galeriden Foto';

  @override
  String get addMomentGalleryPhotoSubtitle => '1-5 fotoğraf';

  @override
  String get addMomentCameraVideoTitle => 'Video Çek';

  @override
  String get addMomentCameraVideoSubtitle => 'Kamera';

  @override
  String get addMomentCameraPhotoTitle => 'Fotoğraf Çek';

  @override
  String get addMomentCameraPhotoSubtitle => 'Kamera';

  @override
  String get addMomentSaveSingle => 'Bu Anı Kaydet';

  @override
  String get addMomentSaveMultiple => 'Fotoğrafları Kaydet';

  @override
  String get addMomentVideoTooShort => 'Video en az 1 saniye olmalı';

  @override
  String addMomentPhotoCountShared(int count, String seconds) {
    return '$count fotoğraf · $seconds sn paylaşılır';
  }

  @override
  String get addMomentDurationLabel => 'Klip süresi';

  @override
  String get addMomentDurationPlusHint => '1 sn ücretsiz · uzun anlar Plus ile';

  @override
  String addMomentDurationSeconds(String seconds) {
    return '$seconds sn';
  }

  @override
  String get plusReasonClipDuration => 'Uzun anlar için Plus';

  @override
  String get addMomentReorderPhotos => 'Sürükle & Sırala';

  @override
  String get addMomentPhotoPickError => 'Fotoğraf seçilemedi.';

  @override
  String get addMomentVideoOpenError => 'Video açılamadı.';

  @override
  String momentReplaceTitle(String when) {
    return '$when değiştirilsin mi?';
  }

  @override
  String momentDeleteTitle(String when) {
    return '$when silinsin mi?';
  }

  @override
  String get filmStepCheck => 'Kontrol';

  @override
  String get filmStepMusic => 'Müzik';

  @override
  String get filmStepCreate => 'Oluştur';

  @override
  String get filmStepMonths => 'Aylar';

  @override
  String get filmBackgroundContinueInfo =>
      'Uygulamayı kapatsanız dahi birleştirme arka planda devam eder ve tamamlandığında bildirim alırsınız.';

  @override
  String get filmBackgroundContinueInfoIos =>
      'Film hazır olana kadar LifeReel\'i açık tutun. Uygulamadan uzun süre çıkarsanız filmi yeniden oluşturmanız gerekebilir.';

  @override
  String get filmRenderQueueError => 'Film kuyruğa alınamadı';

  @override
  String get filmRenderFailedTitle => 'Film Oluşturulamadı';

  @override
  String get filmRenderFailedMessage => 'Film oluşturulurken bir sorun oluştu.';

  @override
  String get monthFilmReadyUpsellTitle => 'Filmin hazır';

  @override
  String get monthFilmReadyUpsellBody =>
      'Hemen izle. Plus ile filigranı kaldırabilir ve kendi müziğini kullanabilirsin.';

  @override
  String monthFilmTitleReady(String monthName) {
    return '$monthName filmin hazır';
  }

  @override
  String monthFilmTitlePlain(String monthName) {
    return '$monthName filmi';
  }

  @override
  String monthFilmNoMoments(String monthName) {
    return '$monthName için henüz an eklenmedi. Önce bir an ekle.';
  }

  @override
  String monthFilmAllDaysFilled(int filledDays, int totalDays) {
    return 'Bütün günler dolu ($filledDays/$totalDays).';
  }

  @override
  String monthFilmMissingDays(int missingDays, int filledDays, int totalDays) {
    return '$missingDays gün atlandı ($filledDays/$totalDays). Eksik günler filme girmez.';
  }

  @override
  String monthFilmAddMomentCta(String monthName) {
    return '$monthName için an ekle';
  }

  @override
  String get monthFilmDayCheckTitle => 'Gün Kontrolü';

  @override
  String get monthFilmDayCheckBody =>
      'Filminizin uzunluğu ve eksik günler kontrol ediliyor.';

  @override
  String monthFilmSummaryTitle(String monthName) {
    return '$monthName Özeti';
  }

  @override
  String get monthFilmSummaryFilledDays => 'Dolu Günler';

  @override
  String get monthFilmSummaryMissingDays => 'Eksik Günler';

  @override
  String get monthFilmSummaryEstimatedDuration => 'Tahmini Film Süresi';

  @override
  String monthFilmSummaryDaysValue(int count) {
    return '$count gün';
  }

  @override
  String monthFilmSummarySecondsValue(int count) {
    return '$count saniye';
  }

  @override
  String monthFilmProceedWithMissing(int missingDays, int filledDays) {
    return '$missingDays gün eksik. Eksik günler siyah kare yapılmadan atlanacak ve $filledDays saniyelik kesintisiz video oluşturulacaktır. Devam etmek istiyor musunuz?';
  }

  @override
  String monthFilmProceedComplete(int filledDays) {
    return 'Harika! Bütün günler dolu. Toplam $filledDays saniyelik eksiksiz bir film oluşturulacak.';
  }

  @override
  String get monthFilmMusicTitle => 'Müzik Seçimi';

  @override
  String get monthFilmMusicBody =>
      'Filminize eşlik edecek bir arka plan müziği belirleyin.';

  @override
  String monthFilmRenderingTitle(String monthName) {
    return '$monthName Filmin Hazırlanıyor';
  }

  @override
  String get monthFilmPreparingMessage => 'Filmin hazırlanıyor...';

  @override
  String get monthFilmRenderErrorMessage =>
      'Film oluşturulurken bir sorun oluştu.';

  @override
  String get monthFilmPrevTooltip => 'Önceki ay';

  @override
  String get monthFilmNextTooltip => 'Sonraki ay';

  @override
  String yearFilmTitle(int year) {
    return '$year Yıllık Filmi';
  }

  @override
  String get yearFilmPlusReason => 'Yıllık film için Plus';

  @override
  String yearFilmNoReadyMonthsBody(int year) {
    return '$year yılı için hazır aylık film bulunamadı. Önce aylık filmleri oluşturmalısınız.';
  }

  @override
  String get yearFilmAllMonthsReady =>
      '12 ayın tümü hazır. Aylık filmler gerçek süreleriyle birleşir.';

  @override
  String yearFilmSomeMonthsReady(int readyCount, String missingLabels) {
    return '$readyCount ay birleşecek. Eksik aylar ($missingLabels) atlanır.';
  }

  @override
  String get spanPrevYearTooltip => 'Önceki yıl';

  @override
  String get spanNextYearTooltip => 'Sonraki yıl';

  @override
  String spanReadyTitle(String title) {
    return '$title hazır';
  }

  @override
  String get spanCheckTitle => 'Ay Kontrolü';

  @override
  String get spanCheckBody =>
      'Yıllık filminizin kapsamı ve hazır aylar kontrol ediliyor.';

  @override
  String spanSummaryTitle(String title) {
    return '$title Özeti';
  }

  @override
  String get spanSummaryReadyMonths => 'Hazır Aylar';

  @override
  String get spanSummaryMissingMonths => 'Eksik Aylar';

  @override
  String get spanSummaryMergeFormat => 'Birleştirme Formatı';

  @override
  String spanSummaryReadyMonthsValue(int count, String labels) {
    return '$count ay ($labels)';
  }

  @override
  String spanSummaryMissingMonthsValue(int count, String labels) {
    return '$count ay ($labels)';
  }

  @override
  String get spanSummaryMissingMonthsNone => 'Yok (12/12 hazır)';

  @override
  String get spanSummaryMergeFormatValue => 'Gerçek süreleriyle birleşir';

  @override
  String spanProceedWithMissingMonths(
    int missingCount,
    String missingLabels,
    int readyCount,
  ) {
    return '$missingCount ayın aylık filmi henüz oluşturulmamış ($missingLabels). Eksik aylar atlanarak hazır olan $readyCount ayın filmleri kesintisiz birleştirilecektir. Devam etmek istiyor musunuz?';
  }

  @override
  String get spanProceedComplete =>
      'Harika! 12 ayın tümü hazır. Eksiksiz bir yıllık film oluşturulacaktır.';

  @override
  String get spanMusicTitle => 'Müzik Seçimi';

  @override
  String get spanMusicBody =>
      'Yıllık filminize eşlik edecek bir arka plan müziği belirleyin.';

  @override
  String spanRenderingTitle(String title) {
    return '$title Hazırlanıyor';
  }

  @override
  String get spanPreparingMessage => 'Yıllık filmin hazırlanıyor...';

  @override
  String get spanRenderErrorMessage =>
      'Yıllık film oluşturulurken bir sorun oluştu.';

  @override
  String get shortFilmTitle => '30 saniyelik film';

  @override
  String get shortFilmPlusReason => '30 sn için Plus';

  @override
  String get shortFilmEmptyBody => 'Dolu gün yok. Önce bir an ekle.';

  @override
  String get shortFilmBody =>
      'En fazla 30 dolu gün, en fazla 30 saniye. Eksik günler siyah kare olmaz. 30\'dan fazlaysa başlangıcı kaydır; varsayılan son 30 gündür.';

  @override
  String get paywallTitlePlus => 'Plus';

  @override
  String get paywallHero => 'Günler birikir,\nfilm uzar.';

  @override
  String get paywallBenefitWatermarkFree => 'Filigransız temiz film';

  @override
  String get paywallBenefitMusic => 'Cihazından kendi müziğini kullan';

  @override
  String get paywallBenefitYearly => 'Yıllık film ve özel süreler';

  @override
  String get paywallBenefitChannels => 'İkinci ve çoklu kanal desteği';

  @override
  String get paywallFreeTitle => 'Ücretsiz kalır:';

  @override
  String get paywallFreeBody =>
      '1 kanal · Günlük 1 an · 3 hazır müzik · Filigranlı ay filmi · Paylaşım';

  @override
  String get paywallRestorePurchase => 'Satın almayı geri yükle';

  @override
  String get paywallContinueWatermarked => 'Filigranlı devam et';

  @override
  String get paywallContinueFree => 'Şimdilik ücretsiz';

  @override
  String paywallOnboardingCtaWithPrice(String price) {
    return 'Dene · sonra $price';
  }

  @override
  String get paywallOnboardingCtaNoPrice => '7 gün ücretsiz dene';

  @override
  String paywallRegularCtaWithPrice(String price) {
    return 'Plus · $price';
  }

  @override
  String get paywallRegularCtaNoPrice => 'Plus\'a geç';

  @override
  String get musicTitle => 'Müzik';

  @override
  String get musicPreviewingStop => 'Dinleniyor (Durdur)';

  @override
  String get musicHint =>
      'Parça eklenir, kendi sesin kısılır. Ön dinlemek için oynat simgesine dokunun.';

  @override
  String get musicOptionMemories => 'Memories';

  @override
  String get musicOptionGoldenHour => 'Golden Hour';

  @override
  String get musicOptionUplift => 'Uplift';

  @override
  String get musicFromFile => 'Dosyadan';

  @override
  String get musicSelectedFile => 'Seçilen müzik';

  @override
  String get musicFileMissing => 'Dosya bulunamadı';

  @override
  String get musicOpenFailed => 'Ses açılamadı';

  @override
  String musicTooShortForFilm(int windowSeconds) {
    return 'Müzik film süresinden (${windowSeconds}s) kısa olmamalı';
  }

  @override
  String musicSelectedSection(String start, String end, String windowSeconds) {
    return 'Seçilen Bölüm: $start - $end ($windowSeconds sn)';
  }

  @override
  String musicTotalDuration(String duration) {
    return 'Toplam: $duration';
  }

  @override
  String musicDragHint(int windowSeconds, String fadeSeconds) {
    return 'Sürükle (${windowSeconds}s)  ·  Son ${fadeSeconds}s fade';
  }

  @override
  String get musicStop => 'Durdur';

  @override
  String get musicListenSelectedSection => 'Seçilen Bölümü Dinle';

  @override
  String get musicChooseDifferentSong => 'Farklı Şarkı Seç';

  @override
  String get errorGeneric => 'Bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get errorPermission => 'Gerekli depolama veya kamera izni verilmedi.';

  @override
  String get errorCamera => 'Kamera başlatılamadı. Lütfen tekrar deneyin.';

  @override
  String get errorUnsupportedVideo =>
      'Bu video dosyası açılamadı veya desteklenmiyor.';

  @override
  String get errorDatabase => 'Veritabanı işlemi gerçekleştirilemedi.';

  @override
  String get errorRenderEnqueue => 'Film oluşturma kuyruğa alınamadı.';

  @override
  String get errorNetwork => 'Bağlantı hatası oluştu.';

  @override
  String get errorVideoPlayback => 'Video oynatılamadı.';

  @override
  String get errorStoreNotLinked => 'Mağaza ürünü henüz bağlı değil.';

  @override
  String get errorStoreUnavailable => 'Mağaza şu an yanıt vermiyor.';

  @override
  String get errorPackagesLoadFailed => 'Paketler yüklenemedi.';

  @override
  String get errorPurchaseFailed => 'Satın alma tamamlanamadı.';

  @override
  String get errorRestoreNotFound => 'Geri yüklenecek abonelik bulunamadı.';

  @override
  String get errorRestoreFailed => 'Geri yükleme tamamlanamadı.';

  @override
  String get plusPlanYearly => 'Yıllık';

  @override
  String get plusPlanMonthly => 'Aylık';

  @override
  String get plusTrialYearly => '7 gün ücretsiz, sonra yıllık';

  @override
  String get plusTrialMonthly => '7 gün ücretsiz, sonra aylık';

  @override
  String plusTrialYearlyWithPrice(String price) {
    return '7 gün ücretsiz, sonra $price/yıl';
  }

  @override
  String plusTrialMonthlyWithPrice(String price) {
    return '7 gün ücretsiz, sonra $price/ay';
  }

  @override
  String get plusReasonMusic => 'Kendi müziğin için Plus';

  @override
  String get plusReasonNewChannel => 'Yeni kanal için Plus';

  @override
  String get plusReasonYearlyFilm => 'Yıllık film için Plus';

  @override
  String get plusReasonShortFilm => '30 sn için Plus';

  @override
  String get developerReady => 'Hazır';

  @override
  String get seedInputsPreparing => 'Girdiler hazırlanıyor…';

  @override
  String seedNormalizeProgress(int current, int total, String dayId) {
    return 'Normalize $current/$total · $dayId';
  }

  @override
  String seedCompletedDays(int count) {
    return '$count gün eklendi';
  }

  @override
  String get pocTitle => 'LifeReel · F1 Motor PoC';

  @override
  String pocBridge(String status) {
    return 'Köprü: $status';
  }

  @override
  String get pocRunButton => '30 klip -> aylık MP4';

  @override
  String get pocRunButtonBusy => 'Çalışıyor…';

  @override
  String get pocForceFallback => 'Force fallback encode';

  @override
  String get pocLogPlaceholder => 'Log burada görünecek.';

  @override
  String pocStatusComplete(String durationSeconds) {
    return 'Tamam - ${durationSeconds}s film';
  }

  @override
  String get pocPreparingInputs => 'Girdiler hazırlanıyor…';

  @override
  String pocNormalizeProgress(int current, int total, String mediaType) {
    return 'Normalize $current/$total ($mediaType)…';
  }

  @override
  String get pocMediaTypePhoto => 'foto';

  @override
  String get pocMediaTypeVideo => 'video';

  @override
  String pocNormalizeStats(
    int effectId,
    int elapsedMs,
    String hasVideo,
    String hasAudio,
  ) {
    return '  efekt=$effectId ${elapsedMs}ms v=$hasVideo a=$hasAudio';
  }

  @override
  String pocNormalizeAverage(String averageMs, int worstMs) {
    return 'Normalize ort=${averageMs}ms en kötü=${worstMs}ms';
  }

  @override
  String get pocRemuxStart => 'Remux…';

  @override
  String get pocFallbackEncodeStart => 'Fallback encode…';

  @override
  String pocRemuxResult(
    int elapsedMs,
    String usedFallback,
    String durationSeconds,
    String ok,
  ) {
    return 'Remux ${elapsedMs}ms fallback=$usedFallback süre=${durationSeconds}s ok=$ok';
  }

  @override
  String pocTrackSummary(String allHaveVideo, String allHaveAudio) {
    return 'Kanallar: video=$allHaveVideo audio=$allHaveAudio';
  }

  @override
  String get pocGoalSummary => 'Hedef: <=1500ms/klip, remux <=3000ms';

  @override
  String pocReportPath(String path) {
    return 'Rapor: $path';
  }

  @override
  String pocError(String message) {
    return 'HATA: $message';
  }

  @override
  String get plusPlanLifetime => 'Ömür boyu';

  @override
  String get plusFoundingBadge => 'Kurucu üye';

  @override
  String plusTrialDaysThenYearly(int days, String price) {
    return '$days gün ücretsiz, sonra yıllık $price';
  }

  @override
  String plusTrialDaysThenMonthly(int days, String price) {
    return '$days gün ücretsiz, sonra aylık $price';
  }

  @override
  String plusTrialDaysYearlyNoPrice(int days) {
    return '$days gün ücretsiz, sonra yıllık faturalanır';
  }

  @override
  String plusYearlyNoTrial(String price) {
    return 'Yıllık $price · istediğin zaman iptal et';
  }

  @override
  String plusMonthlyNoTrial(String price) {
    return 'Aylık $price · istediğin zaman iptal et';
  }

  @override
  String get plusMonthlyNoPrice =>
      'Aylık faturalanır · istediğin zaman iptal et';

  @override
  String get plusLifetimeHint => 'Tek seferlik ödeme · süresiz senin';

  @override
  String paywallCtaStartTrial(int days) {
    return '$days günlük ücretsiz denemeyi başlat';
  }

  @override
  String get musicPlusBadge => 'Plus';

  @override
  String musicPreviewTrack(String name) {
    return '$name önizle';
  }

  @override
  String get musicStopPreview => 'Önizlemeyi durdur';

  @override
  String get closeTooltip => 'Kapat';

  @override
  String paywallTrustTrial(int days) {
    return 'Bugün ücret alınmaz. $days. günden önce iptal edersen hiçbir şey ödemezsin.';
  }

  @override
  String get paywallTrustRenews =>
      'Otomatik yenilenir. İstediğin zaman iptal et.';

  @override
  String get paywallTrustLifetime => 'Tek seferlik satın alma. Abonelik yok.';

  @override
  String get paywallManageGooglePlay =>
      'Google Play › Abonelikler\'den istediğin zaman yönet veya iptal et.';

  @override
  String get paywallManageAppStore =>
      'Ayarlar › Apple Kimliği › Abonelikler\'den istediğin zaman yönet veya iptal et.';

  @override
  String get settingsPrivacyTitle => 'Gizlilik ve veri';

  @override
  String get settingsPrivacyBody =>
      'Fotoğrafların, videoların ve filmlerin yalnızca bu cihazda saklanır. LifeReel\'de hesap yoktur ve anların hiçbir yere yüklenmez.';

  @override
  String get photoRemoveTooltip => 'Fotoğrafı kaldır';

  @override
  String get onboardingHowBody =>
      'Her gün bir fotoğraf ya da video ekle.\nAy sonunda filmin hazır.';

  @override
  String get playerPlay => 'Oynat';

  @override
  String get playerPause => 'Duraklat';

  @override
  String get watchFilm => 'Filmi izle';

  @override
  String get filmEndCardTitle => 'Filmini beğendin mi?';

  @override
  String get filmEndCardBody =>
      'Plus ile filigranı kaldır, kendi müziğini kullan.';

  @override
  String get filmEndCardUpgrade => 'Filigranı kaldır';

  @override
  String get filmEndCardReplay => 'Tekrar izle';

  @override
  String calendarProgressMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu ay $count gün kaydedildi',
    );
    return '$_temp0';
  }

  @override
  String calendarProgressStreak(int days) {
    return '$days günlük seri';
  }

  @override
  String get reminderSheetTitle => 'Yarın hatırlatayım mı?';

  @override
  String get reminderSheetBody =>
      'Ay filmin bir günü kaçırmasın diye günde bir kısa hatırlatma.';

  @override
  String reminderSheetConfirm(String time) {
    return '$time saatinde hatırlat';
  }

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get settingsReminder => 'Günlük hatırlatma';

  @override
  String settingsReminderTime(String time) {
    return 'Her gün $time';
  }

  @override
  String get settingsReminderHint => 'O gün an eklediysen hatırlatma gelmez.';

  @override
  String get settingsReminderDenied =>
      'LifeReel bildirimleri kapalı. Sistem ayarlarından açabilirsin.';

  @override
  String get reminderNotificationTitle => 'Bugünden bir saniye?';

  @override
  String reminderNotificationBody(String month) {
    return '$month filmin seni bekliyor.';
  }

  @override
  String addMomentPhotoSemantics(int index, int count) {
    return 'Fotoğraf $index / $count';
  }

  @override
  String get legalTermsOfUse => 'Kullanım Koşulları';

  @override
  String get legalPrivacyPolicy => 'Gizlilik Politikası';

  @override
  String get settingsSupport => 'Yardım ve destek';

  @override
  String get settingsManageSubscription => 'Aboneliği yönet';

  @override
  String get linkOpenFailed => 'Sayfa açılamadı. Bağlantını kontrol et.';

  @override
  String get settingsRateApp => 'LifeReel\'i puanla';
}
