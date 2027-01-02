import 'package:flutter/widgets.dart';

/// Curated preset color swatches for `PiColorPicker`.
const List<Color> piDefaultColorSwatches = <Color>[
  Color(0xFF6622CC),
  Color(0xFF2563EB),
  Color(0xFF0284C7),
  Color(0xFF0D9488),
  Color(0xFF16A34A),
  Color(0xFFCA8A04),
  Color(0xFFEA580C),
  Color(0xFFDC2626),
  Color(0xFFDB2777),
  Color(0xFF18181B),
  Color(0xFF52525B),
  Color(0xFFFFFFFF),
];

/// Regex matching 6-digit hex color strings (with optional leading `#`).
final RegExp piHexColorPattern = RegExp(r'^#?([0-9a-fA-F]{6})$');
