import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_qr_constants.dart';
import 'pi_qr_utils.dart';

/// Pure-Flutter QR code renderer using [CustomPainter].
///
/// Renders rounded modules in [PiPreset.modern] and crisp square modules in
/// [PiPreset.pixel], supports L/M/Q/H error correction, quiet zone, center
/// logo/badge slot (auto-upgrading ECC to High), and status overlays.
class PiQr extends StatefulWidget {
  /// Creates a [PiQr].
  const PiQr({
    super.key,
    required this.value,
    this.size = PiQrConstants.defaultSize,
    this.errorCorrection = PiQrErrorCorrection.medium,
    this.quietZone = PiQrConstants.defaultQuietZone,
    this.foregroundColor,
    this.backgroundColor,
    this.centerBadge,
    this.bordered = true,
    this.status = PiQrStatus.active,
    this.onRefresh,
    this.expiredText = 'QR code expired',
    this.refreshText = 'Refresh',
    this.scannedText = 'Scanned',
    this.loadingText = 'Generating',
    this.semanticLabel = 'QR code',
  });

  /// Current value represented by this control or item.
  final String value;

  /// Visual control size variant.
  final double size;

  /// The error correction configuration value.
  final PiQrErrorCorrection errorCorrection;

  /// The quiet zone configuration value.
  final int quietZone;

  /// The foreground color configuration value.
  final Color? foregroundColor;

  /// Optional background color override.
  final Color? backgroundColor;

  /// The center badge configuration value.
  final Widget? centerBadge;

  /// Whether bordered is enabled.
  final bool bordered;

  /// Current semantic status state.
  final PiQrStatus status;

  /// Callback invoked when refresh occurs.
  final VoidCallback? onRefresh;

  /// The expired text configuration value.
  final String expiredText;

  /// The refresh text configuration value.
  final String refreshText;

  /// The scanned text configuration value.
  final String scannedText;

  /// The loading text configuration value.
  final String loadingText;

  /// Accessibility label announced by screen readers.
  final String semanticLabel;

  @override
  State<PiQr> createState() => _PiQrState();
}

class _PiQrState extends State<PiQr> {
  late PiQrErrorCorrection _cachedEcc;
  late String _cachedValue;
  late PiQrMatrix _matrix;

  PiQrErrorCorrection get _effectiveEcc => widget.centerBadge != null
      ? PiQrErrorCorrection.high
      : widget.errorCorrection;

  @override
  void initState() {
    super.initState();
    _cachedValue = widget.value;
    _cachedEcc = _effectiveEcc;
    _matrix = encodePiQrMatrix(_cachedValue, errorCorrection: _cachedEcc);
  }

  @override
  void didUpdateWidget(PiQr oldWidget) {
    super.didUpdateWidget(oldWidget);
    final PiQrErrorCorrection nextEcc = _effectiveEcc;
    if (widget.value != _cachedValue || nextEcc != _cachedEcc) {
      _cachedValue = widget.value;
      _cachedEcc = nextEcc;
      _matrix = encodePiQrMatrix(_cachedValue, errorCorrection: _cachedEcc);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final double safeSize = math.max(
      PiQrConstants.minSize.toDouble(),
      widget.size,
    );
    final Color fg = widget.foregroundColor ?? c.text;
    final Color bg = widget.backgroundColor ?? c.surface;

    final double badgeBoxSize = (safeSize * 0.24).clamp(28.0, safeSize * 0.32);

    final Widget qrCanvas = RepaintBoundary(
      child: SizedBox(
        width: safeSize,
        height: safeSize,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _PiQrPainter(
                  value: widget.value,
                  errorCorrection: _cachedEcc,
                  matrix: _matrix,
                  quietZone: math.max(0, widget.quietZone),
                  foreground: fg,
                  background: bg,
                  roundedModules: !theme.isPixel,
                ),
              ),
            ),
            if (widget.centerBadge != null)
              Container(
                width: badgeBoxSize,
                height: badgeBoxSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(theme.radii.md),
                  border: Border.all(
                    color: c.border,
                    width: theme.borders.thin,
                  ),
                  boxShadow: theme.shadows.sm,
                ),
                child: widget.centerBadge,
              ),
            if (widget.status != PiQrStatus.active)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(theme.radii.sm),
                  ),
                  child: Center(child: _buildStatusOverlay(theme)),
                ),
              ),
          ],
        ),
      ),
    );

    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(theme.radii.lg),
          border: widget.bordered
              ? Border.all(
                  color: theme.isPixel ? c.borderStrong : c.border,
                  width: theme.borders.thin,
                )
              : null,
          boxShadow: widget.bordered ? theme.shadows.sm : const <BoxShadow>[],
        ),
        child: Padding(
          padding: EdgeInsets.all(widget.bordered ? 12 : 0),
          child: qrCanvas,
        ),
      ),
    );
  }

  Widget _buildStatusOverlay(PiTheme theme) {
    final PiColorPalette c = theme.colors;
    return switch (widget.status) {
      PiQrStatus.loading => PiSpinner(
        size: PiSpinnerSize.md,
        tip: widget.loadingText,
      ),
      PiQrStatus.scanned => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.successBg,
              borderRadius: BorderRadius.circular(
                theme.isPixel ? 0 : theme.radii.full,
              ),
              border: Border.all(
                color: c.successBorder,
                width: theme.borders.thin,
              ),
            ),
            child: PiIcon(PiIcons.check, size: 18, color: c.success),
          ),
          const SizedBox(height: 6),
          Text(
            widget.scannedText,
            style: theme.typography.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
        ],
      ),
      PiQrStatus.expired => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            widget.expiredText,
            style: theme.typography.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          PiButton(
            label: widget.refreshText,
            size: PiButtonSize.sm,
            leadingIcon: const PiIcon(PiIcons.refresh),
            disabled: widget.onRefresh == null,
            onPressed: widget.onRefresh,
          ),
        ],
      ),
      PiQrStatus.active => const SizedBox.shrink(),
    };
  }
}

class _PiQrPainter extends CustomPainter {
  const _PiQrPainter({
    required this.value,
    required this.errorCorrection,
    required this.matrix,
    required this.quietZone,
    required this.foreground,
    required this.background,
    required this.roundedModules,
  });

  final String value;
  final PiQrErrorCorrection errorCorrection;
  final PiQrMatrix matrix;
  final int quietZone;
  final Color foreground;
  final Color background;
  final bool roundedModules;

  bool _isFinderModule(int r, int c, int n) {
    final bool topLeft = r < 7 && c < 7;
    final bool topRight = r < 7 && c >= n - 7;
    final bool bottomLeft = r >= n - 7 && c < 7;
    return topLeft || topRight || bottomLeft;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bgPaint = Paint()..color = background;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final int n = matrix.size;
    final int totalModules = n + quietZone * 2;
    final double cell = size.width / totalModules;
    final Paint fgPaint = Paint()
      ..color = foreground
      ..isAntiAlias = roundedModules;

    final Radius moduleRadius = roundedModules
        ? Radius.circular(cell * 0.34)
        : Radius.zero;

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (!matrix.modules[r][c]) {
          continue;
        }
        final double left = (c + quietZone) * cell;
        final double top = (r + quietZone) * cell;
        if (roundedModules && !_isFinderModule(r, c, n)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                left + cell * 0.06,
                top + cell * 0.06,
                cell * 0.88,
                cell * 0.88,
              ),
              moduleRadius,
            ),
            fgPaint,
          );
        } else {
          canvas.drawRect(
            Rect.fromLTWH(left, top, cell + 0.15, cell + 0.15),
            fgPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PiQrPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.errorCorrection != errorCorrection ||
        oldDelegate.matrix.version != matrix.version ||
        oldDelegate.matrix.size != matrix.size ||
        oldDelegate.quietZone != quietZone ||
        oldDelegate.foreground != foreground ||
        oldDelegate.background != background ||
        oldDelegate.roundedModules != roundedModules;
  }
}
