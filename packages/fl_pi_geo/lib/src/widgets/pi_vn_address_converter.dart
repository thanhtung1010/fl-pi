import 'dart:async';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/vn_admin_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';

/// Interactive legacy 3-tier (`Province / District / Ward`) to post-2025 2-tier
/// (`Province / Ward`) Vietnamese address converter widget mirroring
/// `@ng-pi/geo` `PiVnAddressConverter`.
///
/// Backed by the complete real 63-province legacy hierarchy (696 districts,
/// 10,035 wards) and all 10,035 post-2025 administrative reform merger
/// mappings. Displays a live conversion status banner with administrative codes,
/// merger/split notes, clipboard copy action, and an optional `Apply to Address`
/// action callback.
class PiVnAddressConverter extends StatefulWidget {
  /// Creates a Vietnam legacy 3-tier to post-2025 2-tier address converter.
  const PiVnAddressConverter({
    super.key,
    this.initialOldPath = const <String>['79', '760', '26740'],
    this.initialStreet = '',
    this.locale,
    this.size = PiInputSize.md,
    this.showStreet = true,
    this.showCopyButton = true,
    this.showApplyButton = true,
    this.disabled = false,
    this.readOnly = false,
    this.onConverted,
    this.onConvertResult,
    this.onApplied,
  });

  /// Optional initial legacy 3-tier code path `[oldProvinceCode,
  /// oldDistrictCode, oldWardCode]`.
  final List<String> initialOldPath;

  /// Optional initial street / house number string.
  final String initialStreet;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations]
  /// (falling back to [PiGeoLocale.vi] when no delegate is registered).
  final PiGeoLocale? locale;

  /// Density-scaled control height variant for dropdowns and street field.
  final PiInputSize size;

  /// Whether a street / house number input is displayed.
  final bool showStreet;

  /// Whether a clipboard copy button is rendered inside the matched result
  /// banner.
  final bool showCopyButton;

  /// Whether an `Apply to Address` action button is rendered when [onApplied]
  /// is supplied.
  final bool showApplyButton;

  /// Whether all controls ignore user interaction.
  final bool disabled;

  /// Whether controls are read-only while maintaining standard text contrast.
  final bool readOnly;

  /// Callback invoked with the converted [PiAddressValue] when a match occurs.
  final ValueChanged<PiAddressValue>? onConverted;

  /// Optional callback invoked with the full [PiVnConvertResult] (matched or
  /// unmatched).
  final ValueChanged<PiVnConvertResult>? onConvertResult;

  /// Optional callback invoked when the user taps `Apply to Address`.
  final ValueChanged<PiAddressValue>? onApplied;

  @override
  State<PiVnAddressConverter> createState() => _PiVnAddressConverterState();
}

class _PiVnAddressConverterState extends State<PiVnAddressConverter> {
  late final TextEditingController _streetController;
  String? _oldProvinceCode;
  String? _oldDistrictCode;
  String? _oldWardCode;
  bool _copied = false;
  Timer? _copyTimer;

  bool get _selectDisabled => widget.disabled || widget.readOnly;

  @override
  void initState() {
    super.initState();
    _streetController = TextEditingController(text: widget.initialStreet);
    if (widget.initialOldPath.isNotEmpty) {
      _oldProvinceCode = widget.initialOldPath[0];
    }
    if (widget.initialOldPath.length > 1) {
      _oldDistrictCode = widget.initialOldPath[1];
    }
    if (widget.initialOldPath.length > 2) {
      _oldWardCode = widget.initialOldPath[2];
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _streetController.dispose();
    super.dispose();
  }

  PiVnConvertResult? _computeResult(PiGeoLocale locale) {
    final String? p = _oldProvinceCode;
    final String? d = _oldDistrictCode;
    final String? w = _oldWardCode;
    if (p == null ||
        p.isEmpty ||
        d == null ||
        d.isEmpty ||
        w == null ||
        w.isEmpty) {
      return null;
    }
    return convertPiVnOldToNew(
      oldProvinceCode: p,
      oldDistrictCode: d,
      oldWardCode: w,
      street: _streetController.text,
      locale: locale,
    );
  }

  void _notifyConversion(PiGeoLocale locale) {
    final PiVnConvertResult? result = _computeResult(locale);
    if (result == null) {
      return;
    }
    widget.onConvertResult?.call(result);
    final PiAddressValue? mapped = result.toAddressValue();
    if (mapped != null) {
      widget.onConverted?.call(mapped);
    }
  }

  void _copyFormatted(String formatted) {
    if (formatted.isEmpty) {
      return;
    }
    unawaited(Clipboard.setData(ClipboardData(text: formatted)));
    _copyTimer?.cancel();
    setState(() => _copied = true);
    _copyTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiGeoLocale effectiveLocale = resolvePiGeoLocale(
      context,
      override: widget.locale,
      fallback: PiGeoLocale.vi,
    );
    final PiLocalizations l10n = effectiveLocale == PiGeoLocale.vi
        ? PiLocalizations.vi
        : PiLocalizations.en;

    final List<PiSelectOption<String>> provinceOptions = piVnOldProvincesIndex
        .entries
        .map(
          (MapEntry<String, String> entry) =>
              PiSelectOption<String>(value: entry.key, label: entry.value),
        )
        .toList(growable: false);

    final List<PiVnOldDistrict> districts = _oldProvinceCode != null
        ? getPiVnOldDistricts(_oldProvinceCode!)
        : const <PiVnOldDistrict>[];
    final List<PiSelectOption<String>> districtOptions = districts
        .map(
          (PiVnOldDistrict d) =>
              PiSelectOption<String>(value: d.code, label: d.name),
        )
        .toList(growable: false);

    final List<PiVnOldWard> wards = _oldDistrictCode != null
        ? getPiVnOldWards(_oldDistrictCode!)
        : const <PiVnOldWard>[];
    final List<PiSelectOption<String>> wardOptions = wards
        .map(
          (PiVnOldWard w) =>
              PiSelectOption<String>(value: w.code, label: w.name),
        )
        .toList(growable: false);

    final PiVnConvertResult? result = _computeResult(effectiveLocale);
    final PiAddressValue? mappedValue = result?.toAddressValue();
    final String formattedNew = mappedValue != null
        ? formatPiAddressValue(mappedValue, locale: effectiveLocale)
        : '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Legacy 3-tier selector grid
        LayoutBuilder(
          builder: (BuildContext ctx, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 680;
            final Widget provinceSelect = PiSelect<String>(
              label: PiGeoStrings.text(effectiveLocale, 'oldProvinceLabel'),
              placeholder: PiGeoStrings.text(
                effectiveLocale,
                'oldProvincePlaceholder',
              ),
              searchable: true,
              allowClear: true,
              size: widget.size,
              disabled: _selectDisabled,
              value: _oldProvinceCode,
              options: provinceOptions,
              onChanged: (String? code) {
                setState(() {
                  _oldProvinceCode = code;
                  _oldDistrictCode = null;
                  _oldWardCode = null;
                  _copied = false;
                });
              },
            );

            final Widget districtSelect = PiSelect<String>(
              label: PiGeoStrings.text(effectiveLocale, 'oldDistrictLabel'),
              placeholder: _oldProvinceCode == null
                  ? l10n.geoSelectProvinceFirst
                  : PiGeoStrings.text(
                      effectiveLocale,
                      'oldDistrictPlaceholder',
                    ),
              searchable: true,
              allowClear: true,
              size: widget.size,
              disabled: _selectDisabled || _oldProvinceCode == null,
              value: _oldDistrictCode,
              options: districtOptions,
              onChanged: (String? code) {
                setState(() {
                  _oldDistrictCode = code;
                  _oldWardCode = null;
                  _copied = false;
                });
              },
            );

            final Widget wardSelect = PiSelect<String>(
              label: PiGeoStrings.text(effectiveLocale, 'oldWardLabel'),
              placeholder: _oldDistrictCode == null
                  ? PiGeoStrings.text(effectiveLocale, 'selectDistrictFirst')
                  : PiGeoStrings.text(effectiveLocale, 'oldWardPlaceholder'),
              searchable: true,
              allowClear: true,
              size: widget.size,
              disabled: _selectDisabled || _oldDistrictCode == null,
              value: _oldWardCode,
              options: wardOptions,
              onChanged: (String? code) {
                setState(() {
                  _oldWardCode = code;
                  _copied = false;
                });
                _notifyConversion(effectiveLocale);
              },
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: provinceSelect),
                  SizedBox(width: theme.spacing(3)),
                  Expanded(child: districtSelect),
                  SizedBox(width: theme.spacing(3)),
                  Expanded(child: wardSelect),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                provinceSelect,
                SizedBox(height: theme.spacing(3)),
                districtSelect,
                SizedBox(height: theme.spacing(3)),
                wardSelect,
              ],
            );
          },
        ),
        if (widget.showStreet) ...<Widget>[
          SizedBox(height: theme.spacing(3)),
          PiInput(
            controller: _streetController,
            label: l10n.geoStreetLabel,
            placeholder: l10n.geoStreetPlaceholder,
            prefixIcon: PiIcons.home,
            size: widget.size,
            allowClear: true,
            disabled: widget.disabled,
            readOnly: widget.readOnly,
            onChanged: (_) {
              setState(() => _copied = false);
              _notifyConversion(effectiveLocale);
            },
          ),
        ],
        SizedBox(height: theme.spacing(3)),
        _buildStatusBanner(
          theme: theme,
          c: c,
          effectiveLocale: effectiveLocale,
          result: result,
          mappedValue: mappedValue,
          formattedNew: formattedNew,
        ),
      ],
    );
  }

  Widget _buildStatusBanner({
    required PiTheme theme,
    required PiColorPalette c,
    required PiGeoLocale effectiveLocale,
    required PiVnConvertResult? result,
    required PiAddressValue? mappedValue,
    required String formattedNew,
  }) {
    if (result == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSubtle,
          borderRadius: BorderRadius.circular(theme.radii.md),
          border: Border.all(
            color: theme.isPixel ? c.borderStrong : c.border,
            width: theme.borders.thin,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              PiIcon(PiIcons.info, size: 15, color: c.textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  PiGeoStrings.text(effectiveLocale, 'converterPlaceholder'),
                  style: theme.typography.caption.copyWith(color: c.textMuted),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!result.matched || result.newAddress == null || mappedValue == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: c.warningBg,
          borderRadius: BorderRadius.circular(theme.radii.md),
          border: Border.all(color: c.warningBorder, width: theme.borders.thin),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: PiIcon(PiIcons.warning, size: 15, color: c.warning),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  PiGeoStrings.text(effectiveLocale, 'converterUnmatched'),
                  style: theme.typography.caption.copyWith(
                    color: c.warningText,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final PiVnNewAddressSummary target = result.newAddress!;
    final String prefix = PiGeoStrings.text(
      effectiveLocale,
      'converterMatchedPrefix',
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.infoBg,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(color: c.infoBorder, width: theme.borders.thin),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: PiIcon(PiIcons.arrowRight, size: 15, color: c.info),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '$prefix: $formattedNew',
                        style: theme.typography.body.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: c.infoText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${target.wardName} (${target.wardCode}) • '
                        '${target.provinceName} (${target.provinceCode})',
                        style: theme.typography.caption.copyWith(
                          color: c.infoText,
                        ),
                      ),
                      if (result.note != null &&
                          result.note!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          result.note!,
                          style: theme.typography.caption.copyWith(
                            fontSize: 11.5,
                            color: c.infoText.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if ((widget.showCopyButton ||
                    (widget.showApplyButton && widget.onApplied != null)) &&
                !widget.disabled) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (widget.showCopyButton)
                    PiButton(
                      label: _copied
                          ? PiGeoStrings.text(effectiveLocale, 'copied')
                          : PiGeoStrings.text(effectiveLocale, 'copy'),
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.outline,
                      leadingIcon: PiIcon(
                        _copied ? PiIcons.check : PiIcons.copy,
                      ),
                      onPressed: () => _copyFormatted(formattedNew),
                    ),
                  if (widget.showApplyButton && widget.onApplied != null)
                    PiButton(
                      label: PiGeoStrings.text(
                        effectiveLocale,
                        'applyToAddress',
                      ),
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.primary,
                      leadingIcon: const PiIcon(PiIcons.check),
                      onPressed: () => widget.onApplied?.call(mappedValue),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
