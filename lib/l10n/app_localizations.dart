import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LifeReel'**
  String get appTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retry;

  /// No description provided for @shareFilm.
  ///
  /// In en, this message translates to:
  /// **'Share Film'**
  String get shareFilm;

  /// No description provided for @recreateFilm.
  ///
  /// In en, this message translates to:
  /// **'Recreate'**
  String get recreateFilm;

  /// No description provided for @createFilm.
  ///
  /// In en, this message translates to:
  /// **'Create Film'**
  String get createFilm;

  /// No description provided for @tapPosterToWatch.
  ///
  /// In en, this message translates to:
  /// **'Tap the poster to watch'**
  String get tapPosterToWatch;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get processing;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'LifeReel v{version}'**
  String versionLabel(String version);

  /// No description provided for @filmStepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Film step: {stepLabel} ({currentStep}/{totalSteps})'**
  String filmStepSemantics(String stepLabel, int currentStep, int totalSteps);

  /// No description provided for @channelDefaultName.
  ///
  /// In en, this message translates to:
  /// **'My Life'**
  String get channelDefaultName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @turkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkish;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @films.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get films;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @plusLabel.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get plusLabel;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingStartToday.
  ///
  /// In en, this message translates to:
  /// **'Start today'**
  String get onboardingStartToday;

  /// No description provided for @onboardingTagline.
  ///
  /// In en, this message translates to:
  /// **'One second every day.'**
  String get onboardingTagline;

  /// No description provided for @onboardingDayTitle.
  ///
  /// In en, this message translates to:
  /// **'One day. One second.'**
  String get onboardingDayTitle;

  /// No description provided for @onboardingDayBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo or video,\nslide the 1-sec window, and save.'**
  String get onboardingDayBody;

  /// No description provided for @onboardingMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Your film is ready at the end of the month.'**
  String get onboardingMonthTitle;

  /// No description provided for @onboardingMonthBody.
  ///
  /// In en, this message translates to:
  /// **'Missing days are skipped.\nThe film still gets made.'**
  String get onboardingMonthBody;

  /// No description provided for @onboardingPlusTeaser.
  ///
  /// In en, this message translates to:
  /// **'Annual film, background music, and high-quality export.'**
  String get onboardingPlusTeaser;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLayoutMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get settingsLayoutMonth;

  /// No description provided for @settingsLayoutList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get settingsLayoutList;

  /// No description provided for @settingsLayoutHintMonth.
  ///
  /// In en, this message translates to:
  /// **'Single month. Short labels scroll horizontally.'**
  String get settingsLayoutHintMonth;

  /// No description provided for @settingsLayoutHintYear.
  ///
  /// In en, this message translates to:
  /// **'Months stack vertically with days visible.'**
  String get settingsLayoutHintYear;

  /// No description provided for @settingsChannelView.
  ///
  /// In en, this message translates to:
  /// **'Channel View'**
  String get settingsChannelView;

  /// No description provided for @settingsChannelViewName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsChannelViewName;

  /// No description provided for @settingsChannelViewAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get settingsChannelViewAvatar;

  /// No description provided for @settingsChannelViewNameHint.
  ///
  /// In en, this message translates to:
  /// **'Channel buttons show the channel name as text.'**
  String get settingsChannelViewNameHint;

  /// No description provided for @settingsChannelViewAvatarHint.
  ///
  /// In en, this message translates to:
  /// **'Channel buttons show a profile image or initial.'**
  String get settingsChannelViewAvatarHint;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get settingsSubscription;

  /// No description provided for @settingsPlusActive.
  ///
  /// In en, this message translates to:
  /// **'LifeReel Plus (Active)'**
  String get settingsPlusActive;

  /// No description provided for @settingsUpgradeToPlus.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to LifeReel Plus'**
  String get settingsUpgradeToPlus;

  /// No description provided for @settingsDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settingsDeveloper;

  /// No description provided for @settingsShowOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Show onboarding again'**
  String get settingsShowOnboarding;

  /// No description provided for @settingsAddDemoDays.
  ///
  /// In en, this message translates to:
  /// **'Add demo days'**
  String get settingsAddDemoDays;

  /// No description provided for @settingsMotorPoc.
  ///
  /// In en, this message translates to:
  /// **'Engine PoC'**
  String get settingsMotorPoc;

  /// No description provided for @settingsUnlockPlus.
  ///
  /// In en, this message translates to:
  /// **'Unlock Plus'**
  String get settingsUnlockPlus;

  /// No description provided for @settingsLockFeatures.
  ///
  /// In en, this message translates to:
  /// **'Lock features'**
  String get settingsLockFeatures;

  /// No description provided for @plusReasonDiscoverBenefits.
  ///
  /// In en, this message translates to:
  /// **'Discover all Plus benefits'**
  String get plusReasonDiscoverBenefits;

  /// No description provided for @seedStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get seedStarting;

  /// No description provided for @calendarYearFilmUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'{year} Annual Film Is Not Ready'**
  String calendarYearFilmUnavailableTitle(int year);

  /// No description provided for @calendarYearFilmUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'To create an annual film, at least 1 monthly film from this year must already be created.'**
  String get calendarYearFilmUnavailableBody;

  /// No description provided for @calendarYearFilmUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'There isn\'t a ready monthly film for {year} yet. You need to create monthly films first.'**
  String calendarYearFilmUnavailableHint(int year);

  /// No description provided for @calendarCreateMonthFilmCta.
  ///
  /// In en, this message translates to:
  /// **'Create {monthName} Film'**
  String calendarCreateMonthFilmCta(String monthName);

  /// No description provided for @calendarAddSecondToday.
  ///
  /// In en, this message translates to:
  /// **'Add a Second to Today'**
  String get calendarAddSecondToday;

  /// No description provided for @calendarAddSecondTodayLower.
  ///
  /// In en, this message translates to:
  /// **'Add a second to today'**
  String get calendarAddSecondTodayLower;

  /// No description provided for @calendarEmptyMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'{monthName} Is Empty'**
  String calendarEmptyMonthTitle(String monthName);

  /// No description provided for @calendarEmptyMonthBody.
  ///
  /// In en, this message translates to:
  /// **'To create a monthly film, at least 1 day in this month must be filled.'**
  String get calendarEmptyMonthBody;

  /// No description provided for @calendarEmptyMonthHint.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved a moment yet. You can start right now by adding one second for today.'**
  String get calendarEmptyMonthHint;

  /// No description provided for @calendarEmptyChannelHint.
  ///
  /// In en, this message translates to:
  /// **'This channel is empty. Add one second from today.'**
  String get calendarEmptyChannelHint;

  /// No description provided for @calendarMonthFilmMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Monthly film ({monthName})'**
  String calendarMonthFilmMenuItem(String monthName);

  /// No description provided for @calendarYearFilmMenuItem.
  ///
  /// In en, this message translates to:
  /// **'{year} annual film'**
  String calendarYearFilmMenuItem(int year);

  /// No description provided for @calendarBannerJobMessage.
  ///
  /// In en, this message translates to:
  /// **'{dayId} · {message}'**
  String calendarBannerJobMessage(String dayId, String message);

  /// No description provided for @dayCellFutureBlocked.
  ///
  /// In en, this message translates to:
  /// **'You can\'t add moments to future days.'**
  String get dayCellFutureBlocked;

  /// No description provided for @dayCellSemanticsFuture.
  ///
  /// In en, this message translates to:
  /// **'{dayLabel}, not here yet'**
  String dayCellSemanticsFuture(String dayLabel);

  /// No description provided for @dayCellSemanticsSaved.
  ///
  /// In en, this message translates to:
  /// **'{dayLabel}, moment saved'**
  String dayCellSemanticsSaved(String dayLabel);

  /// No description provided for @dayCellSemanticsTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'{dayLabel}, empty today'**
  String dayCellSemanticsTodayEmpty(String dayLabel);

  /// No description provided for @dayCellSemanticsEmpty.
  ///
  /// In en, this message translates to:
  /// **'{dayLabel}, empty day'**
  String dayCellSemanticsEmpty(String dayLabel);

  /// No description provided for @channelBarManage.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channelBarManage;

  /// No description provided for @monthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get monthJanuary;

  /// No description provided for @monthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get monthFebruary;

  /// No description provided for @monthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get monthMarch;

  /// No description provided for @monthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get monthApril;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get monthJune;

  /// No description provided for @monthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get monthJuly;

  /// No description provided for @monthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get monthAugust;

  /// No description provided for @monthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get monthSeptember;

  /// No description provided for @monthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get monthOctober;

  /// No description provided for @monthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get monthNovember;

  /// No description provided for @monthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get monthDecember;

  /// No description provided for @monthShortJanuary.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthShortJanuary;

  /// No description provided for @monthShortFebruary.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthShortFebruary;

  /// No description provided for @monthShortMarch.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthShortMarch;

  /// No description provided for @monthShortApril.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthShortApril;

  /// No description provided for @monthShortMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthShortMay;

  /// No description provided for @monthShortJune.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthShortJune;

  /// No description provided for @monthShortJuly.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthShortJuly;

  /// No description provided for @monthShortAugust.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthShortAugust;

  /// No description provided for @monthShortSeptember.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthShortSeptember;

  /// No description provided for @monthShortOctober.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthShortOctober;

  /// No description provided for @monthShortNovember.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthShortNovember;

  /// No description provided for @monthShortDecember.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthShortDecember;

  /// No description provided for @weekdayMondayShort.
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get weekdayMondayShort;

  /// No description provided for @weekdayTuesdayShort.
  ///
  /// In en, this message translates to:
  /// **'Tu'**
  String get weekdayTuesdayShort;

  /// No description provided for @weekdayWednesdayShort.
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get weekdayWednesdayShort;

  /// No description provided for @weekdayThursdayShort.
  ///
  /// In en, this message translates to:
  /// **'Th'**
  String get weekdayThursdayShort;

  /// No description provided for @weekdayFridayShort.
  ///
  /// In en, this message translates to:
  /// **'Fr'**
  String get weekdayFridayShort;

  /// No description provided for @weekdaySaturdayShort.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get weekdaySaturdayShort;

  /// No description provided for @weekdaySundayShort.
  ///
  /// In en, this message translates to:
  /// **'Su'**
  String get weekdaySundayShort;

  /// No description provided for @dateMonthYearFormat.
  ///
  /// In en, this message translates to:
  /// **'{monthName} {year}'**
  String dateMonthYearFormat(String monthName, int year);

  /// No description provided for @dateDayMonthYearFormat.
  ///
  /// In en, this message translates to:
  /// **'{day} {monthName} {year}'**
  String dateDayMonthYearFormat(int day, String monthName, int year);

  /// No description provided for @dateDayMonthFormat.
  ///
  /// In en, this message translates to:
  /// **'{day} {monthName}'**
  String dateDayMonthFormat(int day, String monthName);

  /// No description provided for @dateDayShortMonthFormat.
  ///
  /// In en, this message translates to:
  /// **'{day} {monthName}'**
  String dateDayShortMonthFormat(int day, String monthName);

  /// No description provided for @channelsManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Channels'**
  String get channelsManageTitle;

  /// No description provided for @channelsCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Channel'**
  String get channelsCreateTitle;

  /// No description provided for @channelsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Channel'**
  String get channelsEditTitle;

  /// No description provided for @channelsEditHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a channel to edit its name, avatar, or color.'**
  String get channelsEditHint;

  /// No description provided for @channelsCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create New Channel'**
  String get channelsCreateButton;

  /// No description provided for @channelsUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'Channel {channelName} updated'**
  String channelsUpdateMessage(String channelName);

  /// No description provided for @channelsDeleteMinOne.
  ///
  /// In en, this message translates to:
  /// **'At least one channel must exist.'**
  String get channelsDeleteMinOne;

  /// No description provided for @channelsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {channelName}?'**
  String channelsDeleteConfirmTitle(String channelName);

  /// No description provided for @channelsDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All saved moments and video clips in this channel will be deleted from your device.'**
  String get channelsDeleteConfirmBody;

  /// No description provided for @channelsDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Channel {channelName} deleted'**
  String channelsDeletedMessage(String channelName);

  /// No description provided for @channelsActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get channelsActiveBadge;

  /// No description provided for @channelsMomentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 moment saved} other{{count} moments saved}}'**
  String channelsMomentCount(int count);

  /// No description provided for @channelsEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit Channel'**
  String get channelsEditTooltip;

  /// No description provided for @channelsDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get channelsDefaultBadge;

  /// No description provided for @channelsDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete Channel'**
  String get channelsDeleteTooltip;

  /// No description provided for @channelsAvatarPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get channelsAvatarPickGallery;

  /// No description provided for @channelsAvatarPickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take with Camera'**
  String get channelsAvatarPickCamera;

  /// No description provided for @channelsAvatarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove Avatar'**
  String get channelsAvatarRemove;

  /// No description provided for @channelsAvatarTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to change avatar'**
  String get channelsAvatarTapHint;

  /// No description provided for @channelsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel Name'**
  String get channelsNameLabel;

  /// No description provided for @channelsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Family, Travel, Sports'**
  String get channelsNameHint;

  /// No description provided for @channelsColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel Color'**
  String get channelsColorLabel;

  /// No description provided for @channelsCreatePlusReason.
  ///
  /// In en, this message translates to:
  /// **'Plus for a new channel'**
  String get channelsCreatePlusReason;

  /// No description provided for @addMomentPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose one second'**
  String get addMomentPickTitle;

  /// No description provided for @addMomentPickBody.
  ///
  /// In en, this message translates to:
  /// **'Photos share 1 second. For video, you slide the 1-second window.'**
  String get addMomentPickBody;

  /// No description provided for @addMomentGalleryVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video from Gallery'**
  String get addMomentGalleryVideoTitle;

  /// No description provided for @addMomentGalleryVideoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trim 1 sec'**
  String get addMomentGalleryVideoSubtitle;

  /// No description provided for @addMomentGalleryPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo from Gallery'**
  String get addMomentGalleryPhotoTitle;

  /// No description provided for @addMomentGalleryPhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'1-5 photos'**
  String get addMomentGalleryPhotoSubtitle;

  /// No description provided for @addMomentCameraVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Video'**
  String get addMomentCameraVideoTitle;

  /// No description provided for @addMomentCameraVideoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get addMomentCameraVideoSubtitle;

  /// No description provided for @addMomentCameraPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get addMomentCameraPhotoTitle;

  /// No description provided for @addMomentCameraPhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get addMomentCameraPhotoSubtitle;

  /// No description provided for @addMomentSaveSingle.
  ///
  /// In en, this message translates to:
  /// **'Save This Moment'**
  String get addMomentSaveSingle;

  /// No description provided for @addMomentSaveMultiple.
  ///
  /// In en, this message translates to:
  /// **'Save Photos'**
  String get addMomentSaveMultiple;

  /// No description provided for @addMomentVideoTooShort.
  ///
  /// In en, this message translates to:
  /// **'Video must be at least 1 second'**
  String get addMomentVideoTooShort;

  /// No description provided for @addMomentPhotoCountShared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}} · {seconds} sec shared'**
  String addMomentPhotoCountShared(int count, String seconds);

  /// No description provided for @addMomentDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Clip length'**
  String get addMomentDurationLabel;

  /// No description provided for @addMomentDurationPlusHint.
  ///
  /// In en, this message translates to:
  /// **'1 sec is free · longer moments with Plus'**
  String get addMomentDurationPlusHint;

  /// No description provided for @addMomentDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String addMomentDurationSeconds(String seconds);

  /// No description provided for @plusReasonClipDuration.
  ///
  /// In en, this message translates to:
  /// **'Plus for longer moments'**
  String get plusReasonClipDuration;

  /// No description provided for @addMomentReorderPhotos.
  ///
  /// In en, this message translates to:
  /// **'Drag & Reorder'**
  String get addMomentReorderPhotos;

  /// No description provided for @addMomentPhotoPickError.
  ///
  /// In en, this message translates to:
  /// **'Photo could not be selected.'**
  String get addMomentPhotoPickError;

  /// No description provided for @addMomentVideoOpenError.
  ///
  /// In en, this message translates to:
  /// **'Video could not be opened.'**
  String get addMomentVideoOpenError;

  /// No description provided for @momentReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {when}?'**
  String momentReplaceTitle(String when);

  /// No description provided for @momentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {when}?'**
  String momentDeleteTitle(String when);

  /// No description provided for @filmStepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get filmStepCheck;

  /// No description provided for @filmStepMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get filmStepMusic;

  /// No description provided for @filmStepCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get filmStepCreate;

  /// No description provided for @filmStepMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get filmStepMonths;

  /// No description provided for @filmBackgroundContinueInfo.
  ///
  /// In en, this message translates to:
  /// **'Even if you close the app, merging continues in the background and you\'ll be notified when it completes.'**
  String get filmBackgroundContinueInfo;

  /// No description provided for @filmBackgroundContinueInfoIos.
  ///
  /// In en, this message translates to:
  /// **'Keep LifeReel open until the film is ready. If you leave the app for long, you may need to create it again.'**
  String get filmBackgroundContinueInfoIos;

  /// No description provided for @filmRenderQueueError.
  ///
  /// In en, this message translates to:
  /// **'Film could not be queued'**
  String get filmRenderQueueError;

  /// No description provided for @filmRenderFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Film Could Not Be Created'**
  String get filmRenderFailedTitle;

  /// No description provided for @filmRenderFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while creating the film.'**
  String get filmRenderFailedMessage;

  /// No description provided for @monthFilmReadyUpsellTitle.
  ///
  /// In en, this message translates to:
  /// **'Your film is ready'**
  String get monthFilmReadyUpsellTitle;

  /// No description provided for @monthFilmReadyUpsellBody.
  ///
  /// In en, this message translates to:
  /// **'Watch it now. With Plus you can remove the watermark and use your own music.'**
  String get monthFilmReadyUpsellBody;

  /// No description provided for @monthFilmTitleReady.
  ///
  /// In en, this message translates to:
  /// **'{monthName} film is ready'**
  String monthFilmTitleReady(String monthName);

  /// No description provided for @monthFilmTitlePlain.
  ///
  /// In en, this message translates to:
  /// **'{monthName} film'**
  String monthFilmTitlePlain(String monthName);

  /// No description provided for @monthFilmNoMoments.
  ///
  /// In en, this message translates to:
  /// **'No moment has been added for {monthName} yet. Add a moment first.'**
  String monthFilmNoMoments(String monthName);

  /// No description provided for @monthFilmAllDaysFilled.
  ///
  /// In en, this message translates to:
  /// **'All days are filled ({filledDays}/{totalDays}).'**
  String monthFilmAllDaysFilled(int filledDays, int totalDays);

  /// No description provided for @monthFilmMissingDays.
  ///
  /// In en, this message translates to:
  /// **'{missingDays, plural, =1{1 day was skipped} other{{missingDays} days were skipped}} ({filledDays}/{totalDays}). Missing days are not included in the film.'**
  String monthFilmMissingDays(int missingDays, int filledDays, int totalDays);

  /// No description provided for @monthFilmAddMomentCta.
  ///
  /// In en, this message translates to:
  /// **'Add a moment for {monthName}'**
  String monthFilmAddMomentCta(String monthName);

  /// No description provided for @monthFilmDayCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Day Check'**
  String get monthFilmDayCheckTitle;

  /// No description provided for @monthFilmDayCheckBody.
  ///
  /// In en, this message translates to:
  /// **'Your film length and missing days are being checked.'**
  String get monthFilmDayCheckBody;

  /// No description provided for @monthFilmSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'{monthName} Summary'**
  String monthFilmSummaryTitle(String monthName);

  /// No description provided for @monthFilmSummaryFilledDays.
  ///
  /// In en, this message translates to:
  /// **'Filled Days'**
  String get monthFilmSummaryFilledDays;

  /// No description provided for @monthFilmSummaryMissingDays.
  ///
  /// In en, this message translates to:
  /// **'Missing Days'**
  String get monthFilmSummaryMissingDays;

  /// No description provided for @monthFilmSummaryEstimatedDuration.
  ///
  /// In en, this message translates to:
  /// **'Estimated Film Length'**
  String get monthFilmSummaryEstimatedDuration;

  /// No description provided for @monthFilmSummaryDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String monthFilmSummaryDaysValue(int count);

  /// No description provided for @monthFilmSummarySecondsValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String monthFilmSummarySecondsValue(int count);

  /// No description provided for @monthFilmProceedWithMissing.
  ///
  /// In en, this message translates to:
  /// **'{missingDays, plural, =1{1 day is missing} other{{missingDays} days are missing}}. Missing days will be skipped without black frames, and a continuous {filledDays}-second video will be created. Do you want to continue?'**
  String monthFilmProceedWithMissing(int missingDays, int filledDays);

  /// No description provided for @monthFilmProceedComplete.
  ///
  /// In en, this message translates to:
  /// **'Great! All days are filled. A complete {filledDays}-second film will be created.'**
  String monthFilmProceedComplete(int filledDays);

  /// No description provided for @monthFilmMusicTitle.
  ///
  /// In en, this message translates to:
  /// **'Music Selection'**
  String get monthFilmMusicTitle;

  /// No description provided for @monthFilmMusicBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a background track to accompany your film.'**
  String get monthFilmMusicBody;

  /// No description provided for @monthFilmRenderingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {monthName} film is being prepared'**
  String monthFilmRenderingTitle(String monthName);

  /// No description provided for @monthFilmPreparingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your film is being prepared...'**
  String get monthFilmPreparingMessage;

  /// No description provided for @monthFilmRenderErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'There was a problem creating the film.'**
  String get monthFilmRenderErrorMessage;

  /// No description provided for @monthFilmPrevTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get monthFilmPrevTooltip;

  /// No description provided for @monthFilmNextTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get monthFilmNextTooltip;

  /// No description provided for @yearFilmTitle.
  ///
  /// In en, this message translates to:
  /// **'{year} Annual Film'**
  String yearFilmTitle(int year);

  /// No description provided for @yearFilmPlusReason.
  ///
  /// In en, this message translates to:
  /// **'Plus for annual film'**
  String get yearFilmPlusReason;

  /// No description provided for @yearFilmNoReadyMonthsBody.
  ///
  /// In en, this message translates to:
  /// **'No ready monthly film was found for {year}. Create monthly films first.'**
  String yearFilmNoReadyMonthsBody(int year);

  /// No description provided for @yearFilmAllMonthsReady.
  ///
  /// In en, this message translates to:
  /// **'All 12 months are ready. Monthly films merge with their real durations.'**
  String get yearFilmAllMonthsReady;

  /// No description provided for @yearFilmSomeMonthsReady.
  ///
  /// In en, this message translates to:
  /// **'{readyCount, plural, =1{1 month will be included} other{{readyCount} months will merge}}. Missing months ({missingLabels}) are skipped.'**
  String yearFilmSomeMonthsReady(int readyCount, String missingLabels);

  /// No description provided for @spanPrevYearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get spanPrevYearTooltip;

  /// No description provided for @spanNextYearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get spanNextYearTooltip;

  /// No description provided for @spanReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} ready'**
  String spanReadyTitle(String title);

  /// No description provided for @spanCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Month Check'**
  String get spanCheckTitle;

  /// No description provided for @spanCheckBody.
  ///
  /// In en, this message translates to:
  /// **'The scope of your annual film and ready months are being checked.'**
  String get spanCheckBody;

  /// No description provided for @spanSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} Summary'**
  String spanSummaryTitle(String title);

  /// No description provided for @spanSummaryReadyMonths.
  ///
  /// In en, this message translates to:
  /// **'Ready Months'**
  String get spanSummaryReadyMonths;

  /// No description provided for @spanSummaryMissingMonths.
  ///
  /// In en, this message translates to:
  /// **'Missing Months'**
  String get spanSummaryMissingMonths;

  /// No description provided for @spanSummaryMergeFormat.
  ///
  /// In en, this message translates to:
  /// **'Merge Format'**
  String get spanSummaryMergeFormat;

  /// No description provided for @spanSummaryReadyMonthsValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}} ({labels})'**
  String spanSummaryReadyMonthsValue(int count, String labels);

  /// No description provided for @spanSummaryMissingMonthsValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}} ({labels})'**
  String spanSummaryMissingMonthsValue(int count, String labels);

  /// No description provided for @spanSummaryMissingMonthsNone.
  ///
  /// In en, this message translates to:
  /// **'None (12/12 ready)'**
  String get spanSummaryMissingMonthsNone;

  /// No description provided for @spanSummaryMergeFormatValue.
  ///
  /// In en, this message translates to:
  /// **'Merges with real durations'**
  String get spanSummaryMergeFormatValue;

  /// No description provided for @spanProceedWithMissingMonths.
  ///
  /// In en, this message translates to:
  /// **'{missingCount, plural, =1{1 monthly film is not created yet} other{{missingCount} monthly films are not created yet}} ({missingLabels}). The ready months ({readyCount}) will be merged continuously by skipping missing months. Do you want to continue?'**
  String spanProceedWithMissingMonths(
    int missingCount,
    String missingLabels,
    int readyCount,
  );

  /// No description provided for @spanProceedComplete.
  ///
  /// In en, this message translates to:
  /// **'Great! All 12 months are ready. A complete annual film will be created.'**
  String get spanProceedComplete;

  /// No description provided for @spanMusicTitle.
  ///
  /// In en, this message translates to:
  /// **'Music Selection'**
  String get spanMusicTitle;

  /// No description provided for @spanMusicBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a background track to accompany your annual film.'**
  String get spanMusicBody;

  /// No description provided for @spanRenderingTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} is being prepared'**
  String spanRenderingTitle(String title);

  /// No description provided for @spanPreparingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your annual film is being prepared...'**
  String get spanPreparingMessage;

  /// No description provided for @spanRenderErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'There was a problem creating the annual film.'**
  String get spanRenderErrorMessage;

  /// No description provided for @shortFilmTitle.
  ///
  /// In en, this message translates to:
  /// **'30-second film'**
  String get shortFilmTitle;

  /// No description provided for @shortFilmPlusReason.
  ///
  /// In en, this message translates to:
  /// **'Plus for 30 sec'**
  String get shortFilmPlusReason;

  /// No description provided for @shortFilmEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No filled days yet. Add a moment first.'**
  String get shortFilmEmptyBody;

  /// No description provided for @shortFilmBody.
  ///
  /// In en, this message translates to:
  /// **'Up to 30 filled days, up to 30 seconds. Missing days do not become black frames. If there are more than 30, slide the start; the default is the last 30 days.'**
  String get shortFilmBody;

  /// No description provided for @paywallTitlePlus.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get paywallTitlePlus;

  /// No description provided for @paywallHero.
  ///
  /// In en, this message translates to:
  /// **'Days add up,\nthe film grows.'**
  String get paywallHero;

  /// No description provided for @paywallBenefitWatermarkFree.
  ///
  /// In en, this message translates to:
  /// **'Clean film without watermark'**
  String get paywallBenefitWatermarkFree;

  /// No description provided for @paywallBenefitMusic.
  ///
  /// In en, this message translates to:
  /// **'Use your own music from your device'**
  String get paywallBenefitMusic;

  /// No description provided for @paywallBenefitYearly.
  ///
  /// In en, this message translates to:
  /// **'Annual film and custom durations'**
  String get paywallBenefitYearly;

  /// No description provided for @paywallBenefitChannels.
  ///
  /// In en, this message translates to:
  /// **'Second and multiple channel support'**
  String get paywallBenefitChannels;

  /// No description provided for @paywallFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free stays:'**
  String get paywallFreeTitle;

  /// No description provided for @paywallFreeBody.
  ///
  /// In en, this message translates to:
  /// **'1 channel · 1 moment per day · 3 soundtracks · Watermarked monthly film · Sharing'**
  String get paywallFreeBody;

  /// No description provided for @paywallRestorePurchase.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get paywallRestorePurchase;

  /// No description provided for @paywallContinueWatermarked.
  ///
  /// In en, this message translates to:
  /// **'Continue with watermark'**
  String get paywallContinueWatermarked;

  /// No description provided for @paywallContinueFree.
  ///
  /// In en, this message translates to:
  /// **'Stay free for now'**
  String get paywallContinueFree;

  /// No description provided for @paywallOnboardingCtaWithPrice.
  ///
  /// In en, this message translates to:
  /// **'Try · then {price}'**
  String paywallOnboardingCtaWithPrice(String price);

  /// No description provided for @paywallOnboardingCtaNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Try 7 days free'**
  String get paywallOnboardingCtaNoPrice;

  /// No description provided for @paywallRegularCtaWithPrice.
  ///
  /// In en, this message translates to:
  /// **'Plus · {price}'**
  String paywallRegularCtaWithPrice(String price);

  /// No description provided for @paywallRegularCtaNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Plus'**
  String get paywallRegularCtaNoPrice;

  /// No description provided for @musicTitle.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicTitle;

  /// No description provided for @musicPreviewingStop.
  ///
  /// In en, this message translates to:
  /// **'Listening (Stop)'**
  String get musicPreviewingStop;

  /// No description provided for @musicHint.
  ///
  /// In en, this message translates to:
  /// **'The track is added and your original sound is lowered. Tap the play icon to preview.'**
  String get musicHint;

  /// No description provided for @musicOptionMemories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get musicOptionMemories;

  /// No description provided for @musicOptionGoldenHour.
  ///
  /// In en, this message translates to:
  /// **'Golden Hour'**
  String get musicOptionGoldenHour;

  /// No description provided for @musicOptionUplift.
  ///
  /// In en, this message translates to:
  /// **'Uplift'**
  String get musicOptionUplift;

  /// No description provided for @musicFromFile.
  ///
  /// In en, this message translates to:
  /// **'From File'**
  String get musicFromFile;

  /// No description provided for @musicSelectedFile.
  ///
  /// In en, this message translates to:
  /// **'Selected music'**
  String get musicSelectedFile;

  /// No description provided for @musicFileMissing.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get musicFileMissing;

  /// No description provided for @musicOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio could not be opened'**
  String get musicOpenFailed;

  /// No description provided for @musicTooShortForFilm.
  ///
  /// In en, this message translates to:
  /// **'Music must not be shorter than the film length ({windowSeconds}s)'**
  String musicTooShortForFilm(int windowSeconds);

  /// No description provided for @musicSelectedSection.
  ///
  /// In en, this message translates to:
  /// **'Selected Section: {start} - {end} ({windowSeconds} sec)'**
  String musicSelectedSection(String start, String end, String windowSeconds);

  /// No description provided for @musicTotalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total: {duration}'**
  String musicTotalDuration(String duration);

  /// No description provided for @musicDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag ({windowSeconds}s)  ·  Last {fadeSeconds}s fade'**
  String musicDragHint(int windowSeconds, String fadeSeconds);

  /// No description provided for @musicStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get musicStop;

  /// No description provided for @musicListenSelectedSection.
  ///
  /// In en, this message translates to:
  /// **'Listen to Selected Section'**
  String get musicListenSelectedSection;

  /// No description provided for @musicChooseDifferentSong.
  ///
  /// In en, this message translates to:
  /// **'Choose Different Song'**
  String get musicChooseDifferentSong;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorPermission.
  ///
  /// In en, this message translates to:
  /// **'Required storage or camera permission was not granted.'**
  String get errorPermission;

  /// No description provided for @errorCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be started. Please try again.'**
  String get errorCamera;

  /// No description provided for @errorUnsupportedVideo.
  ///
  /// In en, this message translates to:
  /// **'This video file could not be opened or is not supported.'**
  String get errorUnsupportedVideo;

  /// No description provided for @errorDatabase.
  ///
  /// In en, this message translates to:
  /// **'The database action could not be completed.'**
  String get errorDatabase;

  /// No description provided for @errorRenderEnqueue.
  ///
  /// In en, this message translates to:
  /// **'Film creation could not be queued.'**
  String get errorRenderEnqueue;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'A connection error occurred.'**
  String get errorNetwork;

  /// No description provided for @errorVideoPlayback.
  ///
  /// In en, this message translates to:
  /// **'Video could not be played.'**
  String get errorVideoPlayback;

  /// No description provided for @errorStoreNotLinked.
  ///
  /// In en, this message translates to:
  /// **'The store product is not connected yet.'**
  String get errorStoreNotLinked;

  /// No description provided for @errorStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is not responding right now.'**
  String get errorStoreUnavailable;

  /// No description provided for @errorPackagesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Packages could not be loaded.'**
  String get errorPackagesLoadFailed;

  /// No description provided for @errorPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase could not be completed.'**
  String get errorPurchaseFailed;

  /// No description provided for @errorRestoreNotFound.
  ///
  /// In en, this message translates to:
  /// **'No subscription was found to restore.'**
  String get errorRestoreNotFound;

  /// No description provided for @errorRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore could not be completed.'**
  String get errorRestoreFailed;

  /// No description provided for @plusPlanYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get plusPlanYearly;

  /// No description provided for @plusPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get plusPlanMonthly;

  /// No description provided for @plusTrialYearly.
  ///
  /// In en, this message translates to:
  /// **'7 days free, then yearly'**
  String get plusTrialYearly;

  /// No description provided for @plusTrialMonthly.
  ///
  /// In en, this message translates to:
  /// **'7 days free, then monthly'**
  String get plusTrialMonthly;

  /// No description provided for @plusTrialYearlyWithPrice.
  ///
  /// In en, this message translates to:
  /// **'7 days free, then {price}/year'**
  String plusTrialYearlyWithPrice(String price);

  /// No description provided for @plusTrialMonthlyWithPrice.
  ///
  /// In en, this message translates to:
  /// **'7 days free, then {price}/month'**
  String plusTrialMonthlyWithPrice(String price);

  /// No description provided for @plusReasonMusic.
  ///
  /// In en, this message translates to:
  /// **'Plus for your own music'**
  String get plusReasonMusic;

  /// No description provided for @plusReasonNewChannel.
  ///
  /// In en, this message translates to:
  /// **'Plus for new channel'**
  String get plusReasonNewChannel;

  /// No description provided for @plusReasonYearlyFilm.
  ///
  /// In en, this message translates to:
  /// **'Plus for annual film'**
  String get plusReasonYearlyFilm;

  /// No description provided for @plusReasonShortFilm.
  ///
  /// In en, this message translates to:
  /// **'Plus for 30 sec'**
  String get plusReasonShortFilm;

  /// No description provided for @developerReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get developerReady;

  /// No description provided for @seedInputsPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing inputs…'**
  String get seedInputsPreparing;

  /// No description provided for @seedNormalizeProgress.
  ///
  /// In en, this message translates to:
  /// **'Normalize {current}/{total} · {dayId}'**
  String seedNormalizeProgress(int current, int total, String dayId);

  /// No description provided for @seedCompletedDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day added} other{{count} days added}}'**
  String seedCompletedDays(int count);

  /// No description provided for @pocTitle.
  ///
  /// In en, this message translates to:
  /// **'LifeReel · F1 Engine PoC'**
  String get pocTitle;

  /// No description provided for @pocBridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge: {status}'**
  String pocBridge(String status);

  /// No description provided for @pocRunButton.
  ///
  /// In en, this message translates to:
  /// **'30 clips -> monthly MP4'**
  String get pocRunButton;

  /// No description provided for @pocRunButtonBusy.
  ///
  /// In en, this message translates to:
  /// **'Running…'**
  String get pocRunButtonBusy;

  /// No description provided for @pocForceFallback.
  ///
  /// In en, this message translates to:
  /// **'Force fallback encode'**
  String get pocForceFallback;

  /// No description provided for @pocLogPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The log will appear here.'**
  String get pocLogPlaceholder;

  /// No description provided for @pocStatusComplete.
  ///
  /// In en, this message translates to:
  /// **'Done - {durationSeconds}s film'**
  String pocStatusComplete(String durationSeconds);

  /// No description provided for @pocPreparingInputs.
  ///
  /// In en, this message translates to:
  /// **'Preparing inputs…'**
  String get pocPreparingInputs;

  /// No description provided for @pocNormalizeProgress.
  ///
  /// In en, this message translates to:
  /// **'Normalize {current}/{total} ({mediaType})…'**
  String pocNormalizeProgress(int current, int total, String mediaType);

  /// No description provided for @pocMediaTypePhoto.
  ///
  /// In en, this message translates to:
  /// **'photo'**
  String get pocMediaTypePhoto;

  /// No description provided for @pocMediaTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'video'**
  String get pocMediaTypeVideo;

  /// No description provided for @pocNormalizeStats.
  ///
  /// In en, this message translates to:
  /// **'  effect={effectId} {elapsedMs}ms v={hasVideo} a={hasAudio}'**
  String pocNormalizeStats(
    int effectId,
    int elapsedMs,
    String hasVideo,
    String hasAudio,
  );

  /// No description provided for @pocNormalizeAverage.
  ///
  /// In en, this message translates to:
  /// **'Normalize avg={averageMs}ms worst={worstMs}ms'**
  String pocNormalizeAverage(String averageMs, int worstMs);

  /// No description provided for @pocRemuxStart.
  ///
  /// In en, this message translates to:
  /// **'Remux…'**
  String get pocRemuxStart;

  /// No description provided for @pocFallbackEncodeStart.
  ///
  /// In en, this message translates to:
  /// **'Fallback encode…'**
  String get pocFallbackEncodeStart;

  /// No description provided for @pocRemuxResult.
  ///
  /// In en, this message translates to:
  /// **'Remux {elapsedMs}ms fallback={usedFallback} duration={durationSeconds}s ok={ok}'**
  String pocRemuxResult(
    int elapsedMs,
    String usedFallback,
    String durationSeconds,
    String ok,
  );

  /// No description provided for @pocTrackSummary.
  ///
  /// In en, this message translates to:
  /// **'Tracks: video={allHaveVideo} audio={allHaveAudio}'**
  String pocTrackSummary(String allHaveVideo, String allHaveAudio);

  /// No description provided for @pocGoalSummary.
  ///
  /// In en, this message translates to:
  /// **'Target: <=1500ms/clip, remux <=3000ms'**
  String get pocGoalSummary;

  /// No description provided for @pocReportPath.
  ///
  /// In en, this message translates to:
  /// **'Report: {path}'**
  String pocReportPath(String path);

  /// No description provided for @pocError.
  ///
  /// In en, this message translates to:
  /// **'ERROR: {message}'**
  String pocError(String message);

  /// No description provided for @plusPlanLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get plusPlanLifetime;

  /// No description provided for @plusFoundingBadge.
  ///
  /// In en, this message translates to:
  /// **'Founding member'**
  String get plusFoundingBadge;

  /// No description provided for @plusTrialDaysThenYearly.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then {price}/year'**
  String plusTrialDaysThenYearly(int days, String price);

  /// No description provided for @plusTrialDaysThenMonthly.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then {price}/month'**
  String plusTrialDaysThenMonthly(int days, String price);

  /// No description provided for @plusTrialDaysYearlyNoPrice.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then billed yearly'**
  String plusTrialDaysYearlyNoPrice(int days);

  /// No description provided for @plusYearlyNoTrial.
  ///
  /// In en, this message translates to:
  /// **'{price}/year · cancel anytime'**
  String plusYearlyNoTrial(String price);

  /// No description provided for @plusMonthlyNoTrial.
  ///
  /// In en, this message translates to:
  /// **'{price}/month · cancel anytime'**
  String plusMonthlyNoTrial(String price);

  /// No description provided for @plusMonthlyNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly · cancel anytime'**
  String get plusMonthlyNoPrice;

  /// No description provided for @plusLifetimeHint.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase · yours forever'**
  String get plusLifetimeHint;

  /// No description provided for @paywallCtaStartTrial.
  ///
  /// In en, this message translates to:
  /// **'Start {days}-day free trial'**
  String paywallCtaStartTrial(int days);

  /// No description provided for @musicPlusBadge.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get musicPlusBadge;

  /// No description provided for @musicPreviewTrack.
  ///
  /// In en, this message translates to:
  /// **'Preview {name}'**
  String musicPreviewTrack(String name);

  /// No description provided for @musicStopPreview.
  ///
  /// In en, this message translates to:
  /// **'Stop preview'**
  String get musicStopPreview;

  /// No description provided for @closeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeTooltip;

  /// No description provided for @paywallTrustTrial.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged today. Cancel before day {days} and you pay nothing.'**
  String paywallTrustTrial(int days);

  /// No description provided for @paywallTrustRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically. Cancel anytime.'**
  String get paywallTrustRenews;

  /// No description provided for @paywallTrustLifetime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase. No subscription.'**
  String get paywallTrustLifetime;

  /// No description provided for @paywallManageGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Manage or cancel anytime in Google Play › Subscriptions.'**
  String get paywallManageGooglePlay;

  /// No description provided for @paywallManageAppStore.
  ///
  /// In en, this message translates to:
  /// **'Manage or cancel anytime in Settings › Apple ID › Subscriptions.'**
  String get paywallManageAppStore;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your photos, videos and films are stored only on this device. LifeReel has no account and doesn\'t upload your moments anywhere.'**
  String get settingsPrivacyBody;

  /// No description provided for @photoRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemoveTooltip;

  /// No description provided for @onboardingHowBody.
  ///
  /// In en, this message translates to:
  /// **'Add a photo or video each day.\nAt the end of the month, your film is ready.'**
  String get onboardingHowBody;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @watchFilm.
  ///
  /// In en, this message translates to:
  /// **'Watch film'**
  String get watchFilm;

  /// No description provided for @filmEndCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Like your film?'**
  String get filmEndCardTitle;

  /// No description provided for @filmEndCardBody.
  ///
  /// In en, this message translates to:
  /// **'Remove the watermark and use your own music with Plus.'**
  String get filmEndCardBody;

  /// No description provided for @filmEndCardUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Remove watermark'**
  String get filmEndCardUpgrade;

  /// No description provided for @filmEndCardReplay.
  ///
  /// In en, this message translates to:
  /// **'Watch again'**
  String get filmEndCardReplay;

  /// No description provided for @calendarProgressMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day captured this month} other{{count} days captured this month}}'**
  String calendarProgressMonth(int count);

  /// No description provided for @calendarProgressStreak.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String calendarProgressStreak(int days);

  /// No description provided for @reminderSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Want a nudge tomorrow?'**
  String get reminderSheetTitle;

  /// No description provided for @reminderSheetBody.
  ///
  /// In en, this message translates to:
  /// **'One quick reminder a day, so your month film doesn\'t miss a day.'**
  String get reminderSheetBody;

  /// No description provided for @reminderSheetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remind me at {time}'**
  String reminderSheetConfirm(String time);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @settingsReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsReminder;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String settingsReminderTime(String time);

  /// No description provided for @settingsReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Skipped on days you\'ve already added a moment.'**
  String get settingsReminderHint;

  /// No description provided for @settingsReminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for LifeReel. Turn them on in system settings.'**
  String get settingsReminderDenied;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'One second from today?'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Your {month} film is waiting.'**
  String reminderNotificationBody(String month);

  /// No description provided for @addMomentPhotoSemantics.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String addMomentPhotoSemantics(int index, int count);

  /// No description provided for @legalTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTermsOfUse;

  /// No description provided for @legalPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyPolicy;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get settingsSupport;

  /// No description provided for @settingsManageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get settingsManageSubscription;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the page. Please check your connection.'**
  String get linkOpenFailed;

  /// No description provided for @settingsRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate LifeReel'**
  String get settingsRateApp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
