import 'dart:async' as async;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartcube/smartcube.dart';
import 'package:three_style_trainer/database_manager.dart';
import 'package:timer_count_down/timer_count_down.dart';

import '../alg_provider.dart';
import '../alg_structs.dart';
import '../equalizing_selector.dart';
import '../l10n/app_localizations.dart';
import '../practice_type.dart';
import '../settings.dart';
import '../smart_cube/cube_orientation.dart';
import '../smart_cube/cube_run.dart';
import '../smart_cube/move_reconstruction.dart';
import '../smart_cube/orientation_diagnostics.dart';
import '../smart_cube/solve_trace.dart';
import '../smart_cube/three_style_geometry.dart';
import '../smart_cube_manager.dart';
import '../theme/app_palette.dart';
import '../theme/theme_scope.dart';
import '../utils.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/recording_dot.dart';
import 'session_summary_screen.dart';

const double MINIMUM_ALLOWED_TIME = 0.30; // to prevent misclick via double tap

class TimerScreen extends StatefulWidget {
  final PracticeType practiceType;
  final double targetTime;
  final double raceTime;
  final AlgProvider algProvider;
  final AlgType algType;
  final List<String> skippedAlgs;
  final int algsShownInAdvance;
  final bool recordTimes;

  /// Set-based runs only: a solve over the target puts the case back into the
  /// run, so the session ends when every case has gone under target (or was
  /// skipped, which logs an error).
  final bool repeatUntilUnderTarget;

  TimerScreen(this.practiceType, this.targetTime, this.raceTime,
      this.algProvider, this.algType, this.algsShownInAdvance,
      {this.skippedAlgs = const [],
      this.recordTimes = true,
      this.repeatUntilUnderTarget = false});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  bool isPressed = false;
  var stopwatch = Stopwatch();
  var times = <AlgTime>[];
  var skippedAlgs = <String>[];
  Alg? alg;
  var nextAlgs = <Alg>[];
  late async.Timer refreshTimer;
  DateTime? timerStartTime;
  bool isReady = false;

  // Cube-driven mode: a connected smart cube drives arming/advance instead of
  // press-and-release. Active only for alg types the geometry supports.
  late final bool _cubeMode;
  // The alg type driving cube geometry: the run's own type when supported, or —
  // for a custom set — the scheme its pairs were detected as. Null when the cube
  // can't drive this run (geometry paths use this, not widget.algType).
  AlgType? _cubeAlgType;
  CubeRunController? _cubeRun;
  async.StreamSubscription<CubeState>? _stateSub;
  async.StreamSubscription<CubeMove>? _moveSub;
  async.StreamSubscription<CubeState>? _resyncSub;
  // The cube dropped and is being reconnected: the run pauses until it is back.
  bool _reconnecting = false;
  // The link dropped: what the cube reports is stale until the resync re-anchors
  // us, and judging it meanwhile would abandon or falsely complete the case.
  bool _awaitingResync = false;

  _CubeFeedback? _feedback;
  // The feedback was carried over from the case that just went wrong; it stays
  // up on the new case until the user starts turning again.
  bool _carriedFeedback = false;
  // Un-normalised cube state at case start, for the orientation sweep.
  String? _caseRawStart;
  // The last state the cube reported, un-normalised: at the case's first move,
  // the reading from just before that turn.
  String? _lastReading;
  bool _orientationConfirmed = false;
  // The cube re-synced mid-case, so its time is no longer honest: don't record
  // it. Not a user mistake — it never reaches the summary's errors.
  bool _caseSpoiled = false;
  List<String> _pairPool = const [];
  // The target the run is judged against. Starts from the menu's value; editing
  // it on the summary updates it for the rest of the session, not just that one
  // summary.
  late double _targetTime = widget.targetTime;

  // Cases the user got wrong this run (cube-driven only); shown in the summary.
  final List<AlgMistake> mistakes = [];
  // Cases already written to the errors history this run, by row id. Forgetting
  // an alg and botching it three times in one session is one weak case, not
  // three, so a case gets a single row — the summary still shows every slip.
  final Map<String, int> _mistakeRows = {};
  final Map<String, AlgMistakeKind> _mistakeKinds = {};
  // Moves turned since the current case started, in the user's holding frame —
  // what a botched attempt actually did. Capped so a long flail can't grow
  // without bound.
  // Kept as raw CubeMoves, not notation: the slice reconstruction needs the
  // timestamps to tell a slice from two turns done at once, and the frame
  // correction is applied once over the whole sequence rather than per move.
  final List<CubeMove> _caseMoves = [];
  static const int _MAX_STORED_MOVES = 120;

  // The lists the open summary is showing. A reconstruction finishes after its
  // case does — often after the summary is up — so it patches these too and
  // bumps the revision, and the row becomes openable where it stands.
  List<AlgTime>? _summaryTimes;
  List<AlgMistake>? _summaryMistakes;
  final ValueNotifier<int> _summaryRevision = ValueNotifier(0);

  // How long the cube must sit still before a non-completing state is judged a
  // mistake. Algs are meant to flow, so a pause this long already means you've
  // stopped — waiting any longer just leaves the error hanging unexplained.
  static const Duration _FEEDBACK_QUIET_PERIOD = Duration(milliseconds: 500);
  // How long it must sit still before that state is remembered as a baseline.
  // Shorter than the verdict: the gap between two attempts has to count, or a
  // case whose baseline the cube has left can never be completed.
  static const Duration _BASELINE_QUIET_PERIOD = Duration(milliseconds: 150);
  async.Timer? _feedbackTimer;
  async.Timer? _baselineTimer;

  // Brief flash on auto-advance: green on a clean completion, red on an error.
  bool _advanceFlash = false;
  bool _flashError = false;
  async.Timer? _advanceFlashTimer;
  // Ignore the requeue button briefly after an auto-advance so a reflexive
  // press can't requeue the freshly-shown next case.
  bool _requeueBlocked = false;
  async.Timer? _requeueDebounce;

  // Records one solved case: appends to the session list and, for recording
  // runs, writes the DB row and nudges the selector. Shared by both timing
  // modes. Cube runs patch the replay into the row once it is reconstructed.
  void _recordSolve(Alg solved, int elapsedMilliseconds, {int? recognitionMs}) {
    // The solve's timestamp; for recorded runs the same value is written to the
    // DB row, so the summary can delete that exact row.
    final int timestamp = DateTime.now().millisecondsSinceEpoch;
    times.add(AlgTime(times.length + 1, elapsedMilliseconds, solved,
        timestamp: timestamp, recognitionMs: recognitionMs));
    if (_isRecordingRun) {
      DatabaseManager().insertResult(
          widget.algType, solved.name, elapsedMilliseconds,
          timestamp: timestamp, recognitionMs: recognitionMs);
      // Keep the selector's weights fresh across a long "again" chain.
      final provider = widget.algProvider;
      if (provider is EqualizingSelector) {
        provider.recordSolve(solved.name);
      }
    }
  }

  void _onTapDown() {
    if (_cubeMode ||
        !isReady ||
        isPressed ||
        alg == null ||
        stopwatch.elapsedMilliseconds / 1000 < MINIMUM_ALLOWED_TIME) {
      return;
    }

    setState(() {
      isPressed = true;
      stopwatch.stop();
      _recordSolve(alg!, stopwatch.elapsedMilliseconds);
    });
  }

  void _onTapUp() async {
    if (_cubeMode || !isReady || alg == null || !isPressed) {
      return;
    }

    // The solve was recorded on tap-down; over target it goes back in the pool.
    final AlgTime finished = times.last;
    final overTarget =
        _reviewActive && !isUnderTargetTime(finished.timeMs, _targetTime);

    setState(() {
      isPressed = false;
      stopwatch.reset();
      _advancePressCase(requeueAfter: overTarget ? finished.alg.name : null);
    });

    if (alg == null) {
      await _finishPressSession();
    }
  }

  // Draw the next case; when [requeueAfter] is set, that case is re-inserted
  // only after the draw, so it never comes straight back — unless it was the
  // last one left (same rule as _startCubeCase).
  void _advancePressCase({String? requeueAfter}) {
    Alg? nextAlg = _fetchNextAlg();
    if (requeueAfter != null) {
      widget.algProvider.requeue(requeueAfter);
      nextAlg ??= _fetchNextAlg();
    }
    if (nextAlg != null) {
      nextAlgs.insert(0, nextAlg);
    }
    alg = nextAlgs.isEmpty ? null : nextAlgs.removeLast();
    if (alg != null) {
      stopwatch.start();
    }
  }

  // Review mode's escape hatch for a case that won't go under target: logged as
  // an error, dropped from the rest of the run, no time recorded.
  void _skipPressCase() {
    if (_cubeMode || !isReady || isPressed || alg == null) return;
    final skipped = alg!;
    setState(() {
      mistakes.add(
          AlgMistake(mistakes.length + 1, skipped, AlgMistakeKind.skipped));
      widget.algProvider.skip(skipped.name);
      stopwatch.reset();
      _advancePressCase();
    });
    if (alg == null) _finishPressSession();
  }

  Future<void> _finishPressSession() async {
    final timesCopy = List<AlgTime>.from(times);
    final mistakesCopy = List<AlgMistake>.from(mistakes);
    final totalTimeMs = _elapsedSessionMs();
    if (widget.practiceType.isSetBased) {
      setState(() {
        times.clear();
        mistakes.clear();
        timerStartTime = null;
      });
    }

    final result = await _pushSummary(timesCopy, totalTimeMs, mistakesCopy);

    setState(() {
      isReady = false;
    });

    if (result == "repeat_all") {
      widget.algProvider.reset(skippedAlgs: skippedAlgs);
    } else if (result == "repeat_target_time") {
      for (AlgTime algTime in timesCopy) {
        if (isUnderTargetTime(algTime.timeMs, _targetTime)) {
          skippedAlgs.add(algTime.alg.name);
        }
      }
      widget.algProvider.reset(skippedAlgs: skippedAlgs);
    } else {
      if (mounted && context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  bool get _reviewActive =>
      widget.repeatUntilUnderTarget && widget.practiceType.isSetBased;

  bool get _isRecordingRun => isRecordingRun(
        practiceType: widget.practiceType,
        algType: widget.algType,
        algsShownInAdvance: widget.algsShownInAdvance,
        recordTimes: widget.recordTimes,
      );

  // Deletion of recorded rows is wired only for recording runs; a non-recording
  // summary gets no delete callbacks (swiping there just explains why).
  SessionSummaryScreen _buildSummary(List<AlgTime> algTimes, int totalTimeMs,
      {List<AlgMistake> algMistakes = const []}) {
    final recording = _isRecordingRun;
    return SessionSummaryScreen(
      algTimes: algTimes,
      mistakes: algMistakes,
      revision: _summaryRevision,
      cubeDriven: _cubeMode,
      algType: widget.algType,
      targetTime: _targetTime,
      onTargetTimeChanged: (t) => setState(() => _targetTime = t),
      practiceType: widget.practiceType,
      totalTimeMs: totalTimeMs,
      onDeleteFromDb: recording
          ? (t) => DatabaseManager().deleteRecordedResult(
              widget.algType, t.alg.name, t.timeMs, t.timestamp)
          : null,
      onRestoreToDb: recording
          ? (t) => DatabaseManager().insertResult(
              widget.algType, t.alg.name, t.timeMs,
              timestamp: t.timestamp, recognitionMs: t.recognitionMs)
          : null,
    );
  }

  Alg? _fetchNextAlg() {
    if (widget.practiceType == PracticeType.timeRace) {
      return widget.algProvider.getNextAlg();
    }

    Alg? nextAlg;
    do {
      nextAlg = widget.algProvider.getNextAlg();
    } while (nextAlg != null && skippedAlgs.contains(nextAlg.name));
    return nextAlg;
  }

  // ---- Cube-driven mode ----------------------------------------------------

  // The alg type whose geometry drives cube-completion, or null if the cube
  // can't drive this run. A custom set is matched against the known schemes; a
  // supported type drives itself only if its pairs actually map (parity needs
  // the edge buffer adjacent to the corner buffer, else it's unmappable).
  AlgType? _resolveCubeAlgType(SmartCubeManager mgr) {
    if (!mgr.isConnected) return null;
    if (widget.algType == AlgType.Custom) {
      final p = widget.algProvider;
      return ThreeStyleGeometry.detectAlgType(_customPairs,
          preferred: p is CustomProvider ? p.pieceType : null);
    }
    if (!CubeRunController.supports(widget.algType)) return null;
    final pool = enumerateAlgs(widget.algType);
    final mappable = pool.isNotEmpty &&
        pool.every((p) => ThreeStyleGeometry.expectedAfterPair(
                CubeState.solvedFacelets, p, widget.algType) !=
            null);
    return mappable ? widget.algType : null;
  }

  List<String> get _customPairs {
    final p = widget.algProvider;
    return p is CustomProvider ? p.letterPairs : const [];
  }

  String get _rawFacelets =>
      SmartCubeManager().cube?.currentState.facelets ??
      CubeState.solvedFacelets;

  String get _currentFacelets => _normalise(_rawFacelets);

  // Into the standard frame the geometry assumes, per the orientation setting.
  String _normalise(String facelets) => CubeOrientation.normaliseFacelets(
        facelets,
        top: Settings().getCubeTopColour(),
        front: Settings().getCubeFrontColour(),
      );

  void _onCubeState(CubeState state) {
    if (!mounted || !isReady || _awaitingResync) return;
    _lastReading = state.facelets;
    final norm = _normalise(state.facelets);
    final split = _cubeRun?.onState(norm);
    if (split != null) {
      _onCubeComplete(split);
      return;
    }
    // The controller just took this as the case's start; keep the raw reading
    // with it, so the orientation check still compares start against end.
    if (_cubeRun?.phase == CubePhase.recognition) _caseRawStart = state.facelets;
    _scheduleFeedback(state.facelets, norm);
  }

  // Diagnose only once the turning stops. Many algs pass *through* another
  // case's finished state on the way — DG's alg is a prefix of DB's — so a
  // match seen mid-execution means nothing, and acting on it would abandon a
  // case the user is executing correctly. Every move restarts the wait.
  void _scheduleFeedback(String rawFacelets, String normFacelets) {
    _cancelQuietTimers();
    _baselineTimer = async.Timer(_BASELINE_QUIET_PERIOD, () {
      if (!mounted || !isReady) return;
      _rememberRest(normFacelets);
    });
    _feedbackTimer = async.Timer(_FEEDBACK_QUIET_PERIOD, () {
      if (!mounted || !isReady) return;
      _updateFeedback(rawFacelets, normFacelets);
    });
  }

  void _cancelQuietTimers() {
    _feedbackTimer?.cancel();
    _baselineTimer?.cancel();
  }

  // The cube stopped somewhere the case can't complete from: remember it, so
  // finishing — or redoing — the shown pair from here still completes.
  void _rememberRest(String normFacelets) {
    final shown = alg?.name;
    if (shown == null || _cubeRun!.phase != CubePhase.execution) return;
    _cubeRun!.addBaseline(shown, normFacelets);
  }

  // Hint whether a non-completing state means a different case (wrong pair) or
  // the right case in the wrong orientation. Orientation is checked only until
  // the first correct completion, and takes priority over the wrong-pair guess.
  // Hints are sticky (kept until the case completes or a new one starts).
  void _updateFeedback(String rawFacelets, String normFacelets) {
    final shown = alg?.name;
    final baselines = _cubeRun?.baselines ?? const <String>[];
    if (shown == null || baselines.isEmpty) return;

    if (!_orientationConfirmed && _caseRawStart != null) {
      final o = detectExecutedOrientation(
        rawStart: _caseRawStart!,
        rawEnd: rawFacelets,
        pair: shown,
        algType: _cubeAlgType!,
      );
      final current =
          (Settings().getCubeTopColour(), Settings().getCubeFrontColour());
      if (o != null && o != current) {
        _setFeedback(_CubeFeedback.orientation(shown, o.$1, o.$2));
        return;
      }
    }

    final wrong = ThreeStyleGeometry.executedOtherPair(
        normFacelets, baselines, _cubeAlgType!, _pairPool,
        shown: shown);
    if (wrong != null) {
      _onCubeError(shown, AlgMistakeKind.wrongCase, executed: wrong);
    }
  }

  // A mistake ends the case: log it, put it back in the pool and move straight
  // on (red flash), baselining the next case on wherever the cube now is. The
  // message carries over so it can still be read once the next case is up.
  void _onCubeError(String shown, AlgMistakeKind kind, {String? executed}) {
    // A raw reading is stored as-is: it is what the cube reported, just without
    // slices recovered. Marking it in the string would leak into the DB and the
    // summary; surfacing the distinction is a UI decision, not a storage one.
    //
    // A wrong-case detection IS a completed execution — it fires on the other
    // pair's full expected state, whose centres are provably home (Δ_pair
    // never moves them) — so the solve-path physics apply and wides are
    // recoverable. Requeue/skip carry no such guarantee.
    //
    // Reconstructed off the UI thread (see describeAsync); the mistake row is
    // patched and persisted when the replay lands — the summary reads it later.
    final caseMoves = List<CubeMove>.of(_caseMoves);
    final row =
        AlgMistake(mistakes.length + 1, Alg(shown), kind, executed: executed);
    mistakes.add(row);
    _reconstructAfterFrame(caseMoves,
        completed: kind == AlgMistakeKind.wrongCase, then: (replay) {
      _traceCase('$shown!${kind.name}', replay?.notation, moves: caseMoves);
      _patchMistake(row, replay);
    });
    // Skip drops the case from the rest of the run; every other error puts it
    // back in the pool to be retried later.
    final skipping = kind == AlgMistakeKind.skipped;
    if (skipping) widget.algProvider.skip(shown);
    _advanceCubeCase(_currentFacelets,
        requeueAfter: skipping ? null : shown,
        keepFeedback:
            executed == null ? null : _CubeFeedback.wrongCase(executed));
    _flashAdvance(error: true);
    _blockRequeueBriefly();
  }

  // After the frame that shows the next case, never in it: the isolate spawn
  // costs the UI thread milliseconds, and the replay only has to beat the summary.
  void _reconstructAfterFrame(List<CubeMove> moves,
      {required bool completed, required void Function(ReplayMoves?) then}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MoveReconstruction.describeAsync(moves,
              cube: SmartCubeManager().cube, completed: completed)
          .then(then);
    });
  }

  // Fill in the slip's moves and write it to the errors history.
  void _patchMistake(AlgMistake row, ReplayMoves? replay) {
    if (replay != null) {
      _replaceRow(mistakes, _summaryMistakes, row,
          AlgMistake(row.index, row.alg, row.kind,
              executed: row.executed,
              moves: replay.notation,
              movesReconstructed: replay.reconstructed));
    }
    if (widget.algType != AlgType.Custom) {
      _persistMistake(row.alg.name, row.kind, row.executed, replay?.notation);
    }
    if (mounted) setState(() {});
  }

  // Swap a reconstructed row into the live run and into the summary if one is
  // open on it. Matched by identity, so a restarted run simply finds neither.
  void _replaceRow<T>(
      List<T> live, List<T>? summary, T row, T patched) {
    final i = live.indexOf(row);
    if (i >= 0) live[i] = patched;
    final j = summary?.indexOf(row) ?? -1;
    if (j >= 0) {
      summary![j] = patched;
      _summaryRevision.value++;
    }
  }

  // Errors are worth keeping whatever the run's timing settings — unlike a time,
  // a wrong pair is a wrong pair. One row per case per run: a repeat slip on a
  // case only refines the row, upward only — a named wrong pair beats a bare
  // requeue or skip, and a terminal skip beats a requeue.
  static const _mistakeRank = {
    AlgMistakeKind.recovered: 0,
    AlgMistakeKind.requeued: 1,
    AlgMistakeKind.skipped: 2,
    AlgMistakeKind.wrongCase: 3,
  };

  void _persistMistake(
      String pair, AlgMistakeKind kind, String? executed, String? moves) async {
    final db = DatabaseManager();
    if (!_mistakeRows.containsKey(pair)) {
      final id = await db.insertMistake(widget.algType, pair, kind,
          executed: executed, moves: moves);
      if (id != null) {
        _mistakeRows[pair] = id;
        _mistakeKinds[pair] = kind;
      }
      return;
    }
    if (_mistakeRank[kind]! > _mistakeRank[_mistakeKinds[pair]]!) {
      _mistakeKinds[pair] = kind;
      await db.updateMistake(_mistakeRows[pair]!, kind,
          executed: executed, moves: moves);
    }
  }

  void _setFeedback(_CubeFeedback fb) {
    if (fb != _feedback) setState(() => _feedback = fb);
  }

  // Best-effort capture of what the cube reported for a finished case, so a
  // strange live reconstruction can be replayed offline (cube_traces/). Takes
  // the moves explicitly: by the time the async replay lands, _caseMoves
  // already belongs to the next case.
  void _traceCase(String label, String? result,
      {required List<CubeMove> moves}) {
    SolveTrace().log(label, moves,
        top: Settings().getCubeTopColour().name,
        front: Settings().getCubeFrontColour().name,
        result: result);
  }

  void _onCubeMove(CubeMove move) {
    if (!mounted || !isReady || _awaitingResync) return;
    // Still turning: whatever the last state looked like, it wasn't the end.
    _cancelQuietTimers();
    if (_caseMoves.length < _MAX_STORED_MOVES) _caseMoves.add(move);
    // First move of a case ends recognition; refresh the phase indicator.
    final started = _cubeRun?.onMove() != null;
    if (started) _baselineOnLastReading();
    // Turning again means the carried-over error message has served its purpose.
    if (_carriedFeedback) {
      _carriedFeedback = false;
      setState(() => _feedback = null);
    } else if (started) {
      setState(() {});
    }
  }

  // A case starts from where the cube was when it was turned, not from what we
  // predicted when it came up: a move arrives before its own state, so the last
  // reading is the cube one turn ago. Drift or a stray turn is absorbed here.
  void _baselineOnLastReading() {
    final shown = alg?.name;
    final reading = _lastReading;
    if (shown == null || reading == null) return;
    _cubeRun!.rebaseline(shown, _normalise(reading));
    _caseRawStart = reading;
  }

  // Arm from the cube's current physical state (no forced solve) once the
  // get-ready countdown finishes.
  void _armCubeRun() {
    setState(() {
      isReady = true;
      isPressed = false;
      timerStartTime = DateTime.now();
      times.clear();
      mistakes.clear();
      _mistakeRows.clear();
      _mistakeKinds.clear();
      nextAlgs.clear();
      for (int i = 0; i < widget.algsShownInAdvance; ++i) {
        Alg? nextAlg = _fetchNextAlg();
        if (nextAlg != null) {
          nextAlgs.add(nextAlg);
        }
      }
      _orientationConfirmed = false;
      _startCubeCase(_currentFacelets);
    });
    // Once per run, not per case: the pull re-anchors the cube's own tracking,
    // and every case is baselined on a fresh reading anyway.
    if (alg != null) _verifyBaseline(alg!.name);
  }

  // Show the next case and baseline its completion check on [fromFacelets]
  // (solved for the first case, the prior case's end state afterward). When
  // [requeueAfter] is set, that case is re-inserted only *after* the next one is
  // drawn, so a requeued case never comes straight back — unless it was the last
  // remaining case, in which case there's nothing else and it returns now.
  void _startCubeCase(String fromFacelets,
      {String? requeueAfter, _CubeFeedback? keepFeedback}) {
    _cancelQuietTimers();
    _feedback = keepFeedback;
    _carriedFeedback = keepFeedback != null;
    _caseSpoiled = false;
    _caseMoves.clear();
    _caseRawStart = _rawFacelets;
    // Seeded, not left over from the last case: the first case of a run has no
    // reading yet, and the cube's own state is the freshest there is.
    _lastReading = _rawFacelets;
    Alg? drawn = _fetchNextAlg();
    if (requeueAfter != null) {
      widget.algProvider.requeue(requeueAfter);
      drawn ??= _fetchNextAlg();
    }
    if (drawn != null) {
      nextAlgs.insert(0, drawn);
    }
    alg = nextAlgs.isEmpty ? null : nextAlgs.removeLast();
    if (alg == null) return;
    _cubeRun!.startCase(alg!.name, fromFacelets);
    stopwatch
      ..reset()
      ..start();
  }

  // Trust the cube over our own bookkeeping: pull its real state as the run
  // opens, so drift we failed to notice costs one baseline instead of the whole
  // session. Silent — the user has nothing to fix.
  void _verifyBaseline(String pair) async {
    final cube = SmartCubeManager().cube;
    if (cube == null) return;
    final state = await cube.requestState();
    if (!mounted || alg?.name != pair) return;
    // Left alone only if the case hasn't started moving; mid-execution the
    // baseline is what the split is measured against.
    if (_cubeRun!.phase != CubePhase.recognition) return;
    final norm = _normalise(state.facelets);
    if (norm == _cubeRun!.caseStartFacelets) return;
    _cubeRun!.rebaseline(pair, norm);
    _caseRawStart = state.facelets;
  }

  void _onCubeComplete(CaseSplit split) {
    final finished = alg;
    if (finished == null) return;
    final spoiled = _caseSpoiled; // starting the next case clears the flag
    // Finished from stray moves still on the cube. The case is done and the time
    // stands — realising it and executing the alg is what the case cost you — but
    // it also goes in the errors, so the botch is on the record. A resync moved
    // the baseline itself, so it stays excused instead.
    final recovered = split.recovered && !spoiled;
    stopwatch.stop();
    final caseMoves = List<CubeMove>.of(_caseMoves);
    setState(() {
      _orientationConfirmed = true; // a clean solve proves the orientation
      _feedback = null;
      if (!spoiled) {
        _recordSolve(finished, split.total.inMilliseconds,
            recognitionMs: split.recognition.inMilliseconds);
        if (recovered) {
          mistakes.add(AlgMistake(
              mistakes.length + 1, finished, AlgMistakeKind.recovered));
        }
      }
    });
    // Session-only: lets the summary show what a solve's turns looked like
    // (was the detection right, were there reverted wrong moves), same as the
    // error rows. Never written to the DB. Reconstructed off the UI thread
    // (see describeAsync) and patched into the recorded row when it lands.
    if (spoiled) {
      _traceCase(finished.name, null, moves: caseMoves);
    } else {
      final row = times.last;
      // The recovered case's error row shares this one reconstruction. It can't
      // claim `completed`: the stray moves it recovered from may leave the drift
      // open, unlike a clean solve's guaranteed home centres.
      final slip = recovered ? mistakes.last : null;
      _reconstructAfterFrame(caseMoves, completed: !recovered, then: (replay) {
        _traceCase(recovered ? '${finished.name}!recovered' : finished.name,
            replay?.notation,
            moves: caseMoves);
        if (slip != null) _patchMistake(slip, replay);
        if (replay == null) return;
        _replaceRow(
            times,
            _summaryTimes,
            row,
            AlgTime(row.index, row.timeMs, row.alg,
                timestamp: row.timestamp,
                recognitionMs: row.recognitionMs,
                moves: replay.notation,
                movesReconstructed: replay.reconstructed));
        if (mounted) setState(() {});
      });
    }
    // A resync cost the case its honest time: no mistake, but no time either —
    // so back in the pool rather than dropped from the run. Review mode also
    // requeues a clean solve that stayed over target.
    final overTarget = !spoiled &&
        _reviewActive &&
        !isUnderTargetTime(split.total.inMilliseconds, _targetTime);
    _advanceCubeCase(_cubeRun!.expectedFacelets ?? _currentFacelets,
        requeueAfter: spoiled || overTarget ? finished.name : null);
    _flashAdvance();
    _blockRequeueBriefly();
  }

  // Quick, faint blip on auto-advance: green validates a completion, red an
  // error (held a little longer, since it's the bad news).
  void _flashAdvance({bool error = false}) {
    _advanceFlashTimer?.cancel();
    setState(() {
      _advanceFlash = true;
      _flashError = error;
    });
    _advanceFlashTimer =
        async.Timer(Duration(milliseconds: error ? 180 : 70), () {
      if (mounted) setState(() => _advanceFlash = false);
    });
  }

  void _blockRequeueBriefly() {
    _requeueDebounce?.cancel();
    setState(() => _requeueBlocked = true);
    _requeueDebounce = async.Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _requeueBlocked = false);
    });
  }

  // The manual escape hatch: the case was botched into a state the cube can't
  // name, so the user says so. Counts as a mistake and goes back in the pool.
  void _requeueCubeCase() {
    if (!isReady || alg == null || _requeueBlocked) return;
    _onCubeError(alg!.name, AlgMistakeKind.requeued);
  }

  // Give up on the case: log it as a mistake and move on without putting it
  // back, so a set can end without a deliberate wrong solve and time race won't
  // show it again this session.
  void _skipCubeCase() {
    if (!isReady || alg == null || _requeueBlocked) return;
    _onCubeError(alg!.name, AlgMistakeKind.skipped);
  }

  // A settings fix, not a mistake: the case is requeued but nothing is logged.
  void _applyDetectedOrientation(CubeColour top, CubeColour front) {
    Settings().setCubeOrientation(top, front);
    _advanceCubeCase(_currentFacelets, requeueAfter: alg?.name);
  }

  void _advanceCubeCase(String fromFacelets,
      {String? requeueAfter, _CubeFeedback? keepFeedback}) {
    setState(() {
      stopwatch
        ..stop()
        ..reset();
      _startCubeCase(fromFacelets,
          requeueAfter: requeueAfter, keepFeedback: keepFeedback);
    });
    // Sets/slowest end when the pool is exhausted; time race ends on the timer.
    if (alg == null && widget.practiceType.isSetBased) {
      _finishCubeSession();
    }
  }

  // Show the summary, registering its lists so in-flight replays can patch them.
  Future<Object?> _pushSummary(
      List<AlgTime> algTimes, int totalTimeMs, List<AlgMistake> algMistakes) {
    _summaryTimes = algTimes;
    _summaryMistakes = algMistakes;
    return Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => _buildSummary(algTimes, totalTimeMs,
                algMistakes: algMistakes))).whenComplete(() {
      _summaryTimes = null;
      _summaryMistakes = null;
    });
  }

  void _finishCubeSession() async {
    List<AlgTime> timesCopy = List.from(times);
    List<AlgMistake> mistakesCopy = List.from(mistakes);
    int totalTimeMs = _elapsedSessionMs();
    setState(() {
      times.clear();
      mistakes.clear();
      nextAlgs.clear();
      timerStartTime = null;
    });
    await _showSummaryAndReset(timesCopy, totalTimeMs, mistakesCopy);
  }

  // Shared summary navigation + repeat handling for cube-driven sessions
  // (mirrors the press/release flows, unified for sets and time race).
  Future<void> _showSummaryAndReset(List<AlgTime> timesCopy, int totalTimeMs,
      List<AlgMistake> mistakesCopy) async {
    final result = await _pushSummary(timesCopy, totalTimeMs, mistakesCopy);
    if (!mounted) return;
    setState(() {
      isReady = false;
    });
    if (result == "repeat_all" || result == "again") {
      widget.algProvider.reset(skippedAlgs: skippedAlgs);
    } else if (result == "repeat_target_time") {
      for (AlgTime algTime in timesCopy) {
        if (isUnderTargetTime(algTime.timeMs, _targetTime)) {
          skippedAlgs.add(algTime.alg.name);
        }
      }
      widget.algProvider.reset(skippedAlgs: skippedAlgs);
    } else if (context.mounted) {
      Navigator.pop(context);
    }
  }

  void _onConnectionChanged() {
    if (!mounted) return;
    final c = SmartCubeManager().connection.value;
    if (c == CubeConnection.disconnected) {
      // The cube drives this screen; without it, drop back to the menu.
      Navigator.pop(context);
      return;
    }
    // A dropped link is usually the cube napping — hold the run and wait for the
    // manager to bring it back rather than throwing the session away.
    final reconnecting =
        c == CubeConnection.lost || c == CubeConnection.reconnecting;
    if (reconnecting) {
      _awaitingResync = true;
      _cancelQuietTimers();
    }
    if (reconnecting != _reconnecting) setState(() => _reconnecting = reconnecting);
  }

  // Tracking was re-anchored on the cube's real state: moves happened that we
  // never saw, so the current case's baseline is meaningless. Re-baseline onto
  // where the cube actually is and let the user execute the shown pair from
  // there — and don't record the case, since its time is no longer honest.
  void _onCubeResync(CubeState state) {
    if (!mounted) return;
    _awaitingResync = false;
    if (!isReady) return;
    final shown = alg?.name;
    if (shown == null) return;
    final norm = _normalise(state.facelets);
    // The anchor can land just after the same state completed a case, leaving the
    // *next* one standing here untouched: nothing was missed, so don't spoil it.
    if (_cubeRun!.phase == CubePhase.recognition &&
        norm == _cubeRun!.caseStartFacelets) {
      return;
    }
    _cubeRun!.rebaseline(shown, norm);
    _caseRawStart = state.facelets;
    _caseSpoiled = true;
    // Moves were missed, so what we collected no longer describes the attempt.
    _caseMoves.clear();
    _cancelQuietTimers();
    _setFeedback(_CubeFeedback.resynced());
  }

  void _onTimeRaceEnded() async {
    List<AlgTime> timesCopy = List.from(times);
    List<AlgMistake> mistakesCopy = List.from(mistakes);
    int totalTimeMs = _elapsedSessionMs();
    setState(() {
      isPressed = false;
      stopwatch.stop();
      stopwatch.reset();
      times.clear();
      mistakes.clear();
      nextAlgs.clear();
      timerStartTime = null;
    });

    final result = await _pushSummary(timesCopy, totalTimeMs, mistakesCopy);

    setState(() {
      isReady = false;
    });

    if (result == "again") {
      widget.algProvider.reset(skippedAlgs: skippedAlgs);
    } else if (mounted && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();

    skippedAlgs = List.of(widget.skippedAlgs);

    final mgr = SmartCubeManager();
    _cubeAlgType = _resolveCubeAlgType(mgr);
    _cubeMode = _cubeAlgType != null;
    if (_cubeMode) {
      _cubeRun = CubeRunController(_cubeAlgType!);
      _pairPool = enumerateAlgs(_cubeAlgType!);
      // The manager's streams, not the cube's: a reconnect swaps the SmartCube
      // underneath and these keep flowing.
      _stateSub = mgr.states.listen(_onCubeState);
      _moveSub = mgr.moves.listen(_onCubeMove);
      _resyncSub = mgr.resyncs.listen(_onCubeResync);
      mgr.connection.addListener(_onConnectionChanged);
    } else if (mgr.isConnected) {
      // Cube connected but this run isn't cube-drivable: an unrecognized
      // letter-pair scheme is the only way left to get here.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.smartCubeSchemeUnrecognized),
          duration: const Duration(seconds: 5),
        ));
      });
    }

    refreshTimer = async.Timer.periodic(
        Duration(milliseconds: 50),
        (async.Timer t) => setState(() {
              if (widget.practiceType == PracticeType.timeRace) {
                if (getTimeRaceProgression() >= 1 && timerStartTime != null) {
                  _onTimeRaceEnded();
                }
              }
            }));
    ServicesBinding.instance.keyboard.addHandler(_onKey);
  }

  @override
  void dispose() {
    super.dispose();
    refreshTimer.cancel();
    _advanceFlashTimer?.cancel();
    _requeueDebounce?.cancel();
    _cancelQuietTimers();
    _stateSub?.cancel();
    _moveSub?.cancel();
    _resyncSub?.cancel();
    _summaryRevision.dispose();
    SmartCubeManager().connection.removeListener(_onConnectionChanged);
    ServicesBinding.instance.keyboard.removeHandler(_onKey);
  }

  bool _onKey(KeyEvent event) {
    if (_cubeMode || LogicalKeyboardKey.space != event.logicalKey) {
      return false;
    }
    if (event is KeyDownEvent) {
      // Key-down while still "pressed" means the key-up was dropped; release
      // first so the timer can't get stuck. (Repeats are KeyRepeatEvent.)
      if (isPressed) {
        _onTapUp();
      } else {
        _onTapDown();
      }
    } else if (event is KeyUpEvent) {
      _onTapUp();
    }
    return false;
  }

  // Wall-clock time from countdown finish to session end (0 if not started).
  int _elapsedSessionMs() {
    if (timerStartTime == null) {
      return 0;
    }
    return DateTime.now().difference(timerStartTime!).inMilliseconds;
  }

  double getTimeRaceProgression() {
    if (timerStartTime == null) {
      return 0;
    }
    Duration duration = DateTime.now().difference(timerStartTime!);
    int ms = duration.inMilliseconds;
    double progression = 1;
    if (widget.raceTime > 0) {
      progression = ms / (widget.raceTime * 60 * 1000);
    }
    return progression;
  }

  String _title(BuildContext context) =>
      sessionTitle(context, widget.algType, widget.practiceType);

  // Get-ready countdown before a cube-driven run arms. Arms from the cube's
  // current state, so no forced solve between runs.
  Widget _buildCubeCountdown(ThemeData theme, AppPalette p) {
    return Center(
      child: Countdown(
        seconds: 3,
        build: (BuildContext context, double time) => Text(
          time.ceil() > 0 ? time.ceil().toString() : "",
          style: theme.textTheme.displayLarge?.copyWith(color: p.accent),
        ),
        interval: Duration(milliseconds: 100),
        onFinished: _armCubeRun,
      ),
    );
  }

  // In-run panel: the cube drives timing/advance; taps are inert and a "Redo
  // later" button plus wrong-case/orientation hints are the only manual controls.
  Widget _buildCubeRun(
      ThemeData theme, AppPalette p, double progress, String timerText) {
    final l10n = AppLocalizations.of(context)!;
    final phase = _cubeRun?.phase ?? CubePhase.recognition;
    final phaseLabel = phase == CubePhase.execution
        ? l10n.smartCubeExecution
        : l10n.smartCubeRecognition;
    final Widget run = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: p.panelBorder,
              color: p.accent,
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var nextAlg in nextAlgs)
                RichText(
                    text: algTextSpan(
                        nextAlg.name,
                        theme.textTheme.displaySmall!
                            .copyWith(color: p.textFaint, letterSpacing: 2))),
              const SizedBox(height: 8),
              RichText(
                text: algTextSpan(alg != null ? alg!.name : "--",
                    theme.textTheme.displayLarge!),
              ),
              const SizedBox(height: 12),
              Text(
                phaseLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                    color: phase == CubePhase.execution ? p.accent : p.textFaint,
                    letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                timerText,
                style: theme.textTheme.displayMedium?.copyWith(color: p.pop),
              ),
              _buildCubeFeedback(l10n, p),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _requeueBlocked || _reconnecting
                      ? null
                      : _requeueCubeCase,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.smartCubeRequeue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _requeueBlocked || _reconnecting ? null : _skipCubeCase,
                  icon: const Icon(Icons.skip_next),
                  label: Text(l10n.smartCubeSkip),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return Stack(
      children: [
        run,
        if (_advanceFlash)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                  color: _flashError
                      ? p.bad.withValues(alpha: 0.16)
                      : p.good.withValues(alpha: 0.09)),
            ),
          ),
        if (_reconnecting) Positioned.fill(child: _reconnectingOverlay(p)),
      ],
    );
  }

  // The cube nodded off (or wandered out of range). Hold the run here — turning
  // a face wakes it and the manager reconnects, then the case re-baselines.
  Widget _reconnectingOverlay(AppPalette p) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: p.surfaceOpaque.withValues(alpha: 0.88),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: p.accent),
          const SizedBox(height: 20),
          Text(l10n.smartCubeReconnecting,
              style: TextStyle(fontSize: 20, color: p.textPrimary)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(l10n.smartCubeReconnectingHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: p.textMuted)),
          ),
        ],
      ),
    );
  }

  Widget _buildCubeFeedback(AppLocalizations l10n, AppPalette p) {
    final fb = _feedback;
    if (fb == null) return const SizedBox.shrink();
    final textStyle = TextStyle(
        color: p.bad, fontSize: 22, fontWeight: FontWeight.w400, height: 1.15);
    if (fb.isOrientation) {
      final top = cubeColourName(l10n, fb.top!);
      final front = cubeColourName(l10n, fb.front!);
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
        child: Column(
          children: [
            Text(
              l10n.smartCubeWrongOrientation(fb.pair, top, front),
              textAlign: TextAlign.center,
              style: textStyle,
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => _applyDetectedOrientation(fb.top!, fb.front!),
              icon: const Icon(Icons.screen_rotation_alt, size: 18),
              label: Text(l10n.smartCubeSwitchOrientation(top, front)),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      child: Text(
        fb.isResynced ? l10n.smartCubeResynced : l10n.smartCubeWrongCase(fb.pair),
        textAlign: TextAlign.center,
        style: textStyle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    var timerText = timeToString(stopwatch.elapsedMilliseconds);
    final progress = widget.practiceType.isSetBased
        ? widget.algProvider
            .getProgression(preFetchedAlgsCount: nextAlgs.length)
        : getTimeRaceProgression();

    final Widget content = _cubeMode
        ? (isReady
            ? _buildCubeRun(theme, p, progress, timerText)
            : _buildCubeCountdown(theme, p))
        : isReady
        ? Stack(
            children: [
              Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _onTapDown(),
            onPointerUp: (_) => _onTapUp(),
            child: Stack(
              children: [
                // Subtle press feedback flash.
                if (isPressed)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(color: p.pop.withValues(alpha: 0.10)),
                    ),
                  ),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: p.panelBorder,
                          color: p.accent,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var nextAlg in nextAlgs)
                            RichText(
                                text: algTextSpan(
                                    nextAlg.name,
                                    theme.textTheme.displaySmall!.copyWith(
                                        color: p.textFaint, letterSpacing: 2))),
                          const SizedBox(height: 8),
                          RichText(
                            text: algTextSpan(alg != null ? alg!.name : "--",
                                theme.textTheme.displayLarge!),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            timerText,
                            style: theme.textTheme.displayMedium
                                ?.copyWith(color: p.pop),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
              // Review mode's give-up control. Deliberately small and tucked in
              // a corner: the whole screen is the hold-to-time surface, and a
              // stray press must not skip a case. Sits above the Listener in
              // the stack, so its taps never reach the timer.
              if (_reviewActive)
                Positioned(
                  right: 14,
                  bottom: 20,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: isPressed ? null : _skipPressCase,
                    icon: const Icon(Icons.skip_next, size: 16),
                    label: Text(AppLocalizations.of(context)!.smartCubeSkip,
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
            ],
          )
        : Center(
            child: Countdown(
              seconds: 3,
              build: (BuildContext context, double time) => Text(
                time.ceil() > 0 ? time.ceil().toString() : "",
                style: theme.textTheme.displayLarge?.copyWith(color: p.accent),
              ),
              interval: Duration(milliseconds: 100),
              onFinished: () {
                setState(() {
                  isReady = true;
                  isPressed = false;
                  timerStartTime = DateTime.now();
                  nextAlgs.clear();
                  for (int i = 0; i < widget.algsShownInAdvance; ++i) {
                    Alg? nextAlg = _fetchNextAlg();
                    if (nextAlg != null) {
                      nextAlgs.add(nextAlg);
                    }
                  }
                  alg = _fetchNextAlg();
                  if (alg == null) {
                    assert(nextAlgs.isNotEmpty);
                    alg = nextAlgs.removeLast();
                  }

                  stopwatch.start();
                });
              },
            ),
          );

    final showDot = _isRecordingRun && Settings().getShowRecordingDot();
    return AppScaffold(
      title: _title(context),
      titleLeading: showDot ? const RecordingDot() : null,
      body: content,
    );
  }
}

enum _FeedbackKind { wrongCase, orientation, resynced }

class _CubeFeedback {
  final _FeedbackKind kind;
  final String pair;
  final CubeColour? top;
  final CubeColour? front;

  const _CubeFeedback.wrongCase(this.pair)
      : kind = _FeedbackKind.wrongCase,
        top = null,
        front = null;
  const _CubeFeedback.orientation(this.pair, this.top, this.front)
      : kind = _FeedbackKind.orientation;
  const _CubeFeedback.resynced()
      : kind = _FeedbackKind.resynced,
        pair = "",
        top = null,
        front = null;

  bool get isOrientation => kind == _FeedbackKind.orientation;
  bool get isResynced => kind == _FeedbackKind.resynced;

  @override
  bool operator ==(Object o) =>
      o is _CubeFeedback &&
      o.kind == kind &&
      o.pair == pair &&
      o.top == top &&
      o.front == front;

  @override
  int get hashCode => Object.hash(kind, pair, top, front);
}
