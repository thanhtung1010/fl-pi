import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import 'pi_geo_constants.dart';
import 'pi_geo_utils.dart';

/// Interactive Vietnam coordinate & region preview card allowing users to
/// filter by region, select preset hubs, or click directly on the vector map
/// canvas to inspect and adjust coordinates.
class PiGeoPicker extends StatefulWidget {
  /// Creates an interactive coordinate and region picker.
  const PiGeoPicker({
    super.key,
    required this.coordinate,
    required this.onCoordinateChanged,
    this.provinces,
    this.locale,
    this.height = 240,
  });

  /// Currently selected geographic coordinate.
  final PiGeoCoordinate coordinate;

  /// Callback invoked when the coordinate changes via click, hub button, or input.
  final ValueChanged<PiGeoCoordinate> onCoordinateChanged;

  /// Optional province hubs plotted on the map canvas; defaults to all 34
  /// post-2025 Vietnam provinces in [piVnNewProvinces].
  final List<PiVnProvince>? provinces;

  /// Optional explicit locale override; when `null`, follows [PiLocalizations].
  final PiGeoLocale? locale;

  /// Height of the interactive map canvas in logical pixels.
  final double height;

  @override
  State<PiGeoPicker> createState() => _PiGeoPickerState();
}

class _PiGeoPickerState extends State<PiGeoPicker> {
  PiVnRegion? _regionFilter;
  String? _selectedCode;

  List<PiVnProvince> get _visibleProvinces {
    final List<PiVnProvince> source = widget.provinces ?? piVnNewProvinces;
    if (_regionFilter == null) {
      return source;
    }
    return source
        .where((PiVnProvince p) => p.region == _regionFilter)
        .toList(growable: false);
  }

  void _selectProvince(PiVnProvince province) {
    setState(() => _selectedCode = province.code);
    widget.onCoordinateChanged(province.coordinate);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations ambientL10n = PiLocalizations.of(context);
    final PiGeoLocale effectiveLocale =
        widget.locale ??
        (ambientL10n.isVietnamese ? PiGeoLocale.vi : PiGeoLocale.en);
    final PiLocalizations l10n = effectiveLocale == PiGeoLocale.vi
        ? PiLocalizations.vi
        : PiLocalizations.en;
    final List<PiVnProvince> visible = _visibleProvinces;

    return PiCard(
      title: l10n.geoPickerTitle,
      extra: PiBadge(
        label: formatPiCoordinate(widget.coordinate),
        variant: PiBadgeVariant.primary,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Region filter bar
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              PiButton(
                label: l10n.geoAllRegions,
                size: PiButtonSize.sm,
                variant: _regionFilter == null
                    ? PiButtonVariant.primary
                    : PiButtonVariant.outline,
                onPressed: () => setState(() => _regionFilter = null),
              ),
              for (final PiVnRegion region in PiVnRegion.values)
                PiButton(
                  label: effectiveLocale == PiGeoLocale.vi
                      ? region.nameVi
                      : region.nameEn,
                  size: PiButtonSize.sm,
                  variant: _regionFilter == region
                      ? PiButtonVariant.primary
                      : PiButtonVariant.outline,
                  onPressed: () => setState(() => _regionFilter = region),
                ),
            ],
          ),
          SizedBox(height: theme.spacing(3)),
          // Interactive vector map canvas
          ClipRRect(
            borderRadius: BorderRadius.circular(theme.radii.md),
            child: LayoutBuilder(
              builder: (BuildContext ctx, BoxConstraints constraints) {
                final double mapWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 320;
                final Size canvasSize = Size(mapWidth, widget.height);
                final Offset activePos = projectPiGeoCoordinate(
                  widget.coordinate,
                  canvasSize,
                );

                return MouseRegion(
                  cursor: SystemMouseCursors.precise,
                  child: GestureDetector(
                    onTapDown: (TapDownDetails details) {
                      setState(() => _selectedCode = null);
                      widget.onCoordinateChanged(
                        unprojectPiGeoOffset(details.localPosition, canvasSize),
                      );
                    },
                    child: Container(
                      width: mapWidth,
                      height: widget.height,
                      decoration: BoxDecoration(
                        color: c.bgSubtle,
                        borderRadius: BorderRadius.circular(theme.radii.md),
                        border: Border.all(
                          color: theme.isPixel ? c.borderStrong : c.border,
                          width: theme.borders.thin,
                        ),
                      ),
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _PiGeoGridPainter(
                                gridColor: c.border,
                                accentColor: c.primary.withValues(alpha: 0.22),
                                activeOffset: activePos,
                              ),
                            ),
                          ),
                          // City hub pins
                          for (final PiVnProvince p in visible)
                            _buildCityPin(
                              theme: theme,
                              province: p,
                              position: projectPiGeoCoordinate(
                                p.coordinate,
                                canvasSize,
                              ),
                              isSelected: _selectedCode == p.code,
                            ),
                          // Active coordinate pin
                          Positioned(
                            left: activePos.dx - 10,
                            top: activePos.dy - 10,
                            child: IgnorePointer(
                              child: Container(
                                width: 20,
                                height: 20,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  borderRadius: BorderRadius.circular(
                                    theme.isPixel ? 0 : theme.radii.full,
                                  ),
                                  border: Border.all(
                                    color: c.surface,
                                    width: 2,
                                  ),
                                  boxShadow: theme.shadows.sm,
                                ),
                                child: PiIcon(
                                  PiIcons.mapPin,
                                  size: 11,
                                  color: c.primaryFg,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            bottom: 8,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.surface.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(
                                  theme.radii.sm,
                                ),
                                border: Border.all(
                                  color: c.border,
                                  width: theme.borders.thin,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Text(
                                  l10n.geoMapHint,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 11,
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: theme.spacing(3)),
          // Quick hub selector + fine coordinate inputs
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final PiVnProvince p in visible)
                PiButton(
                  label: effectiveLocale == PiGeoLocale.vi ? p.name : p.nameEn,
                  size: PiButtonSize.sm,
                  leadingIcon: const PiIcon(PiIcons.mapPin),
                  variant: _selectedCode == p.code
                      ? PiButtonVariant.secondary
                      : PiButtonVariant.ghost,
                  onPressed: () => _selectProvince(p),
                ),
            ],
          ),
          SizedBox(height: theme.spacing(3)),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              SizedBox(
                width: 180,
                child: PiInputNumber(
                  label: l10n.geoLatitude,
                  value: widget.coordinate.latitude,
                  min: PiGeoBounds.minLat,
                  max: PiGeoBounds.maxLat,
                  step: 0.1,
                  precision: 4,
                  size: PiInputSize.sm,
                  onChanged: (double lat) => widget.onCoordinateChanged(
                    PiGeoCoordinate(
                      latitude: lat,
                      longitude: widget.coordinate.longitude,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: PiInputNumber(
                  label: l10n.geoLongitude,
                  value: widget.coordinate.longitude,
                  min: PiGeoBounds.minLng,
                  max: PiGeoBounds.maxLng,
                  step: 0.1,
                  precision: 4,
                  size: PiInputSize.sm,
                  onChanged: (double lng) => widget.onCoordinateChanged(
                    PiGeoCoordinate(
                      latitude: widget.coordinate.latitude,
                      longitude: lng,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCityPin({
    required PiTheme theme,
    required PiVnProvince province,
    required Offset position,
    required bool isSelected,
  }) {
    final PiColorPalette c = theme.colors;
    final bool showLabel =
        isSelected ||
        _visibleProvinces.length <= 10 ||
        const <String>{
          '01',
          '31',
          '46',
          '48',
          '79',
          '92',
        }.contains(province.code);
    return Positioned(
      left: position.dx - 6,
      top: position.dy - 6,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _selectProvince(province),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isSelected ? c.primary : c.surface,
                  borderRadius: BorderRadius.circular(
                    theme.isPixel ? 0 : theme.radii.full,
                  ),
                  border: Border.all(color: c.primary, width: 2),
                ),
              ),
              if (showLabel) ...<Widget>[
                const SizedBox(width: 4),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(theme.radii.xs),
                    border: Border.all(
                      color: isSelected ? c.primary : c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    child: Text(
                      province.nameEn,
                      style: theme.typography.caption.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? c.primary : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PiGeoGridPainter extends CustomPainter {
  const _PiGeoGridPainter({
    required this.gridColor,
    required this.accentColor,
    required this.activeOffset,
  });

  final Color gridColor;
  final Color accentColor;
  final Offset activeOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    const double step = 28;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle crosshair on active coordinate
    final Paint crossPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(activeOffset.dx, 0),
      Offset(activeOffset.dx, size.height),
      crossPaint,
    );
    canvas.drawLine(
      Offset(0, activeOffset.dy),
      Offset(size.width, activeOffset.dy),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(_PiGeoGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.activeOffset != activeOffset;
}
