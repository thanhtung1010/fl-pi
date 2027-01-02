import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import 'pi_geo_constants.dart';
import 'pi_geo_utils.dart';

/// Multi-level cascading selector backed by [PiOverlay] that displays side-by-side
/// hierarchy columns.
class PiCascader extends StatefulWidget {
  /// Creates a multi-level cascading selector.
  const PiCascader({
    super.key,
    required this.options,
    required this.valuePath,
    required this.onChanged,
    this.label,
    this.placeholder,
    this.separator = ' / ',
    this.allowClear = false,
    this.loading = false,
    this.size = PiInputSize.md,
    this.disabled = false,
  });

  /// Top-level cascading option tree.
  final List<PiCascaderOption> options;

  /// Currently selected value path from root to leaf.
  final List<String> valuePath;

  /// Callback invoked when a leaf option is chosen or selection is cleared.
  final ValueChanged<List<String>> onChanged;

  /// Optional field label rendered above the trigger.
  final String? label;

  /// Placeholder text shown when [valuePath] is empty; defaults to
  /// [PiLocalizations.geoCascaderPlaceholder].
  final String? placeholder;

  /// Delimiter joining selected hierarchy labels in the trigger.
  final String separator;

  /// Whether a clear button is shown when a selection exists.
  final bool allowClear;

  /// Whether cascading options are currently loading.
  final bool loading;

  /// Control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Whether the selector ignores interaction.
  final bool disabled;

  @override
  State<PiCascader> createState() => _PiCascaderState();
}

class _PiCascaderState extends State<PiCascader> {
  bool _open = false;
  bool _hovered = false;
  List<String> _draftPath = <String>[];

  @override
  void initState() {
    super.initState();
    _draftPath = List<String>.from(widget.valuePath);
  }

  @override
  void didUpdateWidget(PiCascader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.valuePath != widget.valuePath) {
      _draftPath = List<String>.from(widget.valuePath);
    }
  }

  String _displayPath() {
    if (widget.valuePath.isEmpty) {
      return '';
    }
    final List<String> labels = <String>[];
    List<PiCascaderOption> level = widget.options;
    for (final String code in widget.valuePath) {
      final PiCascaderOption? match = level
          .where((PiCascaderOption o) => o.value == code)
          .cast<PiCascaderOption?>()
          .firstOrNull;
      if (match == null) {
        break;
      }
      labels.add(match.label);
      level = match.children;
    }
    return labels.join(widget.separator);
  }

  List<List<PiCascaderOption>> _columns() {
    final List<List<PiCascaderOption>> cols = <List<PiCascaderOption>>[
      widget.options,
    ];
    List<PiCascaderOption> current = widget.options;
    for (final String selectedVal in _draftPath) {
      final PiCascaderOption? match = current
          .where((PiCascaderOption o) => o.value == selectedVal)
          .cast<PiCascaderOption?>()
          .firstOrNull;
      if (match == null || match.children.isEmpty) {
        break;
      }
      cols.add(match.children);
      current = match.children;
    }
    return cols;
  }

  void _selectAtColumn(int colIndex, PiCascaderOption option) {
    if (option.disabled) {
      return;
    }
    final List<String> next = <String>[
      ..._draftPath.take(colIndex),
      option.value,
    ];
    setState(() => _draftPath = next);
    if (option.children.isEmpty) {
      widget.onChanged(next);
      setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final String resolvedPlaceholder =
        widget.placeholder ?? l10n.geoCascaderPlaceholder;
    final String display = _displayPath();

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final Widget trigger = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : (widget.loading
                ? SystemMouseCursors.wait
                : SystemMouseCursors.click),
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.disabled || widget.loading
            ? null
            : () => setState(() {
                _open = !_open;
                _draftPath = List<String>.from(widget.valuePath);
              }),
        child: AnimatedContainer(
          duration: theme.motion.resolved(context).fast,
          curve: PiMotion.easeStandard,
          constraints: BoxConstraints(minHeight: height, maxHeight: height),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: PiSpacing.md),
          decoration: BoxDecoration(
            color: widget.disabled ? c.bgDisabled : c.surface,
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: Border.all(
              color: widget.disabled
                  ? c.border
                  : (_open
                        ? c.primary
                        : (_hovered ? c.borderHover : c.borderStrong)),
              width: theme.borders.thin,
            ),
            boxShadow: _open && !widget.disabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: c.primary.withValues(alpha: 0.22),
                      spreadRadius: 2,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              PiIcon(PiIcons.mapPin, size: 15, color: c.textMuted),
              const SizedBox(width: PiSpacing.sm),
              Expanded(
                child: Text(
                  display.isNotEmpty ? display : resolvedPlaceholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.body.copyWith(
                    fontSize: 13.5,
                    color: display.isNotEmpty ? c.text : c.textMuted,
                  ),
                ),
              ),
              if (widget.allowClear &&
                  display.isNotEmpty &&
                  !widget.disabled) ...<Widget>[
                const SizedBox(width: PiSpacing.xs),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _draftPath = <String>[];
                        _open = false;
                      });
                      widget.onChanged(const <String>[]);
                    },
                    child: PiIcon(
                      PiIcons.error,
                      size: 14,
                      color: c.textMuted,
                      semanticLabel: l10n.selectClearSelection,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: PiSpacing.sm),
              AnimatedRotation(
                duration: theme.motion.fast,
                curve: theme.motion.easeOut,
                turns: _open ? 0.5 : 0.0,
                child: PiIcon(
                  PiIcons.chevronDown,
                  size: 15,
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Text(
            widget.label!,
            style: theme.typography.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
          SizedBox(height: theme.spacing(1.5)),
        ],
        PiOverlay(
          open: _open,
          onDismiss: () => setState(() => _open = false),
          placement: PiOverlayPlacement.bottomStart,
          offset: 6,
          overlayBuilder:
              (BuildContext overlayContext, PiOverlayPlacement resolved) {
                final PiTheme t = overlayContext.piTheme;
                final PiColorPalette oc = t.colors;
                final List<List<PiCascaderOption>> cols = _columns();

                return Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: oc.surface,
                    borderRadius: BorderRadius.circular(t.radii.lg),
                    border: Border.all(
                      color: oc.borderStrong,
                      width: t.borders.thin,
                    ),
                    boxShadow: t.shadows.lg,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (
                        int colIdx = 0;
                        colIdx < cols.length;
                        colIdx++
                      ) ...<Widget>[
                        SizedBox(
                          width: 184,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (final PiCascaderOption opt in cols[colIdx])
                                  _buildOption(
                                    theme: t,
                                    option: opt,
                                    selected:
                                        colIdx < _draftPath.length &&
                                        _draftPath[colIdx] == opt.value,
                                    onTap: () => _selectAtColumn(colIdx, opt),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (colIdx < cols.length - 1)
                          Container(width: t.borders.thin, color: oc.border),
                      ],
                    ],
                  ),
                );
              },
          child: trigger,
        ),
      ],
    );
  }

  Widget _buildOption({
    required PiTheme theme,
    required PiCascaderOption option,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final PiColorPalette c = theme.colors;
    return MouseRegion(
      cursor: option.disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: option.disabled ? null : onTap,
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? c.bgSelected : c.surface.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(theme.radii.sm),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.body.copyWith(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: option.disabled
                        ? c.textDisabled
                        : (selected ? c.primary : c.text),
                  ),
                ),
              ),
              if (option.children.isNotEmpty)
                PiIcon(
                  PiIcons.chevronRight,
                  size: 13,
                  color: selected ? c.primary : c.textMuted,
                )
              else if (selected)
                PiIcon(PiIcons.check, size: 13, color: c.primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vietnamese 2-tier cascading address picker mirroring `@ng-pi/geo`
/// `PiAddress` (Province/City -> Ward/Commune + Street line + live formatted
/// address readout).
class PiAddressPicker extends StatelessWidget {
  /// Creates a 2-tier Vietnamese address picker.
  const PiAddressPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.provinces,
    this.locale,
    this.showStreet = true,
    this.showFormattedPreview = true,
    this.disabled = false,
  });

  /// Current structured address value.
  final PiAddressValue value;

  /// Callback invoked whenever province, ward, or street changes.
  final ValueChanged<PiAddressValue> onChanged;

  /// Optional province catalog to populate dropdown options; defaults to all
  /// 34 post-2025 Vietnam provinces in [piVnNewProvinces].
  final List<PiVnProvince>? provinces;

  /// Optional explicit locale override; when `null`, follows an enclosing
  /// [PiLocalizations] delegate if present, otherwise defaults to
  /// [PiGeoLocale.vi].
  final PiGeoLocale? locale;

  /// Whether the street detail input is shown.
  final bool showStreet;

  /// Whether the formatted address preview banner is rendered below inputs.
  final bool showFormattedPreview;

  /// Whether all inputs are disabled.
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations? ambientL10n = PiLocalizations.maybeOf(context);
    final PiGeoLocale effectiveLocale =
        locale ??
        (ambientL10n != null
            ? (ambientL10n.isVietnamese ? PiGeoLocale.vi : PiGeoLocale.en)
            : PiGeoLocale.vi);
    final PiLocalizations l10n = effectiveLocale == PiGeoLocale.vi
        ? PiLocalizations.vi
        : PiLocalizations.en;
    final List<PiVnProvince> activeProvinces = provinces ?? piVnNewProvinces;
    final PiVnProvince? selectedProvince = findPiVnProvince(
      value.provinceCode,
      provinces: activeProvinces,
    );

    final List<PiSelectOption<String>> provinceOptions = activeProvinces
        .map(
          (PiVnProvince p) => PiSelectOption<String>(
            value: p.code,
            label: effectiveLocale == PiGeoLocale.vi ? p.name : p.nameEn,
            group: effectiveLocale == PiGeoLocale.vi
                ? p.region.nameVi
                : p.region.nameEn,
          ),
        )
        .toList(growable: false);

    final List<PiSelectOption<String>> wardOptions =
        (selectedProvince?.wards ?? const <PiVnWard>[])
            .map(
              (PiVnWard w) => PiSelectOption<String>(
                value: w.code,
                label: effectiveLocale == PiGeoLocale.vi ? w.name : w.nameEn,
              ),
            )
            .toList(growable: false);

    final String formatted = formatPiAddressValue(
      value,
      locale: effectiveLocale,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SizedBox(
              width: 260,
              child: PiSelect<String>(
                label: l10n.geoProvinceLabel,
                placeholder: l10n.geoProvincePlaceholder,
                searchable: true,
                allowClear: true,
                disabled: disabled,
                value: value.provinceCode,
                options: provinceOptions,
                onChanged: (String? code) {
                  final PiVnProvince? nextProv = findPiVnProvince(
                    code,
                    provinces: activeProvinces,
                  );
                  onChanged(
                    PiAddressValue(
                      countryCode: value.countryCode,
                      provinceCode: nextProv?.code,
                      provinceName: nextProv == null
                          ? null
                          : (effectiveLocale == PiGeoLocale.vi
                                ? nextProv.name
                                : nextProv.nameEn),
                      street: value.street,
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: 260,
              child: PiSelect<String>(
                label: l10n.geoWardLabel,
                placeholder: selectedProvince == null
                    ? l10n.geoSelectProvinceFirst
                    : l10n.geoWardPlaceholder,
                searchable: true,
                allowClear: true,
                disabled: disabled || selectedProvince == null,
                value: value.wardCode,
                options: wardOptions,
                onChanged: (String? wardCode) {
                  final PiVnWard? nextWard = selectedProvince?.wards
                      .where((PiVnWard w) => w.code == wardCode)
                      .cast<PiVnWard?>()
                      .firstOrNull;
                  onChanged(
                    value.copyWith(
                      wardCode: nextWard?.code,
                      wardName: nextWard == null
                          ? null
                          : (effectiveLocale == PiGeoLocale.vi
                                ? nextWard.name
                                : nextWard.nameEn),
                      clearWard: nextWard == null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        if (showStreet) ...<Widget>[
          SizedBox(height: theme.spacing(3)),
          PiInput(
            label: l10n.geoStreetLabel,
            placeholder: l10n.geoStreetPlaceholder,
            initialValue: value.street,
            prefixIcon: PiIcons.home,
            allowClear: true,
            disabled: disabled,
            onChanged: (String text) => onChanged(value.copyWith(street: text)),
          ),
        ],
        if (showFormattedPreview && formatted.isNotEmpty) ...<Widget>[
          SizedBox(height: theme.spacing(3)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(color: c.border, width: theme.borders.thin),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: <Widget>[
                  PiIcon(PiIcons.mapPin, size: 15, color: c.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatted,
                      style: theme.typography.caption.copyWith(
                        fontSize: 12.5,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
