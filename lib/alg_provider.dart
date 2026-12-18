import 'dart:math';

import 'package:three_style_trainer/settings.dart';

import 'alg_structs.dart';
import 'audio_edge_scheme.dart';

const bool USE_EDGE_AUDIO_SYLLABLES = false;

abstract class AlgProvider {
  Alg? getNextAlg();

  void reset({List<String> skippedAlgs = const []});

  double getProgression({int preFetchedAlgsCount = 0});

  /// Put an already-served alg back into the pool to reappear later in the run.
  void requeue(String algName);

  /// Drop an already-served alg from the rest of this run so it won't reappear.
  /// For without-replacement providers the alg is already out of the pool once
  /// served, so this is a no-op; with-replacement selectors must exclude it.
  void skip(String algName);

  /// Total algs this provider would serve (ignoring skipped algs).
  int get totalAlgs;
}

double _getProgression(int originalLength, int currentLength) {
  return originalLength == 0 ? 1 : 1 - (currentLength + 1) / originalLength;
}

List<String> getAlgSets(AlgType algType) {
  if (algType == AlgType.Edge) {
    if (USE_EDGE_AUDIO_SYLLABLES) {
      return AudioEdgeScheme.consonants;
    } else {
      return Settings().getEdgesScheme();
    }
  } else if (algType == AlgType.Corner ||
      algType == AlgType.TwoTwist ||
      algType == AlgType.Parity) {
    return Settings().getCornersScheme();
  } else if (algType == AlgType.TwoFlip) {
    return LetterPairScheme.Flips;
  } else {
    throw UnimplementedError();
  }
}

// Corner-twist orientation of a SpeFFz sticker index, or null if the sticker is
// a U/D facelet (indices 0-3, 20-23) — those are the solved orientation and are
// never twist targets. Each side face is lettered clockwise in SpeFFz, so the
// two twist directions alternate by index parity: odd = +1, even = +2 (mod 3).
int? cornerTwistOrientation(int index) {
  if (index < 4 || index > 19) return null;
  return index.isOdd ? 1 : 2;
}

// A legit 2-twist twists two different corners in opposite directions, i.e. the
// two orientations sum to 0 mod 3 (one +1, one +2). Same-direction pairs are
// physically impossible with only two corners moved and are excluded.
bool _isValidTwoTwistPair(int i, int j) {
  final oi = cornerTwistOrientation(i);
  final oj = cornerTwistOrientation(j);
  return oi != null && oj != null && (oi + oj) % 3 == 0;
}

class LetterPairScheme {
  static const Flips = [
    'UF',
    'UL',
    'UB',
    'UR',
    'FL',
    'FR',
    'BL',
    'BR',
    'DF',
    'DL',
    'DB',
    'DR',
  ];
}

class CollidingIndices {
  // indices to different stickers of same pieces

  static const List<List<int>> cornerSpeffz = [
    [0, 4, 17],
    [1, 13, 16],
    [2, 9, 12],
    [3, 5, 8],
    [20, 6, 11],
    [21, 10, 15],
    [22, 14, 19],
    [23, 7, 18],
  ];

  static const List<List<int>> edgeSpeffz = [
    [0, 16],
    [1, 12],
    [2, 8],
    [3, 4],
    [5, 11],
    [6, 23],
    [7, 17],
    [9, 15],
    [13, 19],
    [10, 20],
    [18, 22],
    [14, 21],
  ];

}

List<int> _getCollidingIndices(AlgType algType, int index) {
  List<List<int>> collidingIndicesList = [];
  if (algType == AlgType.Corner || algType == AlgType.TwoTwist) {
    collidingIndicesList = CollidingIndices.cornerSpeffz;
  } else if (algType == AlgType.Edge) {
    if (USE_EDGE_AUDIO_SYLLABLES) {
      collidingIndicesList = AudioEdgeScheme.collisionGroups;
    } else {
      collidingIndicesList = CollidingIndices.edgeSpeffz;
    }
  }

  for (List<int> collidingIndices in collidingIndicesList) {
    for (int collidingIndex in collidingIndices) {
      if (collidingIndex == index) {
        return collidingIndices;
      }
    }
  }
  return [];
}

List<int> getCornerBufferIndices(CornerBuffer buffer) {
  switch (buffer) {
    case CornerBuffer.UFR:
      return [2, 9, 12];
    case CornerBuffer.UFL:
      return [3, 5, 8];
    case CornerBuffer.UBR:
      return [1, 13, 16];
    case CornerBuffer.UBL:
      return [0, 4, 17];
    case CornerBuffer.DFR:
      return [10, 15, 21];
    case CornerBuffer.DFL:
      return [6, 11, 20];
  }
}

List<int> getEdgeBufferIndices(EdgeBuffer buffer) {
  if (USE_EDGE_AUDIO_SYLLABLES) {
    return AudioEdgeScheme.bufferIndices;
  }

  switch (buffer) {
    case EdgeBuffer.UF:
      return [2, 8];
    case EdgeBuffer.UB:
      return [0, 16];
    case EdgeBuffer.UR:
      return [1, 12];
    case EdgeBuffer.UL:
      return [3, 4];
    case EdgeBuffer.FR:
      return [9, 15];
    case EdgeBuffer.FL:
      return [11, 5];
    case EdgeBuffer.DF:
      return [20, 10];
    case EdgeBuffer.DB:
      return [22, 18];
    case EdgeBuffer.DR:
      return [21, 14];
    case EdgeBuffer.DL:
      return [23, 6];
  }
}

List<int> getBufferIndices(AlgType algType) {
  List<int> bufferIndices = [];
  if (algType == AlgType.Corner ||
      algType == AlgType.TwoTwist ||
      algType == AlgType.Parity) {
    bufferIndices = getCornerBufferIndices(Settings().getCornerBuffer());
  } else if (algType == AlgType.Edge) {
    bufferIndices = getEdgeBufferIndices(Settings().getEdgeBuffer());
  }
  return bufferIndices;
}

// Full set of valid case names for a type, applying buffers, colliding
// stickers, and two-twist validity. Shared by the practice providers and the
// time-race selector so both draw from the exact same pool.
List<String> enumerateAlgs(
  AlgType algType, {
  List<int> setIndices = const [],
  bool invertedAlgs = false,
}) {
  if (algType == AlgType.Parity) {
    return _enumerateParityAlgs(setIndices);
  }
  return _enumerateLetterPairAlgs(algType,
      setIndices: setIndices, invertedAlgs: invertedAlgs);
}

List<String> _enumerateLetterPairAlgs(
  AlgType algType, {
  List<int> setIndices = const [],
  bool invertedAlgs = false,
}) {
  List<String> scheme = getAlgSets(algType);
  List<String>?
      secondLetterScheme; // for custom schemes where the second letter is from a different set than the first
  if (algType == AlgType.Edge && USE_EDGE_AUDIO_SYLLABLES) {
    secondLetterScheme = AudioEdgeScheme.vowels;
    assert(scheme.length == secondLetterScheme.length);
  }

  List<int> bufferIndices = getBufferIndices(algType);
  List<int> actualSetIndices = List.from(setIndices);
  if (actualSetIndices.isEmpty) {
    // empty set means all sets
    for (int i = 0; i < scheme.length; ++i) {
      if (!bufferIndices.contains(i)) {
        actualSetIndices.add(i);
      }
    }
  }

  String separator =
      (algType == AlgType.TwoFlip || algType == AlgType.TwoTwist) ? "-" : "";
  List<String> pairs = [];
  void addPair(int l1Index, int l2Index) {
    String l1 = scheme[l1Index];
    String l2 = secondLetterScheme == null
        ? scheme[l2Index]
        : secondLetterScheme[l2Index];
    pairs.add(l1 + separator + l2);
  }

  for (int setIndex in actualSetIndices) {
    assert(setIndex >= 0 && setIndex < scheme.length);
    List<int> collidingIndices = _getCollidingIndices(algType, setIndex);
    for (int l2Index = 0; l2Index < scheme.length; ++l2Index) {
      if (!collidingIndices.contains(l2Index) &&
          !bufferIndices.contains(setIndex) &&
          !bufferIndices.contains(l2Index) &&
          setIndex != l2Index &&
          (algType != AlgType.TwoTwist ||
              _isValidTwoTwistPair(setIndex, l2Index))) {
        addPair(setIndex, l2Index);
        if (invertedAlgs) {
          addPair(l2Index, setIndex);
        }
      }
    }
  }
  return pairs;
}

List<String> _enumerateParityAlgs(List<int> setIndices) {
  List<String> scheme = getAlgSets(AlgType.Parity);
  List<int> bufferIndices = getBufferIndices(AlgType.Parity);
  List<int> indices = List.from(setIndices);
  if (indices.isEmpty) {
    // empty selection means all non-buffer stickers
    for (int i = 0; i < scheme.length; ++i) {
      if (!bufferIndices.contains(i)) {
        indices.add(i);
      }
    }
  }
  return [
    for (int i in indices)
      if (!bufferIndices.contains(i)) scheme[i],
  ];
}

class LetterPairProvider implements AlgProvider {
  var originalLetterPairs = <Alg>[];
  var letterPairsToExecute = <Alg>[];
  int originalPairsToExecute = 0;

  LetterPairProvider({
    required AlgType algType,
    required List<int> setIndices,
    bool invertedAlgs = false,
    List<String> skippedAlgs = const [],
  }) {
    originalLetterPairs = [
      for (final name in _enumerateLetterPairAlgs(algType,
          setIndices: setIndices, invertedAlgs: invertedAlgs))
        Alg(name),
    ];
    reset(skippedAlgs: skippedAlgs);
  }

  @override
  Alg? getNextAlg() {
    if (letterPairsToExecute.isEmpty) {
      return null;
    }
    var random = Random();
    var index = random.nextInt(letterPairsToExecute.length);
    return letterPairsToExecute.removeAt(index);
  }

  @override
  void reset({List<String> skippedAlgs = const []}) {
    letterPairsToExecute = List.from(originalLetterPairs);
    letterPairsToExecute.removeWhere((alg) => skippedAlgs.contains(alg.name));
    originalPairsToExecute = letterPairsToExecute.length;
  }

  @override
  double getProgression({int preFetchedAlgsCount = 0}) {
    return _getProgression(originalPairsToExecute,
        letterPairsToExecute.length + preFetchedAlgsCount);
  }

  @override
  void requeue(String algName) {
    if (!letterPairsToExecute.any((alg) => alg.name == algName)) {
      letterPairsToExecute.add(Alg(algName));
    }
  }

  @override
  void skip(String algName) {} // already removed when served

  @override
  int get totalAlgs => originalLetterPairs.length;
}

class CustomProvider implements AlgProvider {
  final List<String> letterPairs;
  // The custom set's chosen pieces, for a smart cube to read ambiguous pairs.
  final AlgType? pieceType;
  List<String> letterPairsToExecute = [];
  int originalPairsToExecute = 0;

  CustomProvider(this.letterPairs, {this.pieceType}) {
    reset();
  }

  CustomProvider.fromFileContent(String multiLineContent)
      : letterPairs = multiLineContent.split('\n'),
        pieceType = null {
    letterPairs.removeWhere((e) {
      return e.trim().isEmpty;
    });
    reset();
  }

  @override
  Alg? getNextAlg() {
    if (letterPairsToExecute.isEmpty) {
      return null;
    }
    var random = Random();
    var index = random.nextInt(letterPairsToExecute.length);
    return Alg(letterPairsToExecute.removeAt(index));
  }

  @override
  void reset({List<String> skippedAlgs = const []}) {
    letterPairsToExecute = List.from(letterPairs);
    letterPairsToExecute.removeWhere((alg) => skippedAlgs.contains(alg));
    originalPairsToExecute = letterPairsToExecute.length;
  }

  @override
  double getProgression({int preFetchedAlgsCount = 0}) {
    return _getProgression(originalPairsToExecute,
        letterPairsToExecute.length + preFetchedAlgsCount);
  }

  @override
  void requeue(String algName) {
    if (!letterPairsToExecute.contains(algName)) {
      letterPairsToExecute.add(algName);
    }
  }

  @override
  void skip(String algName) {} // already removed when served

  @override
  int get totalAlgs => letterPairs.length;
}

class CornersAlgProvider extends LetterPairProvider {
  CornersAlgProvider(
      {super.setIndices = const [],
      super.skippedAlgs = const [],
      super.invertedAlgs = false})
      : super(
          algType: AlgType.Corner,
        );
}

class EdgesAlgProvider extends LetterPairProvider {
  EdgesAlgProvider(
      {super.setIndices = const [],
      super.skippedAlgs = const [],
      super.invertedAlgs = false})
      : super(
          algType: AlgType.Edge,
        );
}

class TwoFlipsAlgProvider extends LetterPairProvider {
  TwoFlipsAlgProvider(
      {super.setIndices = const [],
      super.skippedAlgs = const [],
      super.invertedAlgs = false})
      : super(
          algType: AlgType.TwoFlip,
        );
}

class TwoTwistsAlgProvider extends LetterPairProvider {
  TwoTwistsAlgProvider(
      {super.setIndices = const [],
      super.skippedAlgs = const [],
      super.invertedAlgs = false})
      : super(
          algType: AlgType.TwoTwist,
        );
}

// Single-letter drill
class ParityAlgProvider implements AlgProvider {
  var originalAlgs = <Alg>[];
  var algsToExecute = <Alg>[];
  int originalToExecute = 0;

  ParityAlgProvider(
      {List<int> setIndices = const [], List<String> skippedAlgs = const []}) {
    originalAlgs = [
      for (final name in _enumerateParityAlgs(setIndices)) Alg(name),
    ];
    reset(skippedAlgs: skippedAlgs);
  }

  @override
  Alg? getNextAlg() {
    if (algsToExecute.isEmpty) {
      return null;
    }
    var random = Random();
    return algsToExecute.removeAt(random.nextInt(algsToExecute.length));
  }

  @override
  void reset({List<String> skippedAlgs = const []}) {
    algsToExecute = List.from(originalAlgs);
    algsToExecute.removeWhere((alg) => skippedAlgs.contains(alg.name));
    originalToExecute = algsToExecute.length;
  }

  @override
  double getProgression({int preFetchedAlgsCount = 0}) {
    return _getProgression(
        originalToExecute, algsToExecute.length + preFetchedAlgsCount);
  }

  @override
  void requeue(String algName) {
    if (!algsToExecute.any((alg) => alg.name == algName)) {
      algsToExecute.add(Alg(algName));
    }
  }

  @override
  void skip(String algName) {} // already removed when served

  @override
  int get totalAlgs => originalAlgs.length;
}

// class EdgesAlgProvider extends CustomProvider {
//   EdgesAlgProvider() : super.fromFileContent(CustomEdges.TEST);
// }
