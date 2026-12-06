// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LifeReel';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueButton => 'Continue';

  @override
  String get continueAction => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get goBack => 'Go Back';

  @override
  String get create => 'Create';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get replace => 'Replace';

  @override
  String get retry => 'Try Again';

  @override
  String get shareFilm => 'Share Film';

  @override
  String get recreateFilm => 'Recreate';

  @override
  String get createFilm => 'Create Film';

  @override
  String get tapPosterToWatch => 'Tap the poster to watch';

  @override
  String get processing => 'Processing…';

  @override
  String get later => 'Later';

  @override
  String get review => 'Review';

  @override
  String versionLabel(String version) {
    return 'LifeReel v$version';
  }

  @override
  String filmStepSemantics(String stepLabel, int currentStep, int totalSteps) {
    return 'Film step: $stepLabel ($currentStep/$totalSteps)';
  }

  @override
  String get channelDefaultName => 'My Life';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Turkish';

  @override
  String get today => 'Today';

  @override
  String get films => 'Films';

  @override
  String get active => 'Active';

  @override
  String get none => 'None';

  @override
  String get yearly => 'Yearly';

  @override
  String get monthly => 'Monthly';

  @override
  String get bestValue => 'Best value';

  @override
  String get plusLabel => 'Plus';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStartToday => 'Start today';

  @override
  String get onboardingTagline => 'One second every day.';

  @override
  String get onboardingDayTitle => 'One day. One second.';

  @override
  String get onboardingDayBody =>
      'Pick a photo or video,\nslide the 1-sec window, and save.';

  @override
  String get onboardingMonthTitle =>
      'Your film is ready at the end of the month.';

  @override
  String get onboardingMonthBody =>
      'Missing days are skipped.\nThe film still gets made.';

  @override
  String get onboardingPlusTeaser =>
      'Annual film, background music, and high-quality export.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLayoutMonth => 'Month';

  @override
  String get settingsLayoutList => 'List';

  @override
  String get settingsLayoutHintMonth =>
      'Single month. Short labels scroll horizontally.';

  @override
  String get settingsLayoutHintYear =>
      'Months stack vertically with days visible.';

  @override
  String get settingsChannelView => 'Channel View';

  @override
  String get settingsChannelViewName => 'Name';

  @override
  String get settingsChannelViewAvatar => 'Avatar';

  @override
  String get settingsChannelViewNameHint =>
      'Channel buttons show the channel name as text.';

  @override
  String get settingsChannelViewAvatarHint =>
      'Channel buttons show a profile image or initial.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsSubscription => 'Subscription';

  @override
  String get settingsPlusActive => 'LifeReel Plus (Active)';

  @override
  String get settingsUpgradeToPlus => 'Upgrade to LifeReel Plus';

  @override
  String get settingsDeveloper => 'Developer';

  @override
  String get settingsShowOnboarding => 'Show onboarding again';

  @override
  String get settingsAddDemoDays => 'Add demo days';

  @override
  String get settingsMotorPoc => 'Engine PoC';

  @override
  String get settingsUnlockPlus => 'Unlock Plus';

  @override
  String get settingsLockFeatures => 'Lock features';

  @override
  String get plusReasonDiscoverBenefits => 'Discover all Plus benefits';

  @override
  String get seedStarting => 'Starting…';

  @override
  String calendarYearFilmUnavailableTitle(int year) {
    return '$year Annual Film Is Not Ready';
  }

  @override
  String get calendarYearFilmUnavailableBody =>
      'To create an annual film, at least 1 monthly film from this year must already be created.';

  @override
  String calendarYearFilmUnavailableHint(int year) {
    return 'There isn\'t a ready monthly film for $year yet. You need to create monthly films first.';
  }

  @override
  String calendarCreateMonthFilmCta(String monthName) {
    return 'Create $monthName Film';
  }

  @override
  String get calendarAddSecondToday => 'Add a Second to Today';

  @override
  String get calendarAddSecondTodayLower => 'Add a second to today';

  @override
  String calendarEmptyMonthTitle(String monthName) {
    return '$monthName Is Empty';
  }

  @override
  String get calendarEmptyMonthBody =>
      'To create a monthly film, at least 1 day in this month must be filled.';

  @override
  String get calendarEmptyMonthHint =>
      'You haven\'t saved a moment yet. You can start right now by adding one second for today.';

  @override
  String get calendarEmptyChannelHint =>
      'This channel is empty. Add one second from today.';

  @override
  String calendarMonthFilmMenuItem(String monthName) {
    return 'Monthly film ($monthName)';
  }

  @override
  String calendarYearFilmMenuItem(int year) {
    return '$year annual film';
  }

  @override
  String calendarBannerJobMessage(String dayId, String message) {
    return '$dayId · $message';
  }

  @override
  String get dayCellFutureBlocked => 'You can\'t add moments to future days.';

  @override
  String dayCellSemanticsFuture(String dayLabel) {
    return '$dayLabel, not here yet';
  }

  @override
  String dayCellSemanticsSaved(String dayLabel) {
    return '$dayLabel, moment saved';
  }

  @override
  String dayCellSemanticsTodayEmpty(String dayLabel) {
    return '$dayLabel, empty today';
  }

  @override
  String dayCellSemanticsEmpty(String dayLabel) {
    return '$dayLabel, empty day';
  }

  @override
  String get channelBarManage => 'Channels';

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String get monthShortJanuary => 'Jan';

  @override
  String get monthShortFebruary => 'Feb';

  @override
  String get monthShortMarch => 'Mar';

  @override
  String get monthShortApril => 'Apr';

  @override
  String get monthShortMay => 'May';

  @override
  String get monthShortJune => 'Jun';

  @override
  String get monthShortJuly => 'Jul';

  @override
  String get monthShortAugust => 'Aug';

  @override
  String get monthShortSeptember => 'Sep';

  @override
  String get monthShortOctober => 'Oct';

  @override
  String get monthShortNovember => 'Nov';

  @override
  String get monthShortDecember => 'Dec';

  @override
  String get weekdayMondayShort => 'Mo';

  @override
  String get weekdayTuesdayShort => 'Tu';

  @override
  String get weekdayWednesdayShort => 'We';

  @override
  String get weekdayThursdayShort => 'Th';

  @override
  String get weekdayFridayShort => 'Fr';

  @override
  String get weekdaySaturdayShort => 'Sa';

  @override
  String get weekdaySundayShort => 'Su';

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
  String get channelsManageTitle => 'Manage Channels';

  @override
  String get channelsCreateTitle => 'Add New Channel';

  @override
  String get channelsEditTitle => 'Edit Channel';

  @override
  String get channelsEditHint =>
      'Tap a channel to edit its name, avatar, or color.';

  @override
  String get channelsCreateButton => 'Create New Channel';

  @override
  String channelsUpdateMessage(String channelName) {
    return 'Channel $channelName updated';
  }

  @override
  String get channelsDeleteMinOne => 'At least one channel must exist.';

  @override
  String channelsDeleteConfirmTitle(String channelName) {
    return 'Delete $channelName?';
  }

  @override
  String get channelsDeleteConfirmBody =>
      'All saved moments and video clips in this channel will be deleted from your device.';

  @override
  String channelsDeletedMessage(String channelName) {
    return 'Channel $channelName deleted';
  }

  @override
  String get channelsActiveBadge => 'Active';

  @override
  String channelsMomentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moments saved',
      one: '1 moment saved',
    );
    return '$_temp0';
  }

  @override
  String get channelsEditTooltip => 'Edit Channel';

  @override
  String get channelsDefaultBadge => 'Default';

  @override
  String get channelsDeleteTooltip => 'Delete Channel';

  @override
  String get channelsAvatarPickGallery => 'Choose from Gallery';

  @override
  String get channelsAvatarPickCamera => 'Take with Camera';

  @override
  String get channelsAvatarRemove => 'Remove Avatar';

  @override
  String get channelsAvatarTapHint => 'Tap to change avatar';

  @override
  String get channelsNameLabel => 'Channel Name';

  @override
  String get channelsNameHint => 'e.g. Family, Travel, Sports';

  @override
  String get channelsColorLabel => 'Channel Color';

  @override
  String get channelsCreatePlusReason => 'Plus for a new channel';

  @override
  String get addMomentPickTitle => 'Choose one second';

  @override
  String get addMomentPickBody =>
      'Photos share 1 second. For video, you slide the 1-second window.';

  @override
  String get addMomentGalleryVideoTitle => 'Video from Gallery';

  @override
  String get addMomentGalleryVideoSubtitle => 'Trim 1 sec';

  @override
  String get addMomentGalleryPhotoTitle => 'Photo from Gallery';

  @override
  String get addMomentGalleryPhotoSubtitle => '1-5 photos';

  @override
  String get addMomentCameraVideoTitle => 'Record Video';

  @override
  String get addMomentCameraVideoSubtitle => 'Camera';

  @override
  String get addMomentCameraPhotoTitle => 'Take Photo';

  @override
  String get addMomentCameraPhotoSubtitle => 'Camera';

  @override
  String get addMomentSaveSingle => 'Save This Moment';

  @override
  String get addMomentSaveMultiple => 'Save Photos';

  @override
  String get addMomentVideoTooShort => 'Video must be at least 1 second';

  @override
  String addMomentPhotoCountShared(int count, String seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0 · $seconds sec shared';
  }

  @override
  String get addMomentDurationLabel => 'Clip length';

  @override
  String get addMomentDurationPlusHint =>
      '1 sec is free · longer moments with Plus';

  @override
  String addMomentDurationSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get plusReasonClipDuration => 'Plus for longer moments';

  @override
  String get addMomentReorderPhotos => 'Drag & Reorder';

  @override
  String get addMomentPhotoPickError => 'Photo could not be selected.';

  @override
  String get addMomentVideoOpenError => 'Video could not be opened.';

  @override
  String momentReplaceTitle(String when) {
    return 'Replace $when?';
  }

  @override
  String momentDeleteTitle(String when) {
    return 'Delete $when?';
  }

  @override
  String get filmStepCheck => 'Check';

  @override
  String get filmStepMusic => 'Music';

  @override
  String get filmStepCreate => 'Create';

  @override
  String get filmStepMonths => 'Months';

  @override
  String get filmBackgroundContinueInfo =>
      'Even if you close the app, merging continues in the background and you\'ll be notified when it completes.';

  @override
  String get filmBackgroundContinueInfoIos =>
      'Keep LifeReel open until the film is ready. If you leave the app for long, you may need to create it again.';

  @override
  String get filmRenderQueueError => 'Film could not be queued';

  @override
  String get filmRenderFailedTitle => 'Film Could Not Be Created';

  @override
  String get filmRenderFailedMessage =>
      'Something went wrong while creating the film.';

  @override
  String get monthFilmReadyUpsellTitle => 'Your film is ready';

  @override
  String get monthFilmReadyUpsellBody =>
      'Watch it now. With Plus you can remove the watermark and use your own music.';

  @override
  String monthFilmTitleReady(String monthName) {
    return '$monthName film is ready';
  }

  @override
  String monthFilmTitlePlain(String monthName) {
    return '$monthName film';
  }

  @override
  String monthFilmNoMoments(String monthName) {
    return 'No moment has been added for $monthName yet. Add a moment first.';
  }

  @override
  String monthFilmAllDaysFilled(int filledDays, int totalDays) {
    return 'All days are filled ($filledDays/$totalDays).';
  }

  @override
  String monthFilmMissingDays(int missingDays, int filledDays, int totalDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missingDays,
      locale: localeName,
      other: '$missingDays days were skipped',
      one: '1 day was skipped',
    );
    return '$_temp0 ($filledDays/$totalDays). Missing days are not included in the film.';
  }

  @override
  String monthFilmAddMomentCta(String monthName) {
    return 'Add a moment for $monthName';
  }

  @override
  String get monthFilmDayCheckTitle => 'Day Check';

  @override
  String get monthFilmDayCheckBody =>
      'Your film length and missing days are being checked.';

  @override
  String monthFilmSummaryTitle(String monthName) {
    return '$monthName Summary';
  }

  @override
  String get monthFilmSummaryFilledDays => 'Filled Days';

  @override
  String get monthFilmSummaryMissingDays => 'Missing Days';

  @override
  String get monthFilmSummaryEstimatedDuration => 'Estimated Film Length';

  @override
  String monthFilmSummaryDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String monthFilmSummarySecondsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String monthFilmProceedWithMissing(int missingDays, int filledDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missingDays,
      locale: localeName,
      other: '$missingDays days are missing',
      one: '1 day is missing',
    );
    return '$_temp0. Missing days will be skipped without black frames, and a continuous $filledDays-second video will be created. Do you want to continue?';
  }

  @override
  String monthFilmProceedComplete(int filledDays) {
    return 'Great! All days are filled. A complete $filledDays-second film will be created.';
  }

  @override
  String get monthFilmMusicTitle => 'Music Selection';

  @override
  String get monthFilmMusicBody =>
      'Choose a background track to accompany your film.';

  @override
  String monthFilmRenderingTitle(String monthName) {
    return 'Your $monthName film is being prepared';
  }

  @override
  String get monthFilmPreparingMessage => 'Your film is being prepared...';

  @override
  String get monthFilmRenderErrorMessage =>
      'There was a problem creating the film.';

  @override
  String get monthFilmPrevTooltip => 'Previous month';

  @override
  String get monthFilmNextTooltip => 'Next month';

  @override
  String yearFilmTitle(int year) {
    return '$year Annual Film';
  }

  @override
  String get yearFilmPlusReason => 'Plus for annual film';

  @override
  String yearFilmNoReadyMonthsBody(int year) {
    return 'No ready monthly film was found for $year. Create monthly films first.';
  }

  @override
  String get yearFilmAllMonthsReady =>
      'All 12 months are ready. Monthly films merge with their real durations.';

  @override
  String yearFilmSomeMonthsReady(int readyCount, String missingLabels) {
    String _temp0 = intl.Intl.pluralLogic(
      readyCount,
      locale: localeName,
      other: '$readyCount months will merge',
      one: '1 month will be included',
    );
    return '$_temp0. Missing months ($missingLabels) are skipped.';
  }

  @override
  String get spanPrevYearTooltip => 'Previous year';

  @override
  String get spanNextYearTooltip => 'Next year';

  @override
  String spanReadyTitle(String title) {
    return '$title ready';
  }

  @override
  String get spanCheckTitle => 'Month Check';

  @override
  String get spanCheckBody =>
      'The scope of your annual film and ready months are being checked.';

  @override
  String spanSummaryTitle(String title) {
    return '$title Summary';
  }

  @override
  String get spanSummaryReadyMonths => 'Ready Months';

  @override
  String get spanSummaryMissingMonths => 'Missing Months';

  @override
  String get spanSummaryMergeFormat => 'Merge Format';

  @override
  String spanSummaryReadyMonthsValue(int count, String labels) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0 ($labels)';
  }

  @override
  String spanSummaryMissingMonthsValue(int count, String labels) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0 ($labels)';
  }

  @override
  String get spanSummaryMissingMonthsNone => 'None (12/12 ready)';

  @override
  String get spanSummaryMergeFormatValue => 'Merges with real durations';

  @override
  String spanProceedWithMissingMonths(
    int missingCount,
    String missingLabels,
    int readyCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      missingCount,
      locale: localeName,
      other: '$missingCount monthly films are not created yet',
      one: '1 monthly film is not created yet',
    );
    return '$_temp0 ($missingLabels). The ready months ($readyCount) will be merged continuously by skipping missing months. Do you want to continue?';
  }

  @override
  String get spanProceedComplete =>
      'Great! All 12 months are ready. A complete annual film will be created.';

  @override
  String get spanMusicTitle => 'Music Selection';

  @override
  String get spanMusicBody =>
      'Choose a background track to accompany your annual film.';

  @override
  String spanRenderingTitle(String title) {
    return '$title is being prepared';
  }

  @override
  String get spanPreparingMessage => 'Your annual film is being prepared...';

  @override
  String get spanRenderErrorMessage =>
      'There was a problem creating the annual film.';

  @override
  String get shortFilmTitle => '30-second film';

  @override
  String get shortFilmPlusReason => 'Plus for 30 sec';

  @override
  String get shortFilmEmptyBody => 'No filled days yet. Add a moment first.';

  @override
  String get shortFilmBody =>
      'Up to 30 filled days, up to 30 seconds. Missing days do not become black frames. If there are more than 30, slide the start; the default is the last 30 days.';

  @override
  String get paywallTitlePlus => 'Plus';

  @override
  String get paywallHero => 'Days add up,\nthe film grows.';

  @override
  String get paywallBenefitWatermarkFree => 'Clean film without watermark';

  @override
  String get paywallBenefitMusic => 'Use your own music from your device';

  @override
  String get paywallBenefitYearly => 'Annual film and custom durations';

  @override
  String get paywallBenefitChannels => 'Second and multiple channel support';

  @override
  String get paywallFreeTitle => 'Free stays:';

  @override
  String get paywallFreeBody =>
      '1 channel · 1 moment per day · 3 soundtracks · Watermarked monthly film · Sharing';

  @override
  String get paywallRestorePurchase => 'Restore purchase';

  @override
  String get paywallContinueWatermarked => 'Continue with watermark';

  @override
  String get paywallContinueFree => 'Stay free for now';

  @override
  String paywallOnboardingCtaWithPrice(String price) {
    return 'Try · then $price';
  }

  @override
  String get paywallOnboardingCtaNoPrice => 'Try 7 days free';

  @override
  String paywallRegularCtaWithPrice(String price) {
    return 'Plus · $price';
  }

  @override
  String get paywallRegularCtaNoPrice => 'Upgrade to Plus';

  @override
  String get musicTitle => 'Music';

  @override
  String get musicPreviewingStop => 'Listening (Stop)';

  @override
  String get musicHint =>
      'The track is added and your original sound is lowered. Tap the play icon to preview.';

  @override
  String get musicOptionMemories => 'Memories';

  @override
  String get musicOptionGoldenHour => 'Golden Hour';

  @override
  String get musicOptionUplift => 'Uplift';

  @override
  String get musicFromFile => 'From File';

  @override
  String get musicSelectedFile => 'Selected music';

  @override
  String get musicFileMissing => 'File not found';

  @override
  String get musicOpenFailed => 'Audio could not be opened';

  @override
  String musicTooShortForFilm(int windowSeconds) {
    return 'Music must not be shorter than the film length (${windowSeconds}s)';
  }

  @override
  String musicSelectedSection(String start, String end, String windowSeconds) {
    return 'Selected Section: $start - $end ($windowSeconds sec)';
  }

  @override
  String musicTotalDuration(String duration) {
    return 'Total: $duration';
  }

  @override
  String musicDragHint(int windowSeconds, String fadeSeconds) {
    return 'Drag (${windowSeconds}s)  ·  Last ${fadeSeconds}s fade';
  }

  @override
  String get musicStop => 'Stop';

  @override
  String get musicListenSelectedSection => 'Listen to Selected Section';

  @override
  String get musicChooseDifferentSong => 'Choose Different Song';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorPermission =>
      'Required storage or camera permission was not granted.';

  @override
  String get errorCamera =>
      'The camera could not be started. Please try again.';

  @override
  String get errorUnsupportedVideo =>
      'This video file could not be opened or is not supported.';

  @override
  String get errorDatabase => 'The database action could not be completed.';

  @override
  String get errorRenderEnqueue => 'Film creation could not be queued.';

  @override
  String get errorNetwork => 'A connection error occurred.';

  @override
  String get errorVideoPlayback => 'Video could not be played.';

  @override
  String get errorStoreNotLinked => 'The store product is not connected yet.';

  @override
  String get errorStoreUnavailable => 'The store is not responding right now.';

  @override
  String get errorPackagesLoadFailed => 'Packages could not be loaded.';

  @override
  String get errorPurchaseFailed => 'Purchase could not be completed.';

  @override
  String get errorRestoreNotFound => 'No subscription was found to restore.';

  @override
  String get errorRestoreFailed => 'Restore could not be completed.';

  @override
  String get plusPlanYearly => 'Yearly';

  @override
  String get plusPlanMonthly => 'Monthly';

  @override
  String get plusTrialYearly => '7 days free, then yearly';

  @override
  String get plusTrialMonthly => '7 days free, then monthly';

  @override
  String plusTrialYearlyWithPrice(String price) {
    return '7 days free, then $price/year';
  }

  @override
  String plusTrialMonthlyWithPrice(String price) {
    return '7 days free, then $price/month';
  }

  @override
  String get plusReasonMusic => 'Plus for your own music';

  @override
  String get plusReasonNewChannel => 'Plus for new channel';

  @override
  String get plusReasonYearlyFilm => 'Plus for annual film';

  @override
  String get plusReasonShortFilm => 'Plus for 30 sec';

  @override
  String get developerReady => 'Ready';

  @override
  String get seedInputsPreparing => 'Preparing inputs…';

  @override
  String seedNormalizeProgress(int current, int total, String dayId) {
    return 'Normalize $current/$total · $dayId';
  }

  @override
  String seedCompletedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days added',
      one: '1 day added',
    );
    return '$_temp0';
  }

  @override
  String get pocTitle => 'LifeReel · F1 Engine PoC';

  @override
  String pocBridge(String status) {
    return 'Bridge: $status';
  }

  @override
  String get pocRunButton => '30 clips -> monthly MP4';

  @override
  String get pocRunButtonBusy => 'Running…';

  @override
  String get pocForceFallback => 'Force fallback encode';

  @override
  String get pocLogPlaceholder => 'The log will appear here.';

  @override
  String pocStatusComplete(String durationSeconds) {
    return 'Done - ${durationSeconds}s film';
  }

  @override
  String get pocPreparingInputs => 'Preparing inputs…';

  @override
  String pocNormalizeProgress(int current, int total, String mediaType) {
    return 'Normalize $current/$total ($mediaType)…';
  }

  @override
  String get pocMediaTypePhoto => 'photo';

  @override
  String get pocMediaTypeVideo => 'video';

  @override
  String pocNormalizeStats(
    int effectId,
    int elapsedMs,
    String hasVideo,
    String hasAudio,
  ) {
    return '  effect=$effectId ${elapsedMs}ms v=$hasVideo a=$hasAudio';
  }

  @override
  String pocNormalizeAverage(String averageMs, int worstMs) {
    return 'Normalize avg=${averageMs}ms worst=${worstMs}ms';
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
    return 'Remux ${elapsedMs}ms fallback=$usedFallback duration=${durationSeconds}s ok=$ok';
  }

  @override
  String pocTrackSummary(String allHaveVideo, String allHaveAudio) {
    return 'Tracks: video=$allHaveVideo audio=$allHaveAudio';
  }

  @override
  String get pocGoalSummary => 'Target: <=1500ms/clip, remux <=3000ms';

  @override
  String pocReportPath(String path) {
    return 'Report: $path';
  }

  @override
  String pocError(String message) {
    return 'ERROR: $message';
  }

  @override
  String get plusPlanLifetime => 'Lifetime';

  @override
  String get plusFoundingBadge => 'Founding member';

  @override
  String plusTrialDaysThenYearly(int days, String price) {
    return '$days days free, then $price/year';
  }

  @override
  String plusTrialDaysThenMonthly(int days, String price) {
    return '$days days free, then $price/month';
  }

  @override
  String plusTrialDaysYearlyNoPrice(int days) {
    return '$days days free, then billed yearly';
  }

  @override
  String plusYearlyNoTrial(String price) {
    return '$price/year · cancel anytime';
  }

  @override
  String plusMonthlyNoTrial(String price) {
    return '$price/month · cancel anytime';
  }

  @override
  String get plusMonthlyNoPrice => 'Billed monthly · cancel anytime';

  @override
  String get plusLifetimeHint => 'One-time purchase · yours forever';

  @override
  String paywallCtaStartTrial(int days) {
    return 'Start $days-day free trial';
  }

  @override
  String get musicPlusBadge => 'Plus';

  @override
  String musicPreviewTrack(String name) {
    return 'Preview $name';
  }

  @override
  String get musicStopPreview => 'Stop preview';

  @override
  String get closeTooltip => 'Close';

  @override
  String paywallTrustTrial(int days) {
    return 'Nothing is charged today. Cancel before day $days and you pay nothing.';
  }

  @override
  String get paywallTrustRenews => 'Renews automatically. Cancel anytime.';

  @override
  String get paywallTrustLifetime => 'One-time purchase. No subscription.';

  @override
  String get paywallManageGooglePlay =>
      'Manage or cancel anytime in Google Play › Subscriptions.';

  @override
  String get paywallManageAppStore =>
      'Manage or cancel anytime in Settings › Apple ID › Subscriptions.';

  @override
  String get settingsPrivacyTitle => 'Privacy & data';

  @override
  String get settingsPrivacyBody =>
      'Your photos, videos and films are stored only on this device. LifeReel has no account and doesn\'t upload your moments anywhere.';

  @override
  String get photoRemoveTooltip => 'Remove photo';

  @override
  String get onboardingHowBody =>
      'Add a photo or video each day.\nAt the end of the month, your film is ready.';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get watchFilm => 'Watch film';

  @override
  String get filmEndCardTitle => 'Like your film?';

  @override
  String get filmEndCardBody =>
      'Remove the watermark and use your own music with Plus.';

  @override
  String get filmEndCardUpgrade => 'Remove watermark';

  @override
  String get filmEndCardReplay => 'Watch again';

  @override
  String calendarProgressMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days captured this month',
      one: '1 day captured this month',
    );
    return '$_temp0';
  }

  @override
  String calendarProgressStreak(int days) {
    return '$days-day streak';
  }

  @override
  String get reminderSheetTitle => 'Want a nudge tomorrow?';

  @override
  String get reminderSheetBody =>
      'One quick reminder a day, so your month film doesn\'t miss a day.';

  @override
  String reminderSheetConfirm(String time) {
    return 'Remind me at $time';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get settingsReminder => 'Daily reminder';

  @override
  String settingsReminderTime(String time) {
    return 'Every day at $time';
  }

  @override
  String get settingsReminderHint =>
      'Skipped on days you\'ve already added a moment.';

  @override
  String get settingsReminderDenied =>
      'Notifications are off for LifeReel. Turn them on in system settings.';

  @override
  String get reminderNotificationTitle => 'One second from today?';

  @override
  String reminderNotificationBody(String month) {
    return 'Your $month film is waiting.';
  }

  @override
  String addMomentPhotoSemantics(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get legalTermsOfUse => 'Terms of Use';

  @override
  String get legalPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsSupport => 'Help & support';

  @override
  String get settingsManageSubscription => 'Manage subscription';

  @override
  String get linkOpenFailed =>
      'Couldn\'t open the page. Please check your connection.';

  @override
  String get settingsRateApp => 'Rate LifeReel';
}
