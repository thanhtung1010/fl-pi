import 'dart:convert';
import 'dart:typed_data';

import 'pi_qr_constants.dart';

/// Encoded QR code matrix (`modules[row][col] == true` for dark modules).
class PiQrMatrix {
  /// Creates a [PiQrMatrix].
  const PiQrMatrix({
    required this.version,
    required this.size,
    required this.modules,
  });

  /// The version configuration value.
  final int version;

  /// Visual control size variant.
  final int size;

  /// The modules configuration value.
  final List<List<bool>> modules;
}

/// Deterministic ISO/IEC 18004 QR code encoder (Byte mode, Versions 1–10,
/// GF(256) Reed-Solomon ECC, 8-mask optimal selection).
PiQrMatrix encodePiQrMatrix(
  String text, {
  PiQrErrorCorrection errorCorrection = PiQrErrorCorrection.medium,
}) {
  final Uint8List utf8Bytes = Uint8List.fromList(utf8.encode(text));
  final List<PiQrVersionSpec> specs = piQrVersionTable[errorCorrection]!;

  PiQrVersionSpec? chosen;
  for (final PiQrVersionSpec spec in specs) {
    final int charCountBits = spec.version <= 9 ? 8 : 16;
    final int capacityBits = spec.totalDataCodewords * 8;
    final int requiredBits = 4 + charCountBits + utf8Bytes.length * 8;
    if (requiredBits <= capacityBits) {
      chosen = spec;
      break;
    }
  }
  chosen ??= specs.last;

  final int version = chosen.version;
  final int size = version * 4 + 17;
  final int charCountBits = version <= 9 ? 8 : 16;
  final int maxPayloadBytes =
      ((chosen.totalDataCodewords * 8 - 4 - charCountBits) ~/ 8).clamp(
        0,
        utf8Bytes.length,
      );
  final List<int> payload = utf8Bytes.sublist(0, maxPayloadBytes);

  // Build bit stream: Byte mode (0100) + length + payload + terminator + padding.
  final List<int> bits = <int>[];
  void appendBits(int value, int bitCount) {
    for (int i = bitCount - 1; i >= 0; i--) {
      bits.add((value >> i) & 1);
    }
  }

  appendBits(0x4, 4);
  appendBits(payload.length, charCountBits);
  for (final int b in payload) {
    appendBits(b, 8);
  }

  final int capacityBits = chosen.totalDataCodewords * 8;
  final int terminator = (capacityBits - bits.length).clamp(0, 4);
  appendBits(0, terminator);
  while (bits.length % 8 != 0) {
    bits.add(0);
  }

  final List<int> dataCodewords = <int>[];
  for (int i = 0; i < bits.length; i += 8) {
    int byteVal = 0;
    for (int j = 0; j < 8; j++) {
      byteVal = (byteVal << 1) | bits[i + j];
    }
    dataCodewords.add(byteVal);
  }

  bool padToggle = true;
  while (dataCodewords.length < chosen.totalDataCodewords) {
    dataCodewords.add(
      padToggle ? PiQrConstants.padByteEven : PiQrConstants.padByteOdd,
    );
    padToggle = !padToggle;
  }

  // Split into blocks, compute Reed-Solomon EC codewords, and interleave.
  final int numBlocks = chosen.numBlocks;
  final int shortLen = chosen.totalDataCodewords ~/ numBlocks;
  final int numLongBlocks = chosen.totalDataCodewords % numBlocks;
  final int numShortBlocks = numBlocks - numLongBlocks;
  final List<int> generator = _rsGeneratorPoly(chosen.ecCodewordsPerBlock);

  final List<List<int>> dataBlocks = <List<int>>[];
  final List<List<int>> ecBlocks = <List<int>>[];
  int offset = 0;
  for (int b = 0; b < numBlocks; b++) {
    final int blockLen = shortLen + (b >= numShortBlocks ? 1 : 0);
    final List<int> block = dataCodewords.sublist(offset, offset + blockLen);
    offset += blockLen;
    dataBlocks.add(block);
    ecBlocks.add(_rsRemainder(block, generator));
  }

  final List<int> finalCodewords = <int>[];
  final int maxDataBlockLen = shortLen + (numLongBlocks > 0 ? 1 : 0);
  for (int i = 0; i < maxDataBlockLen; i++) {
    for (int b = 0; b < numBlocks; b++) {
      if (i < dataBlocks[b].length) {
        finalCodewords.add(dataBlocks[b][i]);
      }
    }
  }
  for (int i = 0; i < chosen.ecCodewordsPerBlock; i++) {
    for (int b = 0; b < numBlocks; b++) {
      finalCodewords.add(ecBlocks[b][i]);
    }
  }

  // Prepare matrix and reserve function patterns.
  final List<List<bool>> modules = List<List<bool>>.generate(
    size,
    (_) => List<bool>.filled(size, false),
  );
  final List<List<bool>> isFunction = List<List<bool>>.generate(
    size,
    (_) => List<bool>.filled(size, false),
  );

  void setFunction(int r, int c, bool dark) {
    if (r >= 0 && r < size && c >= 0 && c < size) {
      modules[r][c] = dark;
      isFunction[r][c] = true;
    }
  }

  // Timing patterns
  for (int i = 0; i < size; i++) {
    setFunction(6, i, i.isEven);
    setFunction(i, 6, i.isEven);
  }

  // Three 7x7 finder patterns with 1-module white separators
  void drawFinder(int top, int left) {
    for (int dr = -1; dr <= 7; dr++) {
      for (int dc = -1; dc <= 7; dc++) {
        final int r = top + dr;
        final int c = left + dc;
        if (r < 0 || r >= size || c < 0 || c >= size) {
          continue;
        }
        final bool inside = dr >= 0 && dr <= 6 && dc >= 0 && dc <= 6;
        final bool dark =
            inside &&
            (dr == 0 ||
                dr == 6 ||
                dc == 0 ||
                dc == 6 ||
                (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4));
        setFunction(r, c, dark);
      }
    }
  }

  drawFinder(0, 0);
  drawFinder(0, size - 7);
  drawFinder(size - 7, 0);

  // Alignment patterns
  final List<int> align = piQrAlignmentCenters[version] ?? const <int>[];
  for (int i = 0; i < align.length; i++) {
    for (int j = 0; j < align.length; j++) {
      final bool isCorner =
          (i == 0 && j == 0) ||
          (i == 0 && j == align.length - 1) ||
          (i == align.length - 1 && j == 0);
      if (isCorner) {
        continue;
      }
      final int cr = align[i];
      final int cc = align[j];
      for (int dr = -2; dr <= 2; dr++) {
        for (int dc = -2; dc <= 2; dc++) {
          final int dist = dr.abs() > dc.abs() ? dr.abs() : dc.abs();
          setFunction(cr + dr, cc + dc, dist != 1);
        }
      }
    }
  }

  // Reserve format information strips + dark module.
  for (int i = 0; i <= 8; i++) {
    if (i != 6) {
      setFunction(8, i, false);
      setFunction(i, 8, false);
    }
  }
  for (int i = 0; i < 8; i++) {
    setFunction(8, size - 1 - i, false);
  }
  for (int i = 0; i < 7; i++) {
    setFunction(size - 1 - i, 8, false);
  }
  setFunction(size - 8, 8, true);

  // Reserve version info areas for versions >= 7.
  if (version >= 7) {
    int rem = version;
    for (int i = 0; i < 12; i++) {
      rem = (rem << 1) ^ ((rem >> 11) * 0x1F25);
    }
    final int versionBits = (version << 12) | rem;
    for (int i = 0; i < 18; i++) {
      final bool bit = ((versionBits >> i) & 1) != 0;
      final int a = size - 11 + (i % 3);
      final int b = i ~/ 3;
      setFunction(a, b, bit);
      setFunction(b, a, bit);
    }
  }

  // Place data bits in upward/downward zigzag 2-column strips.
  int bitIdx = 0;
  final int totalBits = finalCodewords.length * 8;
  bool upward = true;
  for (int right = size - 1; right >= 1; right -= 2) {
    if (right == 6) {
      right = 5;
    }
    for (int vert = 0; vert < size; vert++) {
      final int r = upward ? size - 1 - vert : vert;
      for (int j = 0; j < 2; j++) {
        final int c = right - j;
        if (!isFunction[r][c]) {
          bool dark = false;
          if (bitIdx < totalBits) {
            dark =
                ((finalCodewords[bitIdx >> 3] >> (7 - (bitIdx & 7))) & 1) != 0;
            bitIdx++;
          }
          modules[r][c] = dark;
        }
      }
    }
    upward = !upward;
  }

  // Evaluate all 8 ISO masks and keep the lowest-penalty pattern.
  int bestMask = 0;
  int bestPenalty = 1 << 30;
  List<List<bool>> bestModules = modules;

  for (int mask = 0; mask < 8; mask++) {
    final List<List<bool>> candidate = List<List<bool>>.generate(
      size,
      (int r) => List<bool>.from(modules[r]),
    );
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (!isFunction[r][c] && _maskPredicate(mask, r, c)) {
          candidate[r][c] = !candidate[r][c];
        }
      }
    }
    _applyFormatBits(candidate, errorCorrection.formatBits, mask);
    final int penalty = _computePenalty(candidate);
    if (penalty < bestPenalty) {
      bestPenalty = penalty;
      bestMask = mask;
      bestModules = candidate;
    }
  }

  // Ensure format bits are set for chosen mask.
  _applyFormatBits(bestModules, errorCorrection.formatBits, bestMask);

  return PiQrMatrix(version: version, size: size, modules: bestModules);
}

bool _maskPredicate(int mask, int r, int c) {
  return switch (mask) {
    0 => (r + c) % 2 == 0,
    1 => r % 2 == 0,
    2 => c % 3 == 0,
    3 => (r + c) % 3 == 0,
    4 => ((r ~/ 2) + (c ~/ 3)) % 2 == 0,
    5 => ((r * c) % 2) + ((r * c) % 3) == 0,
    6 => (((r * c) % 2) + ((r * c) % 3)) % 2 == 0,
    _ => (((r + c) % 2) + ((r * c) % 3)) % 2 == 0,
  };
}

void _applyFormatBits(List<List<bool>> m, int ecBits, int mask) {
  final int size = m.length;
  final int data = (ecBits << 3) | mask;
  int rem = data;
  for (int i = 0; i < 10; i++) {
    rem = (rem << 1) ^ ((rem >> 9) * PiQrConstants.formatBchPoly);
  }
  final int bits = ((data << 10) | rem) ^ PiQrConstants.formatMask;

  bool bitAt(int i) => ((bits >> i) & 1) != 0;

  for (int i = 0; i <= 5; i++) {
    m[8][i] = bitAt(14 - i);
  }
  m[8][7] = bitAt(8);
  m[8][8] = bitAt(7);
  m[7][8] = bitAt(6);
  for (int i = 9; i < 15; i++) {
    m[14 - i][8] = bitAt(14 - i);
  }

  for (int i = 0; i < 8; i++) {
    m[8][size - 1 - i] = bitAt(i);
  }
  for (int i = 0; i < 7; i++) {
    m[size - 1 - i][8] = bitAt(14 - i);
  }
  m[size - 8][8] = true;
}

int _computePenalty(List<List<bool>> m) {
  final int n = m.length;
  int penalty = 0;

  // Adjacent same-color runs in rows & columns
  for (int r = 0; r < n; r++) {
    int run = 1;
    for (int c = 1; c < n; c++) {
      if (m[r][c] == m[r][c - 1]) {
        run++;
      } else {
        if (run >= 5) {
          penalty += 3 + (run - 5);
        }
        run = 1;
      }
    }
    if (run >= 5) {
      penalty += 3 + (run - 5);
    }
  }
  for (int c = 0; c < n; c++) {
    int run = 1;
    for (int r = 1; r < n; r++) {
      if (m[r][c] == m[r - 1][c]) {
        run++;
      } else {
        if (run >= 5) {
          penalty += 3 + (run - 5);
        }
        run = 1;
      }
    }
    if (run >= 5) {
      penalty += 3 + (run - 5);
    }
  }

  // 2x2 same-color blocks
  for (int r = 0; r < n - 1; r++) {
    for (int c = 0; c < n - 1; c++) {
      final bool v = m[r][c];
      if (v == m[r][c + 1] && v == m[r + 1][c] && v == m[r + 1][c + 1]) {
        penalty += 3;
      }
    }
  }

  // Dark balance
  int dark = 0;
  for (final List<bool> row in m) {
    for (final bool v in row) {
      if (v) {
        dark++;
      }
    }
  }
  final int total = n * n;
  final int k = ((dark * 20 - total * 10).abs() + total - 1) ~/ total - 1;
  if (k > 0) {
    penalty += k * 10;
  }
  return penalty;
}

int _gfMul(int x, int y) {
  int z = 0;
  for (int i = 7; i >= 0; i--) {
    z = (z << 1) ^ ((z >> 7) * PiQrConstants.gfPrimitive);
    z ^= ((y >> i) & 1) * x;
  }
  return z;
}

List<int> _rsGeneratorPoly(int degree) {
  final List<int> poly = List<int>.filled(degree, 0);
  poly[degree - 1] = 1;
  int root = 1;
  for (int i = 0; i < degree; i++) {
    for (int j = 0; j < degree; j++) {
      poly[j] = _gfMul(poly[j], root);
      if (j + 1 < degree) {
        poly[j] ^= poly[j + 1];
      }
    }
    root = _gfMul(root, 0x02);
  }
  return poly;
}

List<int> _rsRemainder(List<int> data, List<int> generator) {
  final List<int> result = List<int>.filled(generator.length, 0);
  for (final int b in data) {
    final int factor = b ^ result.first;
    for (int i = 0; i < result.length - 1; i++) {
      result[i] = result[i + 1] ^ _gfMul(generator[i], factor);
    }
    result[result.length - 1] = _gfMul(generator.last, factor);
  }
  return result;
}
