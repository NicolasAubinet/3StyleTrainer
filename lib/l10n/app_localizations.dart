import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @smartCube.
  ///
  /// In en, this message translates to:
  /// **'Smart cube'**
  String get smartCube;

  /// No description provided for @smartCubeConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect a smart cube'**
  String get smartCubeConnectTitle;

  /// No description provided for @smartCubeScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get smartCubeScanning;

  /// No description provided for @smartCubeBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Please turn on Bluetooth to connect your smart cube.'**
  String get smartCubeBluetoothOff;

  /// No description provided for @smartCubeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get smartCubeTryAgain;

  /// No description provided for @smartCubeNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No smart cubes found yet.\nPower on and turn your cube.'**
  String get smartCubeNoneFound;

  /// No description provided for @smartCubeConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get smartCubeConnect;

  /// No description provided for @smartCubeConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get smartCubeConnecting;

  /// No description provided for @smartCubeConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get smartCubeConnected;

  /// No description provided for @smartCubeConnectedToast.
  ///
  /// In en, this message translates to:
  /// **'Smart cube connected!'**
  String get smartCubeConnectedToast;

  /// No description provided for @smartCubeDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get smartCubeDisconnect;

  /// No description provided for @smartCubeBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get smartCubeBattery;

  /// No description provided for @smartCubeConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get smartCubeConnectFailed;

  /// No description provided for @smartCubeMacTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter smart cube MAC address'**
  String get smartCubeMacTitle;

  /// No description provided for @smartCubeMacHint.
  ///
  /// In en, this message translates to:
  /// **'AA:BB:CC:DD:EE:FF'**
  String get smartCubeMacHint;

  /// No description provided for @smartCubeMacOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time setup: the MAC is saved for this cube.'**
  String get smartCubeMacOneTime;

  /// No description provided for @smartCubeMacFind.
  ///
  /// In en, this message translates to:
  /// **'The Android and Windows versions show it while a cube is connected:'**
  String get smartCubeMacFind;

  /// No description provided for @smartCubeMacAndroidLink.
  ///
  /// In en, this message translates to:
  /// **'Android version'**
  String get smartCubeMacAndroidLink;

  /// No description provided for @smartCubeMacWindowsLink.
  ///
  /// In en, this message translates to:
  /// **'Windows version'**
  String get smartCubeMacWindowsLink;

  /// No description provided for @smartCubeMacLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get smartCubeMacLinkFailed;

  /// No description provided for @smartCubeHelp.
  ///
  /// In en, this message translates to:
  /// **'What a smart cube does'**
  String get smartCubeHelp;

  /// No description provided for @smartCubeIntroBody.
  ///
  /// In en, this message translates to:
  /// **'A Bluetooth smart cube reports every turn as you make it. Pair one and the trainer follows the cube itself.'**
  String get smartCubeIntroBody;

  /// No description provided for @smartCubeIntroTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'The timer runs itself'**
  String get smartCubeIntroTimingTitle;

  /// No description provided for @smartCubeIntroTimingBody.
  ///
  /// In en, this message translates to:
  /// **'No holding, no tapping. Each case starts on your first turn and stops the instant the alg lands.'**
  String get smartCubeIntroTimingBody;

  /// No description provided for @smartCubeIntroSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognition and execution, timed apart'**
  String get smartCubeIntroSplitTitle;

  /// No description provided for @smartCubeIntroSplitBody.
  ///
  /// In en, this message translates to:
  /// **'The trainer knows when you started turning, so every case splits into thinking time and turning time.'**
  String get smartCubeIntroSplitBody;

  /// No description provided for @smartCubeIntroErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Errors are caught and remembered'**
  String get smartCubeIntroErrorsTitle;

  /// No description provided for @smartCubeIntroErrorsBody.
  ///
  /// In en, this message translates to:
  /// **'Execute the wrong alg and it names the pair you actually did. Every mistake is logged per alg and feeds a Most failed practice source.'**
  String get smartCubeIntroErrorsBody;

  /// No description provided for @smartCubeIntroMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'See the moves you turned'**
  String get smartCubeIntroMovesTitle;

  /// No description provided for @smartCubeIntroMovesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap any case in the summary to see the exact sequence the cube saw. Useful for working out where an alg went wrong.'**
  String get smartCubeIntroMovesBody;

  /// No description provided for @smartCubeIntroModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Works with most smart cubes'**
  String get smartCubeIntroModelsTitle;

  /// No description provided for @smartCubeIntroModelsBody.
  ///
  /// In en, this message translates to:
  /// **'MoYu, GAN, QiYi, GoCube / Rubik\'s Connected, Giiker.'**
  String get smartCubeIntroModelsBody;

  /// No description provided for @smartCubeIntroDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get smartCubeIntroDone;

  /// No description provided for @smartCubeRecognition.
  ///
  /// In en, this message translates to:
  /// **'Recognition'**
  String get smartCubeRecognition;

  /// No description provided for @smartCubeExecution.
  ///
  /// In en, this message translates to:
  /// **'Execution'**
  String get smartCubeExecution;

  /// No description provided for @smartCubeRequeue.
  ///
  /// In en, this message translates to:
  /// **'Requeue case'**
  String get smartCubeRequeue;

  /// No description provided for @smartCubeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get smartCubeSkip;

  /// No description provided for @smartCubeReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to your cube…'**
  String get smartCubeReconnecting;

  /// No description provided for @smartCubeReconnectingHint.
  ///
  /// In en, this message translates to:
  /// **'The cube went to sleep or out of range. Turn a face to wake it — the run resumes on its own.'**
  String get smartCubeReconnectingHint;

  /// No description provided for @smartCubeResynced.
  ///
  /// In en, this message translates to:
  /// **'Cube re-synced — execute the alg from here'**
  String get smartCubeResynced;

  /// No description provided for @smartCubeSchemeUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'Letter-pair scheme not recognized — using press timing'**
  String get smartCubeSchemeUnrecognized;

  /// No description provided for @smartCubeWrongCase.
  ///
  /// In en, this message translates to:
  /// **'You executed {pair}'**
  String smartCubeWrongCase(String pair);

  /// No description provided for @smartCubeWrongOrientation.
  ///
  /// In en, this message translates to:
  /// **'Looks like {pair}, but held {top} top / {front} front'**
  String smartCubeWrongOrientation(String pair, String top, String front);

  /// No description provided for @smartCubeSwitchOrientation.
  ///
  /// In en, this message translates to:
  /// **'Switch to {top} / {front} & requeue'**
  String smartCubeSwitchOrientation(String top, String front);

  /// No description provided for @sessionSummary.
  ///
  /// In en, this message translates to:
  /// **'Session summary'**
  String get sessionSummary;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @repeatAll.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get repeatAll;

  /// No description provided for @practiceType.
  ///
  /// In en, this message translates to:
  /// **'Practice type'**
  String get practiceType;

  /// No description provided for @practiceTypeSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get practiceTypeSets;

  /// No description provided for @practiceTypeTimeRace.
  ///
  /// In en, this message translates to:
  /// **'Time race'**
  String get practiceTypeTimeRace;

  /// No description provided for @practiceTypeTimeRaceShort.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get practiceTypeTimeRaceShort;

  /// No description provided for @practiceTypeSlowest.
  ///
  /// In en, this message translates to:
  /// **'Slowest'**
  String get practiceTypeSlowest;

  /// No description provided for @practiceTypeLetterPairsList.
  ///
  /// In en, this message translates to:
  /// **'Letter pairs list'**
  String get practiceTypeLetterPairsList;

  /// No description provided for @letterPairsNextPrompt.
  ///
  /// In en, this message translates to:
  /// **'Next: {pair}'**
  String letterPairsNextPrompt(String pair);

  /// No description provided for @letterPairsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done!'**
  String get letterPairsAllDone;

  /// No description provided for @letterPairsRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get letterPairsRestart;

  /// No description provided for @completedAlgs.
  ///
  /// In en, this message translates to:
  /// **'Completed algs: '**
  String get completedAlgs;

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get again;

  /// No description provided for @targetTime.
  ///
  /// In en, this message translates to:
  /// **'Target time (seconds): '**
  String get targetTime;

  /// No description provided for @editTargetTime.
  ///
  /// In en, this message translates to:
  /// **'Edit target time'**
  String get editTargetTime;

  /// No description provided for @raceTime.
  ///
  /// In en, this message translates to:
  /// **'Race time (minutes): '**
  String get raceTime;

  /// No description provided for @showNextAlg.
  ///
  /// In en, this message translates to:
  /// **'Show next alg'**
  String get showNextAlg;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @allCasesWereSubTarget.
  ///
  /// In en, this message translates to:
  /// **'All cases were sub {targetTime}'**
  String allCasesWereSubTarget(Object targetTime);

  /// No description provided for @repeatTargetTime.
  ///
  /// In en, this message translates to:
  /// **'Repeat cases above {targetTime}s'**
  String repeatTargetTime(Object targetTime);

  /// No description provided for @corners.
  ///
  /// In en, this message translates to:
  /// **'Corners'**
  String get corners;

  /// No description provided for @edges.
  ///
  /// In en, this message translates to:
  /// **'Edges'**
  String get edges;

  /// No description provided for @flips.
  ///
  /// In en, this message translates to:
  /// **'2Flips'**
  String get flips;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @algSet.
  ///
  /// In en, this message translates to:
  /// **'Alg set'**
  String get algSet;

  /// No description provided for @selectSetsToPractice.
  ///
  /// In en, this message translates to:
  /// **'Select sets to practice ({count} selected, {algCount} algs)'**
  String selectSetsToPractice(int count, int algCount);

  /// No description provided for @selectAtLeastOneSet.
  ///
  /// In en, this message translates to:
  /// **'Select at least one set'**
  String get selectAtLeastOneSet;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @setAlgCount.
  ///
  /// In en, this message translates to:
  /// **'{count} algs'**
  String setAlgCount(int count);

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average: {average}'**
  String average(Object average);

  /// No description provided for @invertedAlgs.
  ///
  /// In en, this message translates to:
  /// **'Inverted algs'**
  String get invertedAlgs;

  /// No description provided for @createCustomSet.
  ///
  /// In en, this message translates to:
  /// **'Create custom set'**
  String get createCustomSet;

  /// No description provided for @editCustomSet.
  ///
  /// In en, this message translates to:
  /// **'Edit custom set'**
  String get editCustomSet;

  /// No description provided for @customSetName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customSetName;

  /// No description provided for @customSetAlgs.
  ///
  /// In en, this message translates to:
  /// **'Algs'**
  String get customSetAlgs;

  /// No description provided for @customSetAlgsHelper.
  ///
  /// In en, this message translates to:
  /// **'Comma or newline separated'**
  String get customSetAlgsHelper;

  /// No description provided for @emptyCustomSetName.
  ///
  /// In en, this message translates to:
  /// **'Custom set name cannot be empty'**
  String get emptyCustomSetName;

  /// No description provided for @customSetNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Custom set name already exists'**
  String get customSetNameAlreadyExists;

  /// No description provided for @customSetNoAlgs.
  ///
  /// In en, this message translates to:
  /// **'Add some algs before saving'**
  String get customSetNoAlgs;

  /// No description provided for @customSetPieceType.
  ///
  /// In en, this message translates to:
  /// **'Smart cube pieces'**
  String get customSetPieceType;

  /// No description provided for @customSetPieceTypeAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask next time'**
  String get customSetPieceTypeAsk;

  /// No description provided for @customSetPieceTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Corners or edges?'**
  String get customSetPieceTypeTitle;

  /// No description provided for @customSetPieceTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'These pairs work for several piece types, so your smart cube needs to know which one to check. Your answer is saved with the set.'**
  String get customSetPieceTypeMessage;

  /// No description provided for @deleteCustomSetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get deleteCustomSetConfirmTitle;

  /// No description provided for @deleteCustomSetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete set \'{name}\'?'**
  String deleteCustomSetConfirmMessage(Object name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @cornersScheme.
  ///
  /// In en, this message translates to:
  /// **'Corners scheme'**
  String get cornersScheme;

  /// No description provided for @edgesScheme.
  ///
  /// In en, this message translates to:
  /// **'Edges scheme'**
  String get edgesScheme;

  /// No description provided for @cornersPiecesOrder.
  ///
  /// In en, this message translates to:
  /// **'UBL UBR UFR UFL LUB LUF LDF LDB FUL FUR FDR FDL RUF RUB RDB RDF BUR BUL BDL BDR DFL DFR DBR DBL'**
  String get cornersPiecesOrder;

  /// No description provided for @edgesPiecesOrder.
  ///
  /// In en, this message translates to:
  /// **'UB UR UF UL LU LF LD LB FU FR FD FL RU RB RD RF BU BL BD BR DF DR DB DL'**
  String get edgesPiecesOrder;

  /// No description provided for @enterScheme.
  ///
  /// In en, this message translates to:
  /// **'Enter scheme text (one letter per sticker)'**
  String get enterScheme;

  /// No description provided for @invalidSchemeSize.
  ///
  /// In en, this message translates to:
  /// **'Invalid scheme size (expected {size} characters)'**
  String invalidSchemeSize(Object size);

  /// No description provided for @schemeCannotHaveDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Scheme cannot have duplicates'**
  String get schemeCannotHaveDuplicates;

  /// No description provided for @cornerBuffer.
  ///
  /// In en, this message translates to:
  /// **'Corner buffer'**
  String get cornerBuffer;

  /// No description provided for @edgeBuffer.
  ///
  /// In en, this message translates to:
  /// **'Edge buffer'**
  String get edgeBuffer;

  /// No description provided for @algTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Alg times'**
  String get algTimesTitle;

  /// No description provided for @statsType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get statsType;

  /// No description provided for @statsPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get statsPeriod;

  /// No description provided for @dateRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dateRangeAll;

  /// No description provided for @dateRangeLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get dateRangeLastYear;

  /// No description provided for @dateRangeLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get dateRangeLastMonth;

  /// No description provided for @dateRangeLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get dateRangeLastWeek;

  /// No description provided for @dateRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateRangeToday;

  /// No description provided for @noRecordedTimes.
  ///
  /// In en, this message translates to:
  /// **'No recorded times yet'**
  String get noRecordedTimes;

  /// No description provided for @noRecordedTimesHint.
  ///
  /// In en, this message translates to:
  /// **'Times are recorded in {mode} mode with \"{toggle}\" turned on.'**
  String noRecordedTimesHint(Object mode, Object toggle);

  /// No description provided for @recordTimes.
  ///
  /// In en, this message translates to:
  /// **'Record times'**
  String get recordTimes;

  /// No description provided for @recordTimesDisabledReason.
  ///
  /// In en, this message translates to:
  /// **'Turn off \'Show next alg\' to record times'**
  String get recordTimesDisabledReason;

  /// No description provided for @repeatUntilUnderTarget.
  ///
  /// In en, this message translates to:
  /// **'Repeat until under target'**
  String get repeatUntilUnderTarget;

  /// No description provided for @repeatUntilUnderTargetTooltip.
  ///
  /// In en, this message translates to:
  /// **'To finish the session, every case must be solved under the target time. A slower solve puts the case back into the run. Skip gives up on a case and logs it as an error.'**
  String get repeatUntilUnderTargetTooltip;

  /// No description provided for @deleteTimeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete time'**
  String get deleteTimeConfirmTitle;

  /// No description provided for @deleteTimeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this recorded time?'**
  String get deleteTimeConfirmMessage;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @exportSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Export saved'**
  String get exportSucceeded;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(Object error);

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @categoryRecordedTimes.
  ///
  /// In en, this message translates to:
  /// **'Recorded times'**
  String get categoryRecordedTimes;

  /// No description provided for @categoryCustomSets.
  ///
  /// In en, this message translates to:
  /// **'Custom sets'**
  String get categoryCustomSets;

  /// No description provided for @importResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Import result'**
  String get importResultTitle;

  /// No description provided for @importSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Import succeeded'**
  String get importSucceeded;

  /// No description provided for @importErrorInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'This file couldn\'t be read. Make sure it\'s a valid, uncorrupted export file.'**
  String get importErrorInvalidFile;

  /// No description provided for @importErrorUnknownFormat.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized file. This doesn\'t look like a 3-Style Trainer export.'**
  String get importErrorUnknownFormat;

  /// No description provided for @importErrorUnsupportedVersion.
  ///
  /// In en, this message translates to:
  /// **'This file was created by a newer version of the app. Please update to import it.'**
  String get importErrorUnsupportedVersion;

  /// No description provided for @importRecordedTimesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recorded time imported} other{{count} recorded times imported}}'**
  String importRecordedTimesCount(int count);

  /// No description provided for @importCustomSetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 custom set imported} other{{count} custom sets imported}}'**
  String importCustomSetsCount(int count);

  /// No description provided for @importSettingsApplied.
  ///
  /// In en, this message translates to:
  /// **'Settings applied'**
  String get importSettingsApplied;

  /// No description provided for @importSkippedCustomSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 custom set skipped (name already exists)} other{{count} custom sets skipped (names already exist)}}'**
  String importSkippedCustomSets(int count);

  /// No description provided for @clearAllTimes.
  ///
  /// In en, this message translates to:
  /// **'Clear all times'**
  String get clearAllTimes;

  /// No description provided for @clearAllTimesConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete ALL your times?'**
  String get clearAllTimesConfirmMessage;

  /// No description provided for @allTimesCleared.
  ///
  /// In en, this message translates to:
  /// **'All times deleted'**
  String get allTimesCleared;

  /// No description provided for @columnAlg.
  ///
  /// In en, this message translates to:
  /// **'Alg'**
  String get columnAlg;

  /// No description provided for @columnCount.
  ///
  /// In en, this message translates to:
  /// **'Num'**
  String get columnCount;

  /// No description provided for @columnMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get columnMin;

  /// No description provided for @columnMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get columnMax;

  /// No description provided for @columnAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get columnAvg;

  /// No description provided for @columnRecognition.
  ///
  /// In en, this message translates to:
  /// **'Recog'**
  String get columnRecognition;

  /// No description provided for @columnExecution.
  ///
  /// In en, this message translates to:
  /// **'Exec'**
  String get columnExecution;

  /// No description provided for @columnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get columnTotal;

  /// No description provided for @columnDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date - time'**
  String get columnDateTime;

  /// No description provided for @columnResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get columnResult;

  /// No description provided for @columnNumber.
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get columnNumber;

  /// No description provided for @columnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get columnTime;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeKeycap.
  ///
  /// In en, this message translates to:
  /// **'Keycap'**
  String get themeKeycap;

  /// No description provided for @themeSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get themeSlate;

  /// No description provided for @themeCubeFace.
  ///
  /// In en, this message translates to:
  /// **'Cube Face'**
  String get themeCubeFace;

  /// No description provided for @schemesSection.
  ///
  /// In en, this message translates to:
  /// **'Lettering schemes'**
  String get schemesSection;

  /// No description provided for @buffersSection.
  ///
  /// In en, this message translates to:
  /// **'Buffers'**
  String get buffersSection;

  /// No description provided for @cubeOrientationSection.
  ///
  /// In en, this message translates to:
  /// **'Smart cube orientation'**
  String get cubeOrientationSection;

  /// No description provided for @cubeTopColour.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get cubeTopColour;

  /// No description provided for @cubeFrontColour.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get cubeFrontColour;

  /// No description provided for @cubeOrientationHint.
  ///
  /// In en, this message translates to:
  /// **'How you hold the cube when solving. Used to detect completed cases from a connected smart cube.'**
  String get cubeOrientationHint;

  /// No description provided for @colourWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colourWhite;

  /// No description provided for @colourYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colourYellow;

  /// No description provided for @colourGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colourGreen;

  /// No description provided for @colourBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colourBlue;

  /// No description provided for @colourRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colourRed;

  /// No description provided for @colourOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colourOrange;

  /// No description provided for @showRecordingDot.
  ///
  /// In en, this message translates to:
  /// **'Show recording dot'**
  String get showRecordingDot;

  /// No description provided for @practiceTypeLetterPairsShort.
  ///
  /// In en, this message translates to:
  /// **'Pairs'**
  String get practiceTypeLetterPairsShort;

  /// No description provided for @slowestSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Slowest {type}'**
  String slowestSheetTitle(String type);

  /// No description provided for @slowestModeTopN.
  ///
  /// In en, this message translates to:
  /// **'Top N'**
  String get slowestModeTopN;

  /// No description provided for @slowestModeThreshold.
  ///
  /// In en, this message translates to:
  /// **'Above time'**
  String get slowestModeThreshold;

  /// No description provided for @slowestCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of algs'**
  String get slowestCountLabel;

  /// No description provided for @slowestThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Slower than (seconds)'**
  String get slowestThresholdLabel;

  /// No description provided for @slowestCasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cases} =1{1 case} other{{count} cases}}'**
  String slowestCasesCount(int count);

  /// No description provided for @slowestNoTimes.
  ///
  /// In en, this message translates to:
  /// **'No recorded times to practice yet'**
  String get slowestNoTimes;

  /// No description provided for @mostFailedSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Most failed {type}'**
  String mostFailedSheetTitle(String type);

  /// No description provided for @weaknessSourceSlowest.
  ///
  /// In en, this message translates to:
  /// **'Slowest'**
  String get weaknessSourceSlowest;

  /// No description provided for @weaknessSourceMostFailed.
  ///
  /// In en, this message translates to:
  /// **'Most failed'**
  String get weaknessSourceMostFailed;

  /// No description provided for @failedThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Failed at least (times)'**
  String get failedThresholdLabel;

  /// No description provided for @failedModeThreshold.
  ///
  /// In en, this message translates to:
  /// **'Min errors'**
  String get failedModeThreshold;

  /// No description provided for @slowestLockedReason.
  ///
  /// In en, this message translates to:
  /// **'Record some times in Time race first to practice your slowest cases'**
  String get slowestLockedReason;

  /// No description provided for @typeSubtitleLetters.
  ///
  /// In en, this message translates to:
  /// **'24-letter scheme'**
  String get typeSubtitleLetters;

  /// No description provided for @typeSubtitleFlips.
  ///
  /// In en, this message translates to:
  /// **'edge-flip cases'**
  String get typeSubtitleFlips;

  /// No description provided for @typeSubtitleTwists.
  ///
  /// In en, this message translates to:
  /// **'corner-twist cases'**
  String get typeSubtitleTwists;

  /// No description provided for @typeSubtitleCustom.
  ///
  /// In en, this message translates to:
  /// **'Create your own sets'**
  String get typeSubtitleCustom;

  /// No description provided for @twists.
  ///
  /// In en, this message translates to:
  /// **'2Twists'**
  String get twists;

  /// No description provided for @parity.
  ///
  /// In en, this message translates to:
  /// **'Parity'**
  String get parity;

  /// No description provided for @typeSubtitleParity.
  ///
  /// In en, this message translates to:
  /// **'2 corners + 2 edges'**
  String get typeSubtitleParity;

  /// No description provided for @statsSolvesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} solves'**
  String statsSolvesCount(int count);

  /// No description provided for @statsSpread.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max}s'**
  String statsSpread(String min, String max);

  /// No description provided for @totalSolves.
  ///
  /// In en, this message translates to:
  /// **'Total solves: {count}'**
  String totalSolves(Object count);

  /// No description provided for @globalAvg.
  ///
  /// In en, this message translates to:
  /// **'Global avg: {avg}'**
  String globalAvg(Object avg);

  /// No description provided for @totalTime.
  ///
  /// In en, this message translates to:
  /// **'Total time: {time}'**
  String totalTime(Object time);

  /// No description provided for @optionsSection.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get optionsSection;

  /// No description provided for @statSolved.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get statSolved;

  /// No description provided for @statAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statAverage;

  /// No description provided for @statSpread.
  ///
  /// In en, this message translates to:
  /// **'Spread'**
  String get statSpread;

  /// No description provided for @statHitTarget.
  ///
  /// In en, this message translates to:
  /// **'Hit target'**
  String get statHitTarget;

  /// No description provided for @summaryErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get summaryErrors;

  /// No description provided for @summaryTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get summaryTarget;

  /// No description provided for @mistakeExecuted.
  ///
  /// In en, this message translates to:
  /// **'Executed {pair}'**
  String mistakeExecuted(String pair);

  /// No description provided for @mistakeRequeued.
  ///
  /// In en, this message translates to:
  /// **'Requeued'**
  String get mistakeRequeued;

  /// No description provided for @mistakeSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get mistakeSkipped;

  /// No description provided for @mistakeRecovered.
  ///
  /// In en, this message translates to:
  /// **'Solved from a botched state'**
  String get mistakeRecovered;

  /// No description provided for @mistakeNoMoves.
  ///
  /// In en, this message translates to:
  /// **'No moves recorded'**
  String get mistakeNoMoves;

  /// No description provided for @rawMovesNote.
  ///
  /// In en, this message translates to:
  /// **'Raw reading — slices not reconstructed'**
  String get rawMovesNote;

  /// No description provided for @pillFastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get pillFastest;

  /// No description provided for @pillSlowest.
  ///
  /// In en, this message translates to:
  /// **'Slowest'**
  String get pillSlowest;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @deletedTime.
  ///
  /// In en, this message translates to:
  /// **'Deleted {alg} ({time}s)'**
  String deletedTime(String alg, String time);

  /// No description provided for @deleteUnavailableNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'This time wasn\'t recorded, nothing to delete'**
  String get deleteUnavailableNotRecorded;

  /// No description provided for @algStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alg stats'**
  String get algStatsTitle;

  /// No description provided for @statsViewTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get statsViewTimes;

  /// No description provided for @statsViewErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get statsViewErrors;

  /// No description provided for @totalErrors.
  ///
  /// In en, this message translates to:
  /// **'Total errors: {count}'**
  String totalErrors(Object count);

  /// No description provided for @columnErrorCount.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get columnErrorCount;

  /// No description provided for @errorsBreakdownWrong.
  ///
  /// In en, this message translates to:
  /// **'{count} wrong'**
  String errorsBreakdownWrong(Object count);

  /// No description provided for @errorsBreakdownRequeued.
  ///
  /// In en, this message translates to:
  /// **'{count} requeued'**
  String errorsBreakdownRequeued(Object count);

  /// No description provided for @errorsBreakdownSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String errorsBreakdownSkipped(Object count);

  /// No description provided for @errorsBreakdownRecovered.
  ///
  /// In en, this message translates to:
  /// **'{count} recovered'**
  String errorsBreakdownRecovered(Object count);

  /// No description provided for @errorsLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String errorsLastSeen(Object date);

  /// No description provided for @noRecordedErrors.
  ///
  /// In en, this message translates to:
  /// **'No recorded errors yet'**
  String get noRecordedErrors;

  /// No description provided for @noRecordedErrorsHint.
  ///
  /// In en, this message translates to:
  /// **'Errors are logged from smart-cube runs.'**
  String get noRecordedErrorsHint;

  /// No description provided for @deletedError.
  ///
  /// In en, this message translates to:
  /// **'Deleted {alg} error'**
  String deletedError(Object alg);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @smartCubeMac.
  ///
  /// In en, this message translates to:
  /// **'MAC'**
  String get smartCubeMac;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'3-Style Trainer {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutFeedback.
  ///
  /// In en, this message translates to:
  /// **'Found a bug or have a suggestion? Get in touch. Smart-cube support is new, so reports are welcome.'**
  String get aboutFeedback;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @otherAppsSection.
  ///
  /// In en, this message translates to:
  /// **'Also by me'**
  String get otherAppsSection;

  /// No description provided for @cubenchName.
  ///
  /// In en, this message translates to:
  /// **'Cubench'**
  String get cubenchName;

  /// No description provided for @cubenchTagline.
  ///
  /// In en, this message translates to:
  /// **'My speedcubing timer for Android.'**
  String get cubenchTagline;

  /// No description provided for @cubenchOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the Play Store'**
  String get cubenchOpenFailed;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
