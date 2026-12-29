/// ISO/IEC 18004 QR error correction levels.
enum PiQrErrorCorrection {
  /// ~7% recovery capacity.
  low(1, 'L'),

  /// ~15% recovery capacity.
  medium(0, 'M'),

  /// ~25% recovery capacity.
  quartile(3, 'Q'),

  /// ~30% recovery capacity.
  high(2, 'H');

  /// Creates a [PiQrErrorCorrection].
  const PiQrErrorCorrection(this.formatBits, this.code);

  /// Two-bit format indicator per ISO/IEC 18004 Table 25.
  final int formatBits;

  /// Unique administrative or identifier code.
  final String code;
}

/// Interactive status overlays for [PiQr].
enum PiQrStatus {
  /// The active option for [PiQrStatus].
  active,

  /// The loading option for [PiQrStatus].
  loading,

  /// The expired option for [PiQrStatus].
  expired,

  /// The scanned option for [PiQrStatus].
  scanned,
}

/// Structural parameters for a QR version + error correction level.
class PiQrVersionSpec {
  /// Creates a [PiQrVersionSpec].
  const PiQrVersionSpec({
    required this.version,
    required this.totalDataCodewords,
    required this.ecCodewordsPerBlock,
    required this.numBlocks,
  });

  /// The version configuration value.
  final int version;

  /// The total data codewords configuration value.
  final int totalDataCodewords;

  /// The ec codewords per block configuration value.
  final int ecCodewordsPerBlock;

  /// The num blocks configuration value.
  final int numBlocks;
}

/// Constants and ISO/IEC 18004 lookup tables for Versions 1–10.
abstract final class PiQrConstants {
  /// Default constant for min size.
  static const double minSize = 64;

  /// Default constant for default size.
  static const double defaultSize = 180;

  /// Default constant for default quiet zone.
  static const int defaultQuietZone = 2;

  /// Default constant for gf primitive.
  static const int gfPrimitive = 0x11D;

  /// Default constant for format bch poly.
  static const int formatBchPoly = 0x537;

  /// Default constant for format mask.
  static const int formatMask = 0x5412;

  /// Default constant for pad byte even.
  static const int padByteEven = 0xEC;

  /// Default constant for pad byte odd.
  static const int padByteOdd = 0x11;
}

/// Alignment pattern center coordinates for QR versions 1–10.
const Map<int, List<int>> piQrAlignmentCenters = <int, List<int>>{
  1: <int>[],
  2: <int>[6, 18],
  3: <int>[6, 22],
  4: <int>[6, 26],
  5: <int>[6, 30],
  6: <int>[6, 34],
  7: <int>[6, 22, 38],
  8: <int>[6, 24, 42],
  9: <int>[6, 26, 46],
  10: <int>[6, 28, 50],
};

/// ISO/IEC 18004 Version 1–10 byte-mode data codeword & ECC block specs.
const Map<PiQrErrorCorrection, List<PiQrVersionSpec>> piQrVersionTable =
    <PiQrErrorCorrection, List<PiQrVersionSpec>>{
      PiQrErrorCorrection.low: <PiQrVersionSpec>[
        PiQrVersionSpec(
          version: 1,
          totalDataCodewords: 19,
          ecCodewordsPerBlock: 7,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 2,
          totalDataCodewords: 34,
          ecCodewordsPerBlock: 10,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 3,
          totalDataCodewords: 55,
          ecCodewordsPerBlock: 15,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 4,
          totalDataCodewords: 80,
          ecCodewordsPerBlock: 20,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 5,
          totalDataCodewords: 108,
          ecCodewordsPerBlock: 26,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 6,
          totalDataCodewords: 136,
          ecCodewordsPerBlock: 18,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 7,
          totalDataCodewords: 156,
          ecCodewordsPerBlock: 20,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 8,
          totalDataCodewords: 194,
          ecCodewordsPerBlock: 24,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 9,
          totalDataCodewords: 232,
          ecCodewordsPerBlock: 30,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 10,
          totalDataCodewords: 274,
          ecCodewordsPerBlock: 18,
          numBlocks: 4,
        ),
      ],
      PiQrErrorCorrection.medium: <PiQrVersionSpec>[
        PiQrVersionSpec(
          version: 1,
          totalDataCodewords: 16,
          ecCodewordsPerBlock: 10,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 2,
          totalDataCodewords: 28,
          ecCodewordsPerBlock: 16,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 3,
          totalDataCodewords: 44,
          ecCodewordsPerBlock: 26,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 4,
          totalDataCodewords: 64,
          ecCodewordsPerBlock: 18,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 5,
          totalDataCodewords: 86,
          ecCodewordsPerBlock: 24,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 6,
          totalDataCodewords: 108,
          ecCodewordsPerBlock: 16,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 7,
          totalDataCodewords: 124,
          ecCodewordsPerBlock: 18,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 8,
          totalDataCodewords: 154,
          ecCodewordsPerBlock: 22,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 9,
          totalDataCodewords: 182,
          ecCodewordsPerBlock: 22,
          numBlocks: 5,
        ),
        PiQrVersionSpec(
          version: 10,
          totalDataCodewords: 216,
          ecCodewordsPerBlock: 26,
          numBlocks: 5,
        ),
      ],
      PiQrErrorCorrection.quartile: <PiQrVersionSpec>[
        PiQrVersionSpec(
          version: 1,
          totalDataCodewords: 13,
          ecCodewordsPerBlock: 13,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 2,
          totalDataCodewords: 22,
          ecCodewordsPerBlock: 22,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 3,
          totalDataCodewords: 34,
          ecCodewordsPerBlock: 18,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 4,
          totalDataCodewords: 48,
          ecCodewordsPerBlock: 26,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 5,
          totalDataCodewords: 62,
          ecCodewordsPerBlock: 18,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 6,
          totalDataCodewords: 76,
          ecCodewordsPerBlock: 24,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 7,
          totalDataCodewords: 88,
          ecCodewordsPerBlock: 18,
          numBlocks: 6,
        ),
        PiQrVersionSpec(
          version: 8,
          totalDataCodewords: 110,
          ecCodewordsPerBlock: 22,
          numBlocks: 6,
        ),
        PiQrVersionSpec(
          version: 9,
          totalDataCodewords: 132,
          ecCodewordsPerBlock: 20,
          numBlocks: 8,
        ),
        PiQrVersionSpec(
          version: 10,
          totalDataCodewords: 154,
          ecCodewordsPerBlock: 24,
          numBlocks: 8,
        ),
      ],
      PiQrErrorCorrection.high: <PiQrVersionSpec>[
        PiQrVersionSpec(
          version: 1,
          totalDataCodewords: 9,
          ecCodewordsPerBlock: 17,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 2,
          totalDataCodewords: 16,
          ecCodewordsPerBlock: 28,
          numBlocks: 1,
        ),
        PiQrVersionSpec(
          version: 3,
          totalDataCodewords: 26,
          ecCodewordsPerBlock: 22,
          numBlocks: 2,
        ),
        PiQrVersionSpec(
          version: 4,
          totalDataCodewords: 36,
          ecCodewordsPerBlock: 16,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 5,
          totalDataCodewords: 46,
          ecCodewordsPerBlock: 22,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 6,
          totalDataCodewords: 60,
          ecCodewordsPerBlock: 28,
          numBlocks: 4,
        ),
        PiQrVersionSpec(
          version: 7,
          totalDataCodewords: 66,
          ecCodewordsPerBlock: 26,
          numBlocks: 5,
        ),
        PiQrVersionSpec(
          version: 8,
          totalDataCodewords: 86,
          ecCodewordsPerBlock: 26,
          numBlocks: 6,
        ),
        PiQrVersionSpec(
          version: 9,
          totalDataCodewords: 100,
          ecCodewordsPerBlock: 24,
          numBlocks: 8,
        ),
        PiQrVersionSpec(
          version: 10,
          totalDataCodewords: 122,
          ecCodewordsPerBlock: 28,
          numBlocks: 8,
        ),
      ],
    };
