import 'dart:ui';

/// Named color swatch entry used inside the Interactive Theme Builder.
class PiSeedColorSwatch {
  const PiSeedColorSwatch({required this.name, required this.color});

  final String name;
  final Color color;
}

/// Static swatch palettes and bounds for the Interactive Theme Builder.
abstract final class PiThemeBuilderConstants {
  static const double minRadius = 0;
  static const double maxRadius = 20;

  static const List<PiSeedColorSwatch> primarySwatches = <PiSeedColorSwatch>[
    PiSeedColorSwatch(name: 'Pi Indigo', color: Color(0xFF4F46E5)),
    PiSeedColorSwatch(name: 'Sky Blue', color: Color(0xFF0284C7)),
    PiSeedColorSwatch(name: 'Emerald', color: Color(0xFF059669)),
    PiSeedColorSwatch(name: 'Amber', color: Color(0xFFD97706)),
    PiSeedColorSwatch(name: 'Rose', color: Color(0xFFE11D48)),
    PiSeedColorSwatch(name: 'Violet', color: Color(0xFF7C3AED)),
    PiSeedColorSwatch(name: 'Teal', color: Color(0xFF0D9488)),
    PiSeedColorSwatch(name: 'Slate', color: Color(0xFF334155)),
  ];

  static const List<PiSeedColorSwatch> lightSurfaceSwatches =
      <PiSeedColorSwatch>[
        PiSeedColorSwatch(name: 'Pure White', color: Color(0xFFFFFFFF)),
        PiSeedColorSwatch(name: 'Cool Paper', color: Color(0xFFF8FAFC)),
        PiSeedColorSwatch(name: 'Warm Ivory', color: Color(0xFFFFFBF5)),
        PiSeedColorSwatch(name: 'Mint Mist', color: Color(0xFFF2FBF7)),
        PiSeedColorSwatch(name: 'Lavender Tint', color: Color(0xFFF8F7FF)),
      ];

  static const List<PiSeedColorSwatch> darkSurfaceSwatches =
      <PiSeedColorSwatch>[
        PiSeedColorSwatch(name: 'Obsidian', color: Color(0xFF141820)),
        PiSeedColorSwatch(name: 'Midnight Slate', color: Color(0xFF0F172A)),
        PiSeedColorSwatch(name: 'Charcoal', color: Color(0xFF18181B)),
        PiSeedColorSwatch(name: 'Deep Forest', color: Color(0xFF0F1F1C)),
        PiSeedColorSwatch(name: 'Indigo Night', color: Color(0xFF171530)),
      ];

  /// Regex matching optional `#` followed by 6 hexadecimal digits.
  static final RegExp hexColorPattern = RegExp(r'^#?([0-9a-fA-F]{6})$');
}
