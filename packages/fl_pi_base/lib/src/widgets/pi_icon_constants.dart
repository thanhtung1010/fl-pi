import 'package:flutter/widgets.dart';

/// Immutable geometric definition of a circle primitive inside a 24x24 icon.
@immutable
class PiIconCircle {
  /// Creates a [PiIconCircle].
  const PiIconCircle(this.cx, this.cy, this.r, {this.filled = false});

  /// The cx configuration value.
  final double cx;

  /// The cy configuration value.
  final double cy;

  /// The r configuration value.
  final double r;

  /// Whether filled is enabled.
  final bool filled;
}

/// Immutable geometric definition of a rounded rectangle inside a 24x24 icon.
@immutable
class PiIconRect {
  /// Creates a [PiIconRect].
  const PiIconRect(this.x, this.y, this.width, this.height, {this.rx = 0});

  /// The x configuration value.
  final double x;

  /// The y configuration value.
  final double y;

  /// Explicit width in logical pixels.
  final double width;

  /// Explicit height in logical pixels.
  final double height;

  /// The rx configuration value.
  final double rx;
}

/// Pure-Flutter vector icon descriptor on a 24x24 coordinate grid matching
/// `@ng-pi`'s Lucide icon sprite geometry.
@immutable
class PiIconData {
  /// Creates a [PiIconData].
  const PiIconData({
    required this.name,
    this.paths = const <String>[],
    this.circles = const <PiIconCircle>[],
    this.rects = const <PiIconRect>[],
    this.viewBox = 24.0,
    this.defaultStrokeWidth = 2.0,
  });

  /// Display name.
  final String name;

  /// The paths configuration value.
  final List<String> paths;

  /// The circles configuration value.
  final List<PiIconCircle> circles;

  /// The rects configuration value.
  final List<PiIconRect> rects;

  /// The view box configuration value.
  final double viewBox;

  /// The default stroke width configuration value.
  final double defaultStrokeWidth;
}

/// Built-in vector icon registry mirroring `@ng-pi`'s Lucide icon set.
abstract final class PiIcons {
  /// Vector icon data for `chevron-up`.
  static const PiIconData chevronUp = PiIconData(
    name: 'chevron-up',
    paths: <String>['M18 15L12 9L6 15'],
  );

  /// Vector icon data for `chevron-down`.
  static const PiIconData chevronDown = PiIconData(
    name: 'chevron-down',
    paths: <String>['M6 9L12 15L18 9'],
  );

  /// Vector icon data for `chevron-left`.
  static const PiIconData chevronLeft = PiIconData(
    name: 'chevron-left',
    paths: <String>['M15 18L9 12L15 6'],
  );

  /// Vector icon data for `chevron-right`.
  static const PiIconData chevronRight = PiIconData(
    name: 'chevron-right',
    paths: <String>['M9 18L15 12L9 6'],
  );

  /// Vector icon data for `chevrons-up-down`.
  static const PiIconData chevronsUpDown = PiIconData(
    name: 'chevrons-up-down',
    paths: <String>['M7 15L12 20L17 15', 'M7 9L12 4L17 9'],
  );

  /// Vector icon data for `chevrons-left`.
  static const PiIconData chevronsLeft = PiIconData(
    name: 'chevrons-left',
    paths: <String>['M11 17L6 12L11 7', 'M18 17L13 12L18 7'],
  );

  /// Vector icon data for `chevrons-right`.
  static const PiIconData chevronsRight = PiIconData(
    name: 'chevrons-right',
    paths: <String>['M13 17L18 12L13 7', 'M6 17L11 12L6 7'],
  );

  /// Vector icon data for `arrow-right-left`.
  static const PiIconData arrowRightLeft = PiIconData(
    name: 'arrow-right-left',
    paths: <String>[
      'M16 3L20 7L16 11',
      'M20 7H4',
      'M8 21L4 17L8 13',
      'M4 17H20',
    ],
  );

  /// Vector icon data for `arrow-up`.
  static const PiIconData arrowUp = PiIconData(
    name: 'arrow-up',
    paths: <String>['M5 12L12 5L19 12', 'M12 19V5'],
  );

  /// Vector icon data for `arrow-down`.
  static const PiIconData arrowDown = PiIconData(
    name: 'arrow-down',
    paths: <String>['M12 5V19', 'M19 12L12 19L5 12'],
  );

  /// Vector icon data for `arrow-left`.
  static const PiIconData arrowLeft = PiIconData(
    name: 'arrow-left',
    paths: <String>['M12 19L5 12L12 5', 'M19 12H5'],
  );

  /// Vector icon data for `arrow-right`.
  static const PiIconData arrowRight = PiIconData(
    name: 'arrow-right',
    paths: <String>['M5 12H19', 'M12 5L19 12L12 19'],
  );

  /// Vector icon data for `close`.
  static const PiIconData close = PiIconData(
    name: 'close',
    paths: <String>['M18 6L6 18', 'M6 6L18 18'],
  );

  /// Vector icon data for `check`.
  static const PiIconData check = PiIconData(
    name: 'check',
    paths: <String>['M20 6L9 17L4 12'],
  );

  /// Vector icon data for `search`.
  static const PiIconData search = PiIconData(
    name: 'search',
    paths: <String>['M21 21L16.66 16.66'],
    circles: <PiIconCircle>[PiIconCircle(11, 11, 8)],
  );

  /// Vector icon data for `plus`.
  static const PiIconData plus = PiIconData(
    name: 'plus',
    paths: <String>['M5 12H19', 'M12 5V19'],
  );

  /// Vector icon data for `minus`.
  static const PiIconData minus = PiIconData(
    name: 'minus',
    paths: <String>['M5 12H19'],
  );

  /// Vector icon data for `info`.
  static const PiIconData info = PiIconData(
    name: 'info',
    paths: <String>['M12 16V12', 'M12 8H12.01'],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `warning`.
  static const PiIconData warning = PiIconData(
    name: 'warning',
    paths: <String>[
      'M10.29 3.86L1.82 18A2 2 0 0 0 3.53 21H20.47A2 2 0 0 0 22.18 18L13.71 3.86A2 2 0 0 0 10.29 3.86Z',
      'M12 9V13',
      'M12 17H12.01',
    ],
  );

  /// Vector icon data for `circle-alert`.
  static const PiIconData circleAlert = PiIconData(
    name: 'circle-alert',
    paths: <String>['M12 8V12', 'M12 16H12.01'],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `error`.
  static const PiIconData error = PiIconData(
    name: 'error',
    paths: <String>['M15 9L9 15', 'M9 9L15 15'],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `success`.
  static const PiIconData success = PiIconData(
    name: 'success',
    paths: <String>['M9 12L11 14L15 10'],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `calendar`.
  static const PiIconData calendar = PiIconData(
    name: 'calendar',
    paths: <String>['M8 2V6', 'M16 2V6', 'M3 10H21'],
    rects: <PiIconRect>[PiIconRect(3, 4, 18, 18, rx: 2)],
  );

  /// Vector icon data for `clock`.
  static const PiIconData clock = PiIconData(
    name: 'clock',
    paths: <String>['M12 6V12L16 14'],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `eye`.
  static const PiIconData eye = PiIconData(
    name: 'eye',
    paths: <String>[
      'M2 12C3.5 7.5 7.5 5 12 5C16.5 5 20.5 7.5 22 12C20.5 16.5 16.5 19 12 19C7.5 19 3.5 16.5 2 12Z',
    ],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 3)],
  );

  /// Vector icon data for `eye-off`.
  static const PiIconData eyeOff = PiIconData(
    name: 'eye-off',
    paths: <String>[
      'M10.73 5.08C11.15 5.03 11.57 5 12 5C16.5 5 20.5 7.5 22 12C21.37 13.88 20.32 15.46 18.96 16.67',
      'M14.12 14.12A3 3 0 0 1 9.88 9.88',
      'M17.48 17.5C15.86 18.46 14 19 12 19C7.5 19 3.5 16.5 2 12C2.96 9.13 4.84 6.95 7.26 5.79',
      'M2 2L22 22',
    ],
  );

  /// Vector icon data for `copy`.
  static const PiIconData copy = PiIconData(
    name: 'copy',
    paths: <String>[
      'M4 16C2.9 16 2 15.1 2 14V4C2 2.9 2.9 2 4 2H14C15.1 2 16 2.9 16 4',
    ],
    rects: <PiIconRect>[PiIconRect(8, 8, 14, 14, rx: 2)],
  );

  /// Vector icon data for `external-link`.
  static const PiIconData externalLink = PiIconData(
    name: 'external-link',
    paths: <String>[
      'M15 3H21V9',
      'M10 14L21 3',
      'M18 13V19C18 20.1 17.1 21 16 21H5C3.9 21 3 20.1 3 19V8C3 6.9 3.9 6 5 6H11',
    ],
  );

  /// Vector icon data for `menu`.
  static const PiIconData menu = PiIconData(
    name: 'menu',
    paths: <String>['M4 6H20', 'M4 12H20', 'M4 18H20'],
  );

  /// Vector icon data for `sun`.
  static const PiIconData sun = PiIconData(
    name: 'sun',
    paths: <String>[
      'M12 2V4',
      'M12 20V22',
      'M4.93 4.93L6.34 6.34',
      'M17.66 17.66L19.07 19.07',
      'M2 12H4',
      'M20 12H22',
      'M6.34 17.66L4.93 19.07',
      'M19.07 4.93L17.66 6.34',
    ],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 4)],
  );

  /// Vector icon data for `moon`.
  static const PiIconData moon = PiIconData(
    name: 'moon',
    paths: <String>['M12 3A6 6 0 0 0 21 12A9 9 0 1 1 12 3Z'],
  );

  /// Vector icon data for `sparkles`.
  static const PiIconData sparkles = PiIconData(
    name: 'sparkles',
    paths: <String>[
      'M12 3L13.8 8.4L19.2 10.2L13.8 12L12 17.4L10.2 12L4.8 10.2L10.2 8.4Z',
      'M19 3V7',
      'M21 5H17',
    ],
    circles: <PiIconCircle>[PiIconCircle(5, 19, 1.5)],
  );

  /// Vector icon data for `star`.
  static const PiIconData star = PiIconData(
    name: 'star',
    paths: <String>[
      'M12 2L15.09 8.26L22 9.27L17 14.14L18.18 21.02L12 17.77L5.82 21.02L7 14.14L2 9.27L8.91 8.26Z',
    ],
  );

  /// Vector icon data for `ellipsis`.
  static const PiIconData ellipsis = PiIconData(
    name: 'ellipsis',
    circles: <PiIconCircle>[
      PiIconCircle(12, 12, 1, filled: true),
      PiIconCircle(19, 12, 1, filled: true),
      PiIconCircle(5, 12, 1, filled: true),
    ],
  );

  /// Vector icon data for `user`.
  static const PiIconData user = PiIconData(
    name: 'user',
    paths: <String>[
      'M19 21V19C19 16.79 17.21 15 15 15H9C6.79 15 5 16.79 5 19V21',
    ],
    circles: <PiIconCircle>[PiIconCircle(12, 7, 4)],
  );

  /// Vector icon data for `users`.
  static const PiIconData users = PiIconData(
    name: 'users',
    paths: <String>[
      'M16 21V19C16 16.79 14.21 15 12 15H6C3.79 15 2 16.79 2 19V21',
      'M22 21V19C22 17.13 20.73 15.57 19 15.13',
      'M16 3.13C17.73 3.57 19 5.13 19 7C19 8.87 17.73 10.43 16 10.87',
    ],
    circles: <PiIconCircle>[PiIconCircle(9, 7, 4)],
  );

  /// Vector icon data for `home`.
  static const PiIconData home = PiIconData(
    name: 'home',
    paths: <String>[
      'M3 10L12 3L21 10V20C21 20.55 20.55 21 20 21H4C3.45 21 3 20.55 3 20V10Z',
      'M9 21V12H15V21',
    ],
  );

  /// Vector icon data for `settings`.
  static const PiIconData settings = PiIconData(
    name: 'settings',
    paths: <String>[
      'M12 2V4',
      'M12 20V22',
      'M4.93 4.93L6.34 6.34',
      'M17.66 17.66L19.07 19.07',
      'M2 12H4',
      'M20 12H22',
      'M6.34 17.66L4.93 19.07',
      'M19.07 4.93L17.66 6.34',
    ],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 6), PiIconCircle(12, 12, 2.5)],
  );

  /// Vector icon data for `bell`.
  static const PiIconData bell = PiIconData(
    name: 'bell',
    paths: <String>[
      'M18 8A6 6 0 0 0 6 8C6 15 3 17 3 17H21C21 17 18 15 18 8',
      'M13.73 21A2 2 0 0 1 10.27 21',
    ],
  );

  /// Vector icon data for `inbox`.
  static const PiIconData inbox = PiIconData(
    name: 'inbox',
    paths: <String>[
      'M22 12H16L14 15H10L8 12H2',
      'M5.45 5.11L2 12V18C2 19.1 2.9 20 4 20H20C21.1 20 22 19.1 22 18V12L18.55 5.11C18.21 4.43 17.52 4 16.76 4H7.24C6.48 4 5.79 4.43 5.45 5.11Z',
    ],
  );

  /// Vector icon data for `map-pin`.
  static const PiIconData mapPin = PiIconData(
    name: 'map-pin',
    paths: <String>[
      'M20 10C20 15.5 12 22 12 22C12 22 4 15.5 4 10C4 5.58 7.58 2 12 2C16.42 2 20 5.58 20 10Z',
    ],
    circles: <PiIconCircle>[PiIconCircle(12, 10, 3)],
  );

  /// Vector icon data for `globe`.
  static const PiIconData globe = PiIconData(
    name: 'globe',
    paths: <String>[
      'M2 12H22',
      'M12 2C14.5 4.74 16 8.29 16 12C16 15.71 14.5 19.26 12 22C9.5 19.26 8 15.71 8 12C8 8.29 9.5 4.74 12 2Z',
    ],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `compass`.
  static const PiIconData compass = PiIconData(
    name: 'compass',
    paths: <String>['M16.24 7.76L14.12 14.12L7.76 16.24L9.88 9.88Z'],
    circles: <PiIconCircle>[PiIconCircle(12, 12, 10)],
  );

  /// Vector icon data for `layers`.
  static const PiIconData layers = PiIconData(
    name: 'layers',
    paths: <String>[
      'M12 2L2 7L12 12L22 7L12 2Z',
      'M2 17L12 22L22 17',
      'M2 12L12 17L22 12',
    ],
  );

  /// Vector icon data for `box`.
  static const PiIconData box = PiIconData(
    name: 'box',
    paths: <String>[
      'M21 8L12 3L3 8V16L12 21L21 16V8Z',
      'M3.27 6.96L12 12.01L20.73 6.96',
      'M12 22.08V12',
    ],
  );

  /// Vector icon data for `sliders`.
  static const PiIconData sliders = PiIconData(
    name: 'sliders',
    paths: <String>[
      'M4 21V14',
      'M4 10V3',
      'M12 21V12',
      'M12 8V3',
      'M20 21V16',
      'M20 12V3',
      'M2 14H6',
      'M10 8H14',
      'M18 16H22',
    ],
  );

  /// Vector icon data for `table`.
  static const PiIconData table = PiIconData(
    name: 'table',
    paths: <String>['M3 9H21', 'M3 15H21', 'M9 3V21'],
    rects: <PiIconRect>[PiIconRect(3, 3, 18, 18, rx: 2)],
  );

  /// Vector icon data for `palette`.
  static const PiIconData palette = PiIconData(
    name: 'palette',
    paths: <String>[
      'M12 2C6.48 2 2 6.48 2 12C2 17.52 6.48 22 12 22C13.1 22 14 21.1 14 20C14 19.47 13.79 18.99 13.45 18.63C13.13 18.28 12.93 17.81 12.93 17.3C12.93 16.2 13.83 15.3 14.93 15.3H17C19.76 15.3 22 13.06 22 10.3C22 5.72 17.52 2 12 2Z',
    ],
    circles: <PiIconCircle>[
      PiIconCircle(7.5, 11.5, 1, filled: true),
      PiIconCircle(10.5, 7.5, 1, filled: true),
      PiIconCircle(15.5, 8.5, 1, filled: true),
    ],
  );

  /// Vector icon data for `trash`.
  static const PiIconData trash = PiIconData(
    name: 'trash',
    paths: <String>[
      'M3 6H21',
      'M8 6V4C8 2.9 8.9 2 10 2H14C15.1 2 16 2.9 16 4V6',
      'M19 6V20C19 21.1 18.1 22 17 22H7C5.9 22 5 21.1 5 20V6',
      'M10 11V17',
      'M14 11V17',
    ],
  );

  /// Vector icon data for `edit`.
  static const PiIconData edit = PiIconData(
    name: 'edit',
    paths: <String>['M17 3A2.85 2.85 0 1 1 21 7L7.5 20.5L2 22L3.5 16.5Z'],
  );

  /// Vector icon data for `folder`.
  static const PiIconData folder = PiIconData(
    name: 'folder',
    paths: <String>[
      'M20 20C21.1 20 22 19.1 22 18V8C22 6.9 21.1 6 20 6H12L10 4H4C2.9 4 2 4.9 2 6V18C2 19.1 2.9 20 4 20H20Z',
    ],
  );

  /// Vector icon data for `file-text`.
  static const PiIconData fileText = PiIconData(
    name: 'file-text',
    paths: <String>[
      'M14 2H6C4.9 2 4 2.9 4 4V20C4 21.1 4.9 22 6 22H18C19.1 22 20 21.1 20 20V8L14 2Z',
      'M14 2V8H20',
      'M16 13H8',
      'M16 17H8',
      'M10 9H8',
    ],
  );

  /// Vector icon data for `mail`.
  static const PiIconData mail = PiIconData(
    name: 'mail',
    paths: <String>['M22 6L12 13L2 6'],
    rects: <PiIconRect>[PiIconRect(2, 4, 20, 16, rx: 2)],
  );

  /// Vector icon data for `lock`.
  static const PiIconData lock = PiIconData(
    name: 'lock',
    paths: <String>['M7 11V7A5 5 0 0 1 17 7V11'],
    rects: <PiIconRect>[PiIconRect(3, 11, 18, 11, rx: 2)],
  );

  /// Vector icon data for `tag`.
  static const PiIconData tag = PiIconData(
    name: 'tag',
    paths: <String>[
      'M12 2H4C2.9 2 2 2.9 2 4V12L11.29 21.29C12.07 22.07 13.34 22.07 14.12 21.29L21.29 14.12C22.07 13.34 22.07 12.07 21.29 11.29L12 2Z',
    ],
    circles: <PiIconCircle>[PiIconCircle(7, 7, 1.2, filled: true)],
  );

  /// Vector icon data for `refresh`.
  static const PiIconData refresh = PiIconData(
    name: 'refresh',
    paths: <String>[
      'M21 12A9 9 0 0 0 6 5.3L3 8',
      'M3 3V8H8',
      'M3 12A9 9 0 0 0 18 18.7L21 16',
      'M16 16H21V21',
    ],
  );

  /// Vector icon data for `code`.
  static const PiIconData code = PiIconData(
    name: 'code',
    paths: <String>['M16 18L22 12L16 6', 'M8 6L2 12L8 18'],
  );

  /// Complete ordered catalog for icon galleries and lookups.
  static const Map<String, PiIconData> registry = <String, PiIconData>{
    'chevron-up': chevronUp,
    'chevron-down': chevronDown,
    'chevron-left': chevronLeft,
    'chevron-right': chevronRight,
    'chevrons-up-down': chevronsUpDown,
    'chevrons-left': chevronsLeft,
    'chevrons-right': chevronsRight,
    'arrow-right-left': arrowRightLeft,
    'arrow-up': arrowUp,
    'arrow-down': arrowDown,
    'arrow-left': arrowLeft,
    'arrow-right': arrowRight,
    'close': close,
    'check': check,
    'search': search,
    'plus': plus,
    'minus': minus,
    'info': info,
    'warning': warning,
    'circle-alert': circleAlert,
    'error': error,
    'success': success,
    'calendar': calendar,
    'clock': clock,
    'eye': eye,
    'eye-off': eyeOff,
    'copy': copy,
    'external-link': externalLink,
    'menu': menu,
    'sun': sun,
    'moon': moon,
    'sparkles': sparkles,
    'star': star,
    'ellipsis': ellipsis,
    'user': user,
    'users': users,
    'home': home,
    'settings': settings,
    'bell': bell,
    'inbox': inbox,
    'map-pin': mapPin,
    'globe': globe,
    'compass': compass,
    'layers': layers,
    'box': box,
    'sliders': sliders,
    'table': table,
    'palette': palette,
    'trash': trash,
    'edit': edit,
    'folder': folder,
    'file-text': fileText,
    'mail': mail,
    'lock': lock,
    'tag': tag,
    'refresh': refresh,
    'code': code,
  };
}

/// Regex used to tokenize SVG path commands and numeric arguments.
final RegExp piSvgPathTokenPattern = RegExp(
  r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
);
