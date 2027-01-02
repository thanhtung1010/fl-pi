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
/// Renders a side-by-side 2-column mapping layout on `>= 768px` viewports
/// (stacking cleanly below `768px`):
/// - **Left column (editable):** Legacy Province, District, optional Ward,
///   Street, and bottom **Convert** button (enabled once Province + District
///   are selected).
/// - **Center connectors:** Row-aligned mapping arrows (`Province → Province`,
///   converging `District + Ward → Ward`, and `Street → Street`).
/// - **Right column (readonly):** Post-2025 Province, Ward, Street, and
///   formatted full address card with Copy and optional Apply actions.
class PiVnAddressConverter extends StatefulWidget {
  /// Creates a Vietnam legacy 3-tier to post-2025 2-tier address converter.
  const PiVnAddressConverter({
    super.key,
    this.initialOldPath = const <String>[],
    this.initialStreet = '',
    this.oldProvinces,
    this.provinces,
    this.wards,
    this.mappings,
    this.locale,
    this.size = PiInputSize.md,
    this.showStreet = true,
    this.showDefaultResult = false,
    this.showCopyButton = true,
    this.showApplyButton = true,
    this.loading = false,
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

  /// Optional custom legacy 3-tier province hierarchy; when `null`, uses all
  /// 63 built-in legacy provinces and 696 districts from [piVnOldProvinces].
  final List<PiVnOldProvince>? oldProvinces;

  /// Optional custom post-2025 2-tier province list; when `null`, uses all 34
  /// built-in provinces in [piVnNewProvinces].
  final List<PiVnProvince>? provinces;

  /// Optional custom post-2025 2-tier ward list; when `null`, uses the wards
  /// of the resolved post-2025 province (3,321 built-in wards).
  final List<PiVnWard>? wards;

  /// Optional custom legacy-to-2025 address mappings; when `null`, uses all
  /// 10,035 built-in merger mappings in [piVnAddressMappings].
  final List<PiVnAddressMapping>? mappings;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations]
  /// (falling back to [PiGeoLocale.vi] when no delegate is registered).
  final PiGeoLocale? locale;

  /// Density-scaled control height variant for dropdowns and fields.
  final PiInputSize size;

  /// Whether a street / house number row is displayed in both columns.
  final bool showStreet;

  /// Whether an initial conversion result is computed automatically on mount
  /// when [initialOldPath] includes at least Province and District (defaults
  /// to `false`).
  final bool showDefaultResult;

  /// Whether a clipboard copy button is rendered inside the matched result
  /// card.
  final bool showCopyButton;

  /// Whether an `Apply to Address` action button is rendered when [onApplied]
  /// is supplied.
  final bool showApplyButton;

  /// Whether geographic options are loading; renders inline spinners inside
  /// the `40.0` triggers without blocking page rendering.
  final bool loading;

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
  static const double _mdBreakpoint = 768.0;
  static const Duration _transitionDuration = Duration(milliseconds: 220);

  late final TextEditingController _streetController;
  late final TextEditingController _newProvinceController;
  late final TextEditingController _newWardController;
  late final TextEditingController _newStreetController;

  String? _oldProvinceCode;
  String? _oldDistrictCode;
  String? _oldWardCode;

  PiVnConvertResult? _result;
  bool _converting = false;
  bool _copied = false;
  int _convertSeq = 0;
  Timer? _copyTimer;
  Timer? _convertTimer;

  bool get _selectDisabled => widget.disabled || widget.readOnly;

  bool get _canConvert =>
      !widget.disabled &&
      !widget.readOnly &&
      !widget.loading &&
      !_converting &&
      _oldProvinceCode != null &&
      _oldProvinceCode!.isNotEmpty &&
      _oldDistrictCode != null &&
      _oldDistrictCode!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _streetController = TextEditingController(text: widget.initialStreet);
    _newProvinceController = TextEditingController();
    _newWardController = TextEditingController();
    _newStreetController = TextEditingController();

    if (widget.initialOldPath.isNotEmpty) {
      _oldProvinceCode = widget.initialOldPath[0];
    }
    if (widget.initialOldPath.length > 1) {
      _oldDistrictCode = widget.initialOldPath[1];
    }
    if (widget.initialOldPath.length > 2) {
      _oldWardCode = widget.initialOldPath[2];
    }

    if (widget.showDefaultResult &&
        _oldProvinceCode != null &&
        _oldProvinceCode!.isNotEmpty &&
        _oldDistrictCode != null &&
        _oldDistrictCode!.isNotEmpty) {
      _applyConversionSync(
        widget.locale ?? PiGeoLocale.vi,
        notifyCallbacks: false,
      );
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _convertTimer?.cancel();
    _streetController.dispose();
    _newProvinceController.dispose();
    _newWardController.dispose();
    _newStreetController.dispose();
    super.dispose();
  }

  void _syncReadonlyControllers(PiVnConvertResult? result) {
    final PiVnNewAddressSummary? next = (result != null && result.matched)
        ? result.newAddress
        : null;
    _newProvinceController.text = next?.provinceName ?? '';
    _newWardController.text = next?.wardName ?? '';
    _newStreetController.text = next?.street ?? '';
  }

  void _applyConversionSync(
    PiGeoLocale locale, {
    required bool notifyCallbacks,
  }) {
    final String? p = _oldProvinceCode;
    final String? d = _oldDistrictCode;
    if (p == null || p.isEmpty || d == null || d.isEmpty) {
      return;
    }
    final PiVnConvertResult computed = convertPiVnOldToNew(
      oldProvinceCode: p,
      oldDistrictCode: d,
      oldWardCode: _oldWardCode,
      street: _streetController.text,
      locale: locale,
      oldProvinces: widget.oldProvinces,
      provinces: widget.provinces,
      wards: widget.wards,
      mappings: widget.mappings,
    );
    _result = computed;
    _syncReadonlyControllers(computed);
    if (notifyCallbacks) {
      widget.onConvertResult?.call(computed);
      final PiAddressValue? mapped = computed.toAddressValue();
      if (mapped != null) {
        widget.onConverted?.call(mapped);
      }
    }
  }

  void _handleConvert(BuildContext context, PiGeoLocale locale) {
    if (!_canConvert) {
      return;
    }
    _convertTimer?.cancel();
    final int seq = ++_convertSeq;
    final Duration delay = PiMotion.resolve(context, _transitionDuration);

    if (delay == Duration.zero) {
      setState(() {
        _copied = false;
        _converting = false;
        _applyConversionSync(locale, notifyCallbacks: true);
      });
      return;
    }

    setState(() {
      _copied = false;
      _converting = true;
    });

    _convertTimer = Timer(delay, () {
      if (!mounted || seq != _convertSeq) {
        return;
      }
      setState(() {
        _converting = false;
        _applyConversionSync(locale, notifyCallbacks: true);
      });
    });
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

    final List<PiVnOldProvince>? customOldProvinces = widget.oldProvinces;
    final List<PiSelectOption<String>> provinceOptions =
        customOldProvinces != null
        ? customOldProvinces
              .map(
                (PiVnOldProvince p) =>
                    PiSelectOption<String>(value: p.code, label: p.name),
              )
              .toList(growable: false)
        : piVnOldProvincesIndex.entries
              .map(
                (MapEntry<String, String> entry) => PiSelectOption<String>(
                  value: entry.key,
                  label: entry.value,
                ),
              )
              .toList(growable: false);

    final PiVnOldProvince? selectedCustomOldProvince =
        customOldProvinces != null && _oldProvinceCode != null
        ? customOldProvinces
              .where((PiVnOldProvince p) => p.code == _oldProvinceCode)
              .cast<PiVnOldProvince?>()
              .firstOrNull
        : null;

    final List<PiVnOldDistrict> districts = _oldProvinceCode != null
        ? (customOldProvinces != null
              ? (selectedCustomOldProvince?.districts ??
                    const <PiVnOldDistrict>[])
              : getPiVnOldDistricts(_oldProvinceCode!))
        : const <PiVnOldDistrict>[];
    final List<PiSelectOption<String>> districtOptions = districts
        .map(
          (PiVnOldDistrict d) =>
              PiSelectOption<String>(value: d.code, label: d.name),
        )
        .toList(growable: false);

    final PiVnOldDistrict? selectedCustomOldDistrict =
        customOldProvinces != null && _oldDistrictCode != null
        ? districts
              .where((PiVnOldDistrict d) => d.code == _oldDistrictCode)
              .cast<PiVnOldDistrict?>()
              .firstOrNull
        : null;

    final List<PiVnOldWard> wards = _oldDistrictCode != null
        ? (customOldProvinces != null
              ? (selectedCustomOldDistrict?.wards ?? const <PiVnOldWard>[])
              : getPiVnOldWards(_oldDistrictCode!))
        : const <PiVnOldWard>[];
    final List<PiSelectOption<String>> wardOptions = wards
        .map(
          (PiVnOldWard w) =>
              PiSelectOption<String>(value: w.code, label: w.name),
        )
        .toList(growable: false);

    final PiAddressValue? mappedValue = _result?.toAddressValue();
    final String formattedNew = mappedValue != null
        ? formatPiAddressValue(mappedValue, locale: effectiveLocale)
        : '';
    final bool hasMatched = _result != null && _result!.matched;

    final Widget oldProvinceField = PiSelect<String>(
      label: PiGeoStrings.text(effectiveLocale, 'oldProvinceLabel'),
      placeholder: PiGeoStrings.text(effectiveLocale, 'oldProvincePlaceholder'),
      searchable: true,
      allowClear: true,
      loading: widget.loading,
      size: widget.size,
      optionHeight: 40.0,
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

    final Widget oldDistrictField = PiSelect<String>(
      label: PiGeoStrings.text(effectiveLocale, 'oldDistrictLabel'),
      placeholder: _oldProvinceCode == null
          ? l10n.geoSelectProvinceFirst
          : PiGeoStrings.text(effectiveLocale, 'oldDistrictPlaceholder'),
      searchable: true,
      allowClear: true,
      loading: widget.loading,
      size: widget.size,
      optionHeight: 40.0,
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

    final Widget oldWardField = PiSelect<String>(
      label: PiGeoStrings.text(effectiveLocale, 'oldWardLabel'),
      placeholder: _oldDistrictCode == null
          ? PiGeoStrings.text(effectiveLocale, 'selectDistrictFirst')
          : PiGeoStrings.text(effectiveLocale, 'oldWardPlaceholder'),
      searchable: true,
      allowClear: true,
      loading: widget.loading,
      size: widget.size,
      optionHeight: 40.0,
      disabled: _selectDisabled || _oldDistrictCode == null,
      value: _oldWardCode,
      options: wardOptions,
      onChanged: (String? code) {
        setState(() {
          _oldWardCode = code;
          _copied = false;
        });
      },
    );

    final Widget oldStreetField = PiInput(
      controller: _streetController,
      label: l10n.geoStreetLabel,
      placeholder: l10n.geoStreetPlaceholder,
      prefixIcon: PiIcons.home,
      size: widget.size,
      allowClear: true,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      onChanged: (_) => setState(() => _copied = false),
    );

    final Widget convertButton = PiButton(
      label: PiGeoStrings.text(effectiveLocale, 'convertButton'),
      variant: PiButtonVariant.primary,
      size: PiButtonSize.md,
      leadingIcon: const PiIcon(PiIcons.arrowRightLeft),
      loading: _converting,
      disabled: !_canConvert,
      expanded: true,
      onPressed: _canConvert
          ? () => _handleConvert(context, effectiveLocale)
          : null,
    );

    final Widget newProvinceField = PiInput(
      controller: _newProvinceController,
      label: PiGeoStrings.text(effectiveLocale, 'newProvinceLabel'),
      placeholder: '—',
      size: widget.size,
      readOnly: true,
      variant: PiInputVariant.filled,
    );

    final Widget newWardField = PiInput(
      controller: _newWardController,
      label: PiGeoStrings.text(effectiveLocale, 'newWardLabel'),
      placeholder: '—',
      size: widget.size,
      readOnly: true,
      variant: PiInputVariant.filled,
    );

    final Widget newStreetField = PiInput(
      controller: _newStreetController,
      label: l10n.geoStreetLabel,
      placeholder: '—',
      prefixIcon: PiIcons.home,
      size: widget.size,
      readOnly: true,
      variant: PiInputVariant.filled,
    );

    final Widget resultCard = _buildResultCard(
      theme: theme,
      c: c,
      effectiveLocale: effectiveLocale,
      mappedValue: mappedValue,
      formattedNew: formattedNew,
    );

    final Color arrowColor = hasMatched ? c.primary : c.borderStrong;

    return LayoutBuilder(
      builder: (BuildContext ctx, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(ctx).width;
        final bool sideBySide = width >= _mdBreakpoint;

        if (!sideBySide) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildColumnHeader(
                theme,
                PiGeoStrings.text(effectiveLocale, 'converterSourceTitle'),
              ),
              SizedBox(height: theme.spacing(3)),
              oldProvinceField,
              SizedBox(height: theme.spacing(3)),
              oldDistrictField,
              SizedBox(height: theme.spacing(3)),
              oldWardField,
              if (widget.showStreet) ...<Widget>[
                SizedBox(height: theme.spacing(3)),
                oldStreetField,
              ],
              SizedBox(height: theme.spacing(3)),
              convertButton,
              SizedBox(height: theme.spacing(4)),
              // Compact mobile mapping pills
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  _buildMobileMappingPill(
                    theme,
                    '↓ Province → Province',
                    hasMatched,
                  ),
                  _buildMobileMappingPill(
                    theme,
                    '↓ District + Ward → Ward',
                    hasMatched,
                  ),
                  if (widget.showStreet)
                    _buildMobileMappingPill(
                      theme,
                      '↓ Street → Street',
                      hasMatched,
                    ),
                ],
              ),
              SizedBox(height: theme.spacing(4)),
              PiSpinner(
                spinning: _converting,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildColumnHeader(
                      theme,
                      PiGeoStrings.text(
                        effectiveLocale,
                        'converterResultTitle',
                      ),
                    ),
                    SizedBox(height: theme.spacing(3)),
                    newProvinceField,
                    SizedBox(height: theme.spacing(3)),
                    newWardField,
                    if (widget.showStreet) ...<Widget>[
                      SizedBox(height: theme.spacing(3)),
                      newStreetField,
                    ],
                    SizedBox(height: theme.spacing(3)),
                    resultCard,
                  ],
                ),
              ),
            ],
          );
        }

        // Desktop side-by-side 2-column layout with row-aligned mapping arrows
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Row 0: Column Headers
            Row(
              children: <Widget>[
                Expanded(
                  child: _buildColumnHeader(
                    theme,
                    PiGeoStrings.text(effectiveLocale, 'converterSourceTitle'),
                  ),
                ),
                const SizedBox(width: 64),
                Expanded(
                  child: _buildColumnHeader(
                    theme,
                    PiGeoStrings.text(effectiveLocale, 'converterResultTitle'),
                  ),
                ),
              ],
            ),
            SizedBox(height: theme.spacing(3)),
            // Row 1: Province -> Province
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(child: oldProvinceField),
                SizedBox(
                  width: 64,
                  height: 40,
                  child: CustomPaint(
                    painter: _PiStraightArrowPainter(color: arrowColor),
                  ),
                ),
                Expanded(
                  child: AnimatedOpacity(
                    opacity: _converting ? 0.5 : 1.0,
                    duration: PiMotion.fastOf(context),
                    child: newProvinceField,
                  ),
                ),
              ],
            ),
            SizedBox(height: theme.spacing(3)),
            // Rows 2-3: District + Ward -> converged Ward
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        oldDistrictField,
                        SizedBox(height: theme.spacing(3)),
                        oldWardField,
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: CustomPaint(
                      painter: _PiConvergingArrowPainter(color: arrowColor),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: _converting ? 0.5 : 1.0,
                        duration: PiMotion.fastOf(context),
                        child: newWardField,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.showStreet) ...<Widget>[
              SizedBox(height: theme.spacing(3)),
              // Row 4: Street -> Street
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(child: oldStreetField),
                  SizedBox(
                    width: 64,
                    height: 40,
                    child: CustomPaint(
                      painter: _PiStraightArrowPainter(color: arrowColor),
                    ),
                  ),
                  Expanded(
                    child: AnimatedOpacity(
                      opacity: _converting ? 0.5 : 1.0,
                      duration: PiMotion.fastOf(context),
                      child: newStreetField,
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: theme.spacing(4)),
            // Bottom Row: Convert button on left, formatted Result Card on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(child: convertButton),
                const SizedBox(width: 64),
                Expanded(
                  child: PiSpinner(spinning: _converting, child: resultCard),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildColumnHeader(PiTheme theme, String title) {
    return Text(
      title,
      textHeightBehavior: piNormalizedTextHeightBehavior,
      style: theme.typography.body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: theme.colors.text,
      ),
    );
  }

  Widget _buildMobileMappingPill(PiTheme theme, String label, bool active) {
    final PiColorPalette c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: active ? c.primarySubtle : c.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.full),
        border: Border.all(
          color: active ? c.primary : c.border,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: theme.typography.caption.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? c.primary : c.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard({
    required PiTheme theme,
    required PiColorPalette c,
    required PiGeoLocale effectiveLocale,
    required PiAddressValue? mappedValue,
    required String formattedNew,
  }) {
    final PiVnConvertResult? result = _result;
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
                  child: PiIcon(PiIcons.mapPin, size: 15, color: c.info),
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

class _PiStraightArrowPainter extends CustomPainter {
  const _PiStraightArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final double y = size.height / 2;
    const double startX = 10.0;
    final double endX = size.width - 10.0;
    canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);

    final Path head = Path()
      ..moveTo(endX - 6, y - 5)
      ..lineTo(endX, y)
      ..lineTo(endX - 6, y + 5);
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_PiStraightArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PiConvergingArrowPainter extends CustomPainter {
  const _PiConvergingArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    const double startX = 10.0;
    final double midX = size.width * 0.45;
    final double endX = size.width - 10.0;
    final double topY = size.height * 0.28;
    final double bottomY = size.height * 0.78;
    final double centerY = (topY + bottomY) / 2;

    final Path fork = Path()
      ..moveTo(startX, topY)
      ..lineTo(midX, topY)
      ..lineTo(midX, bottomY)
      ..moveTo(startX, bottomY)
      ..lineTo(midX, bottomY)
      ..moveTo(midX, centerY)
      ..lineTo(endX, centerY);
    canvas.drawPath(fork, paint);

    final Path head = Path()
      ..moveTo(endX - 6, centerY - 5)
      ..lineTo(endX, centerY)
      ..lineTo(endX - 6, centerY + 5);
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_PiConvergingArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}
