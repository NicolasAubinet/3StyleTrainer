// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get smartCube => 'Smart cube';

  @override
  String get smartCubeConnectTitle => 'Connect a smart cube';

  @override
  String get smartCubeScanning => 'Scanning…';

  @override
  String get smartCubeBluetoothOff =>
      'Please turn on Bluetooth to connect your smart cube.';

  @override
  String get smartCubeTryAgain => 'Try again';

  @override
  String get smartCubeNoneFound =>
      'No smart cubes found yet.\nPower on and turn your cube.';

  @override
  String get smartCubeConnect => 'Connect';

  @override
  String get smartCubeConnecting => 'Connecting…';

  @override
  String get smartCubeConnected => 'Connected';

  @override
  String get smartCubeConnectedToast => 'Smart cube connected!';

  @override
  String get smartCubeDisconnect => 'Disconnect';

  @override
  String get smartCubeBattery => 'Battery';

  @override
  String get smartCubeConnectFailed => 'Connection failed';

  @override
  String get smartCubeMacTitle => 'Enter smart cube MAC address';

  @override
  String get smartCubeMacHint => 'AA:BB:CC:DD:EE:FF';

  @override
  String get smartCubeMacOneTime =>
      'One-time setup: the MAC is saved for this cube.';

  @override
  String get smartCubeMacFind =>
      'The Android and Windows versions show it while a cube is connected:';

  @override
  String get smartCubeMacAndroidLink => 'Android version';

  @override
  String get smartCubeMacWindowsLink => 'Windows version';

  @override
  String get smartCubeMacLinkFailed => 'Could not open the link';

  @override
  String get smartCubeHelp => 'What a smart cube does';

  @override
  String get smartCubeIntroBody =>
      'A Bluetooth smart cube reports every turn as you make it. Pair one and the trainer follows the cube itself.';

  @override
  String get smartCubeIntroTimingTitle => 'The timer runs itself';

  @override
  String get smartCubeIntroTimingBody =>
      'No holding, no tapping. Each case starts on your first turn and stops the instant the alg lands.';

  @override
  String get smartCubeIntroSplitTitle =>
      'Recognition and execution, timed apart';

  @override
  String get smartCubeIntroSplitBody =>
      'The trainer knows when you started turning, so every case splits into thinking time and turning time.';

  @override
  String get smartCubeIntroErrorsTitle => 'Errors are caught and remembered';

  @override
  String get smartCubeIntroErrorsBody =>
      'Execute the wrong alg and it names the pair you actually did. Every mistake is logged per alg and feeds a Most failed practice source.';

  @override
  String get smartCubeIntroMovesTitle => 'See the moves you turned';

  @override
  String get smartCubeIntroMovesBody =>
      'Tap any case in the summary to see the exact sequence the cube saw. Useful for working out where an alg went wrong.';

  @override
  String get smartCubeIntroModelsTitle => 'Works with most smart cubes';

  @override
  String get smartCubeIntroModelsBody =>
      'MoYu, GAN, QiYi, GoCube / Rubik\'s Connected, Giiker.';

  @override
  String get smartCubeIntroDone => 'Got it';

  @override
  String get smartCubeRecognition => 'Recognition';

  @override
  String get smartCubeExecution => 'Execution';

  @override
  String get smartCubeRequeue => 'Requeue case';

  @override
  String get smartCubeSkip => 'Skip';

  @override
  String get smartCubeReconnecting => 'Reconnecting to your cube…';

  @override
  String get smartCubeReconnectingHint =>
      'The cube went to sleep or out of range. Turn a face to wake it — the run resumes on its own.';

  @override
  String get smartCubeResynced => 'Cube re-synced — execute the alg from here';

  @override
  String get smartCubeSchemeUnrecognized =>
      'Letter-pair scheme not recognized — using press timing';

  @override
  String smartCubeWrongCase(String pair) {
    return 'You executed $pair';
  }

  @override
  String smartCubeWrongOrientation(String pair, String top, String front) {
    return 'Looks like $pair, but held $top top / $front front';
  }

  @override
  String smartCubeSwitchOrientation(String top, String front) {
    return 'Switch to $top / $front & requeue';
  }

  @override
  String get sessionSummary => 'Session summary';

  @override
  String get timer => 'Timer';

  @override
  String get repeatAll => 'Repeat all';

  @override
  String get practiceType => 'Practice type';

  @override
  String get practiceTypeSets => 'Sets';

  @override
  String get practiceTypeTimeRace => 'Time race';

  @override
  String get practiceTypeTimeRaceShort => 'Race';

  @override
  String get practiceTypeSlowest => 'Slowest';

  @override
  String get practiceTypeLetterPairsList => 'Letter pairs list';

  @override
  String letterPairsNextPrompt(String pair) {
    return 'Next: $pair';
  }

  @override
  String get letterPairsAllDone => 'All done!';

  @override
  String get letterPairsRestart => 'Restart';

  @override
  String get completedAlgs => 'Completed algs: ';

  @override
  String get again => 'Again';

  @override
  String get targetTime => 'Target time (seconds): ';

  @override
  String get editTargetTime => 'Edit target time';

  @override
  String get raceTime => 'Race time (minutes): ';

  @override
  String get showNextAlg => 'Show next alg';

  @override
  String get back => 'Back';

  @override
  String allCasesWereSubTarget(Object targetTime) {
    return 'All cases were sub $targetTime';
  }

  @override
  String repeatTargetTime(Object targetTime) {
    return 'Repeat cases above ${targetTime}s';
  }

  @override
  String get corners => 'Corners';

  @override
  String get edges => 'Edges';

  @override
  String get flips => '2Flips';

  @override
  String get start => 'Start';

  @override
  String get algSet => 'Alg set';

  @override
  String selectSetsToPractice(int count, int algCount) {
    return 'Select sets to practice ($count selected, $algCount algs)';
  }

  @override
  String get selectAtLeastOneSet => 'Select at least one set';

  @override
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String setAlgCount(int count) {
    return '$count algs';
  }

  @override
  String average(Object average) {
    return 'Average: $average';
  }

  @override
  String get invertedAlgs => 'Inverted algs';

  @override
  String get createCustomSet => 'Create custom set';

  @override
  String get editCustomSet => 'Edit custom set';

  @override
  String get customSetName => 'Name';

  @override
  String get customSetAlgs => 'Algs';

  @override
  String get customSetAlgsHelper => 'Comma or newline separated';

  @override
  String get emptyCustomSetName => 'Custom set name cannot be empty';

  @override
  String get customSetNameAlreadyExists => 'Custom set name already exists';

  @override
  String get customSetNoAlgs => 'Add some algs before saving';

  @override
  String get customSetPieceType => 'Smart cube pieces';

  @override
  String get customSetPieceTypeAsk => 'Ask next time';

  @override
  String get customSetPieceTypeTitle => 'Corners or edges?';

  @override
  String get customSetPieceTypeMessage =>
      'These pairs work for several piece types, so your smart cube needs to know which one to check. Your answer is saved with the set.';

  @override
  String get deleteCustomSetConfirmTitle => 'Confirm';

  @override
  String deleteCustomSetConfirmMessage(Object name) {
    return 'Are you sure you want to delete set \'$name\'?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get custom => 'Custom';

  @override
  String get settings => 'Settings';

  @override
  String get cornersScheme => 'Corners scheme';

  @override
  String get edgesScheme => 'Edges scheme';

  @override
  String get cornersPiecesOrder =>
      'UBL UBR UFR UFL LUB LUF LDF LDB FUL FUR FDR FDL RUF RUB RDB RDF BUR BUL BDL BDR DFL DFR DBR DBL';

  @override
  String get edgesPiecesOrder =>
      'UB UR UF UL LU LF LD LB FU FR FD FL RU RB RD RF BU BL BD BR DF DR DB DL';

  @override
  String get enterScheme => 'Enter scheme text (one letter per sticker)';

  @override
  String invalidSchemeSize(Object size) {
    return 'Invalid scheme size (expected $size characters)';
  }

  @override
  String get schemeCannotHaveDuplicates => 'Scheme cannot have duplicates';

  @override
  String get cornerBuffer => 'Corner buffer';

  @override
  String get edgeBuffer => 'Edge buffer';

  @override
  String get algTimesTitle => 'Alg times';

  @override
  String get statsType => 'Type';

  @override
  String get statsPeriod => 'Period';

  @override
  String get dateRangeAll => 'All';

  @override
  String get dateRangeLastYear => 'Last year';

  @override
  String get dateRangeLastMonth => 'Last month';

  @override
  String get dateRangeLastWeek => 'Last week';

  @override
  String get dateRangeToday => 'Today';

  @override
  String get noRecordedTimes => 'No recorded times yet';

  @override
  String noRecordedTimesHint(Object mode, Object toggle) {
    return 'Times are recorded in $mode mode with \"$toggle\" turned on.';
  }

  @override
  String get recordTimes => 'Record times';

  @override
  String get recordTimesDisabledReason =>
      'Turn off \'Show next alg\' to record times';

  @override
  String get repeatUntilUnderTarget => 'Repeat until under target';

  @override
  String get repeatUntilUnderTargetTooltip =>
      'To finish the session, every case must be solved under the target time. A slower solve puts the case back into the run. Skip gives up on a case and logs it as an error.';

  @override
  String get deleteTimeConfirmTitle => 'Delete time';

  @override
  String get deleteTimeConfirmMessage => 'Delete this recorded time?';

  @override
  String get exportData => 'Export data';

  @override
  String get exportSucceeded => 'Export saved';

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get importData => 'Import data';

  @override
  String get export => 'Export';

  @override
  String get import => 'Import';

  @override
  String get categoryRecordedTimes => 'Recorded times';

  @override
  String get categoryCustomSets => 'Custom sets';

  @override
  String get importResultTitle => 'Import result';

  @override
  String get importSucceeded => 'Import succeeded';

  @override
  String get importErrorInvalidFile =>
      'This file couldn\'t be read. Make sure it\'s a valid, uncorrupted export file.';

  @override
  String get importErrorUnknownFormat =>
      'Unrecognized file. This doesn\'t look like a 3-Style Trainer export.';

  @override
  String get importErrorUnsupportedVersion =>
      'This file was created by a newer version of the app. Please update to import it.';

  @override
  String importRecordedTimesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded times imported',
      one: '1 recorded time imported',
    );
    return '$_temp0';
  }

  @override
  String importCustomSetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count custom sets imported',
      one: '1 custom set imported',
    );
    return '$_temp0';
  }

  @override
  String get importSettingsApplied => 'Settings applied';

  @override
  String importSkippedCustomSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count custom sets skipped (names already exist)',
      one: '1 custom set skipped (name already exists)',
    );
    return '$_temp0';
  }

  @override
  String get clearAllTimes => 'Clear all times';

  @override
  String get clearAllTimesConfirmMessage =>
      'Are you sure you want to delete ALL your times?';

  @override
  String get allTimesCleared => 'All times deleted';

  @override
  String get columnAlg => 'Alg';

  @override
  String get columnCount => 'Num';

  @override
  String get columnMin => 'Min';

  @override
  String get columnMax => 'Max';

  @override
  String get columnAvg => 'Avg';

  @override
  String get columnRecognition => 'Recog';

  @override
  String get columnExecution => 'Exec';

  @override
  String get columnTotal => 'Total';

  @override
  String get columnDateTime => 'Date - time';

  @override
  String get columnResult => 'Result';

  @override
  String get columnNumber => '#';

  @override
  String get columnTime => 'Time';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeKeycap => 'Keycap';

  @override
  String get themeSlate => 'Slate';

  @override
  String get themeCubeFace => 'Cube Face';

  @override
  String get schemesSection => 'Lettering schemes';

  @override
  String get buffersSection => 'Buffers';

  @override
  String get cubeOrientationSection => 'Smart cube orientation';

  @override
  String get cubeTopColour => 'Top';

  @override
  String get cubeFrontColour => 'Front';

  @override
  String get cubeOrientationHint =>
      'How you hold the cube when solving. Used to detect completed cases from a connected smart cube.';

  @override
  String get colourWhite => 'White';

  @override
  String get colourYellow => 'Yellow';

  @override
  String get colourGreen => 'Green';

  @override
  String get colourBlue => 'Blue';

  @override
  String get colourRed => 'Red';

  @override
  String get colourOrange => 'Orange';

  @override
  String get showRecordingDot => 'Show recording dot';

  @override
  String get practiceTypeLetterPairsShort => 'Pairs';

  @override
  String slowestSheetTitle(String type) {
    return 'Slowest $type';
  }

  @override
  String get slowestModeTopN => 'Top N';

  @override
  String get slowestModeThreshold => 'Above time';

  @override
  String get slowestCountLabel => 'Number of algs';

  @override
  String get slowestThresholdLabel => 'Slower than (seconds)';

  @override
  String slowestCasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cases',
      one: '1 case',
      zero: 'No cases',
    );
    return '$_temp0';
  }

  @override
  String get slowestNoTimes => 'No recorded times to practice yet';

  @override
  String mostFailedSheetTitle(String type) {
    return 'Most failed $type';
  }

  @override
  String get weaknessSourceSlowest => 'Slowest';

  @override
  String get weaknessSourceMostFailed => 'Most failed';

  @override
  String get failedThresholdLabel => 'Failed at least (times)';

  @override
  String get failedModeThreshold => 'Min errors';

  @override
  String get slowestLockedReason =>
      'Record some times in Time race first to practice your slowest cases';

  @override
  String get typeSubtitleLetters => '24-letter scheme';

  @override
  String get typeSubtitleFlips => 'edge-flip cases';

  @override
  String get typeSubtitleTwists => 'corner-twist cases';

  @override
  String get typeSubtitleCustom => 'Create your own sets';

  @override
  String get twists => '2Twists';

  @override
  String get parity => 'Parity';

  @override
  String get typeSubtitleParity => '2 corners + 2 edges';

  @override
  String statsSolvesCount(int count) {
    return '$count solves';
  }

  @override
  String statsSpread(String min, String max) {
    return '$min–${max}s';
  }

  @override
  String totalSolves(Object count) {
    return 'Total solves: $count';
  }

  @override
  String globalAvg(Object avg) {
    return 'Global avg: $avg';
  }

  @override
  String totalTime(Object time) {
    return 'Total time: $time';
  }

  @override
  String get optionsSection => 'Options';

  @override
  String get statSolved => 'Solved';

  @override
  String get statAverage => 'Average';

  @override
  String get statSpread => 'Spread';

  @override
  String get statHitTarget => 'Hit target';

  @override
  String get summaryErrors => 'Errors';

  @override
  String get summaryTarget => 'Target';

  @override
  String mistakeExecuted(String pair) {
    return 'Executed $pair';
  }

  @override
  String get mistakeRequeued => 'Requeued';

  @override
  String get mistakeSkipped => 'Skipped';

  @override
  String get mistakeRecovered => 'Solved from a botched state';

  @override
  String get mistakeNoMoves => 'No moves recorded';

  @override
  String get rawMovesNote => 'Raw reading — slices not reconstructed';

  @override
  String get pillFastest => 'Fastest';

  @override
  String get pillSlowest => 'Slowest';

  @override
  String get undo => 'Undo';

  @override
  String deletedTime(String alg, String time) {
    return 'Deleted $alg (${time}s)';
  }

  @override
  String get deleteUnavailableNotRecorded =>
      'This time wasn\'t recorded, nothing to delete';

  @override
  String get algStatsTitle => 'Alg stats';

  @override
  String get statsViewTimes => 'Times';

  @override
  String get statsViewErrors => 'Errors';

  @override
  String totalErrors(Object count) {
    return 'Total errors: $count';
  }

  @override
  String get columnErrorCount => 'Errors';

  @override
  String errorsBreakdownWrong(Object count) {
    return '$count wrong';
  }

  @override
  String errorsBreakdownRequeued(Object count) {
    return '$count requeued';
  }

  @override
  String errorsBreakdownSkipped(Object count) {
    return '$count skipped';
  }

  @override
  String errorsBreakdownRecovered(Object count) {
    return '$count recovered';
  }

  @override
  String errorsLastSeen(Object date) {
    return 'Last: $date';
  }

  @override
  String get noRecordedErrors => 'No recorded errors yet';

  @override
  String get noRecordedErrorsHint => 'Errors are logged from smart-cube runs.';

  @override
  String deletedError(Object alg) {
    return 'Deleted $alg error';
  }

  @override
  String get copy => 'Copy';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get smartCubeMac => 'MAC';

  @override
  String get aboutSection => 'About';

  @override
  String aboutVersion(String version) {
    return '3-Style Trainer $version';
  }

  @override
  String get aboutFeedback =>
      'Found a bug or have a suggestion? Get in touch. Smart-cube support is new, so reports are welcome.';

  @override
  String get contact => 'Contact';

  @override
  String get otherAppsSection => 'Also by me';

  @override
  String get cubenchName => 'Cubench';

  @override
  String get cubenchTagline => 'My speedcubing timer for Android.';

  @override
  String get cubenchOpenFailed => 'Could not open the Play Store';
}
