import 'dart:math' as math;
import 'dart:ui';

import 'pi_icon_constants.dart';

/// Parses an SVG `d` path string into a Flutter [Path].
///
/// Supports `M/m`, `L/l`, `H/h`, `V/v`, `C/c`, `Q/q`, `A/a`, and `Z/z`
/// commands sufficient for crisp 24x24 Lucide vector icons.
Path parsePiSvgPath(String d) {
  final Path path = Path();
  final List<String> tokens = piSvgPathTokenPattern
      .allMatches(d)
      .map((RegExpMatch m) => m.group(0)!)
      .toList(growable: false);

  int index = 0;
  double cx = 0;
  double cy = 0;
  double startX = 0;
  double startY = 0;
  String command = '';

  bool isCommand(String token) {
    if (token.length != 1) {
      return false;
    }
    final int code = token.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  double nextNumber() {
    if (index >= tokens.length) {
      return 0;
    }
    return double.parse(tokens[index++]);
  }

  while (index < tokens.length) {
    if (isCommand(tokens[index])) {
      command = tokens[index++];
    } else if (command.isEmpty) {
      break;
    }

    switch (command) {
      case 'M':
        cx = nextNumber();
        cy = nextNumber();
        startX = cx;
        startY = cy;
        path.moveTo(cx, cy);
        command = 'L';
      case 'm':
        cx += nextNumber();
        cy += nextNumber();
        startX = cx;
        startY = cy;
        path.moveTo(cx, cy);
        command = 'l';
      case 'L':
        cx = nextNumber();
        cy = nextNumber();
        path.lineTo(cx, cy);
      case 'l':
        cx += nextNumber();
        cy += nextNumber();
        path.lineTo(cx, cy);
      case 'H':
        cx = nextNumber();
        path.lineTo(cx, cy);
      case 'h':
        cx += nextNumber();
        path.lineTo(cx, cy);
      case 'V':
        cy = nextNumber();
        path.lineTo(cx, cy);
      case 'v':
        cy += nextNumber();
        path.lineTo(cx, cy);
      case 'C':
        final double x1 = nextNumber();
        final double y1 = nextNumber();
        final double x2 = nextNumber();
        final double y2 = nextNumber();
        cx = nextNumber();
        cy = nextNumber();
        path.cubicTo(x1, y1, x2, y2, cx, cy);
      case 'c':
        final double x1 = cx + nextNumber();
        final double y1 = cy + nextNumber();
        final double x2 = cx + nextNumber();
        final double y2 = cy + nextNumber();
        cx += nextNumber();
        cy += nextNumber();
        path.cubicTo(x1, y1, x2, y2, cx, cy);
      case 'Q':
        final double x1 = nextNumber();
        final double y1 = nextNumber();
        cx = nextNumber();
        cy = nextNumber();
        path.quadraticBezierTo(x1, y1, cx, cy);
      case 'q':
        final double x1 = cx + nextNumber();
        final double y1 = cy + nextNumber();
        cx += nextNumber();
        cy += nextNumber();
        path.quadraticBezierTo(x1, y1, cx, cy);
      case 'A':
      case 'a':
        final bool isRelative = command == 'a';
        final double rx = nextNumber();
        final double ry = nextNumber();
        final double rotation = nextNumber();
        final bool largeArc = nextNumber() != 0;
        final bool sweep = nextNumber() != 0;
        final double nx = isRelative ? cx + nextNumber() : nextNumber();
        final double ny = isRelative ? cy + nextNumber() : nextNumber();
        path.arcToPoint(
          Offset(nx, ny),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: largeArc,
          clockwise: sweep,
        );
        cx = nx;
        cy = ny;
      case 'Z':
      case 'z':
        path.close();
        cx = startX;
        cy = startY;
      default:
        index++;
    }
  }

  return path;
}

/// Converts degrees to radians.
double piDegreesToRadians(double degrees) => degrees * (math.pi / 180.0);
