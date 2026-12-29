import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';
import 'pi_theme_builder_constants.dart';

/// Interactive Theme Builder allowing developers to switch presets, toggle
/// density and brightness, customize primary/surface seed colors and corner
/// radii live, preview widgets in an isolated [PiThemeScope], and copy a
/// ready-to-paste `PiThemeData(...)` Dart snippet.
class PiDocsThemeBuilderPage extends StatefulWidget {
  const PiDocsThemeBuilderPage({
    super.key,
    required this.initialBrightness,
    required this.initialPreset,
    required this.initialDensity,
    this.onApplyToShell,
  });

  final Brightness initialBrightness;
  final PiPreset initialPreset;
  final PiDensity initialDensity;
  final void Function(PiThemeData theme)? onApplyToShell;

  @override
  State<PiDocsThemeBuilderPage> createState() => _PiDocsThemeBuilderPageState();
}

class _PiDocsThemeBuilderPageState extends State<PiDocsThemeBuilderPage> {
  late Brightness _brightness;
  late PiPreset _preset;
  late PiDensity _density;
  late Color _primarySeed;
  late Color _surfaceSeed;
  late double _cornerRadius;

  final TextEditingController _primaryHexController = TextEditingController();
  final TextEditingController _surfaceHexController = TextEditingController();
  bool _previewSwitch = true;
  String? _previewPlan = 'pro';

  @override
  void initState() {
    super.initState();
    _brightness = widget.initialBrightness;
    _preset = widget.initialPreset;
    _density = widget.initialDensity;
    final PiThemeData base = _baseTheme();
    _primarySeed = base.colors.primary;
    _surfaceSeed = base.colors.surface;
    _cornerRadius = base.radii.md;
    _primaryHexController.text = _toHex(_primarySeed);
    _surfaceHexController.text = _toHex(_surfaceSeed);
  }

  @override
  void dispose() {
    _primaryHexController.dispose();
    _surfaceHexController.dispose();
    super.dispose();
  }

  PiThemeData _baseTheme() {
    return _brightness == Brightness.dark
        ? PiThemeData.dark(preset: _preset, density: _density)
        : PiThemeData.light(preset: _preset, density: _density);
  }

  PiThemeData _buildCustomTheme() {
    return PiThemeData.fromSeed(
      brightness: _brightness,
      preset: _preset,
      density: _density,
      primaryColor: _primarySeed,
      surfaceColor: _surfaceSeed,
      borderRadius: _cornerRadius,
    );
  }

  String _toHex(Color color) {
    final String argb = color
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .toUpperCase();
    return '#${argb.substring(2)}';
  }

  String _toDartColorLiteral(Color color) {
    final String argb = color
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .toUpperCase();
    return 'const Color(0x$argb)';
  }

  Color? _parseHex(String raw) {
    final Match? match = PiThemeBuilderConstants.hexColorPattern.firstMatch(
      raw.trim(),
    );
    if (match == null) {
      return null;
    }
    final int? rgb = int.tryParse(match.group(1)!, radix: 16);
    if (rgb == null) {
      return null;
    }
    return Color(0xFF000000 | rgb);
  }

  void _setBrightness(Brightness next) {
    setState(() {
      _brightness = next;
      final PiThemeData nextBase = _baseTheme();
      _surfaceSeed = nextBase.colors.surface;
      _surfaceHexController.text = _toHex(_surfaceSeed);
    });
  }

  void _setPreset(PiPreset next) {
    setState(() {
      _preset = next;
      _cornerRadius = next == PiPreset.pixel ? 0 : 8;
    });
  }

  void _selectPrimary(Color color) {
    setState(() {
      _primarySeed = color;
      _primaryHexController.text = _toHex(color);
    });
  }

  void _selectSurface(Color color) {
    setState(() {
      _surfaceSeed = color;
      _surfaceHexController.text = _toHex(color);
    });
  }

  void _resetAll() {
    setState(() {
      _brightness = Brightness.light;
      _preset = PiPreset.modern;
      _density = PiDensity.standard;
      final PiThemeData base = _baseTheme();
      _primarySeed = base.colors.primary;
      _surfaceSeed = base.colors.surface;
      _cornerRadius = base.radii.md;
      _primaryHexController.text = _toHex(_primarySeed);
      _surfaceHexController.text = _toHex(_surfaceSeed);
    });
  }

  String _generateSnippet() {
    final String factoryCall = _brightness == Brightness.dark
        ? 'PiThemeData.dark'
        : 'PiThemeData.light';
    final String radiusText = _cornerRadius.round().toString();
    return '''final PiThemeData base = $factoryCall(
  preset: PiPreset.${_preset.name},
  density: PiDensity.${_density.name},
);

final PiThemeData theme = PiThemeData(
  brightness: Brightness.${_brightness.name},
  preset: PiPreset.${_preset.name},
  density: PiDensity.${_density.name},
  colors: base.colors.withSeed(
    primary: ${_toDartColorLiteral(_primarySeed)},
    surface: ${_toDartColorLiteral(_surfaceSeed)},
    brightness: Brightness.${_brightness.name},
  ),
  radii: PiRadii.scaled($radiusText),
  borders: base.borders,
  shadows: base.shadows,
  densityMetrics: base.densityMetrics,
  typography: base.typography,
  motion: base.motion,
);

// Wrap your app:
PiThemeScope(
  theme: theme,
  child: child,
)''';
  }

  @override
  Widget build(BuildContext context) {
    final PiThemeData customTheme = _buildCustomTheme();
    final List<PiSeedColorSwatch> surfaceSwatches =
        _brightness == Brightness.dark
        ? PiThemeBuilderConstants.darkSurfaceSwatches
        : PiThemeBuilderConstants.lightSurfaceSwatches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(
          page: PiDocsPage.themeBuilder,
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiButton(
                label: 'Reset',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                leadingIcon: const PiIcon(PiIcons.refresh),
                onPressed: _resetAll,
              ),
              if (widget.onApplyToShell != null)
                PiButton(
                  label: 'Apply to Docs',
                  size: PiButtonSize.sm,
                  leadingIcon: const PiIcon(PiIcons.sparkles),
                  onPressed: () {
                    widget.onApplyToShell!(customTheme);
                    PiToast.success(context, 'Applied custom theme to docs');
                  },
                ),
            ],
          ),
        ),
        PiGrid(
          columns: 1,
          lgColumns: 2,
          gap: 5,
          children: <Widget>[
            // Left: Builder controls
            PiCard(
              title: 'Theme Controls',
              extra: PiBadge(
                label:
                    '${_preset.label} · ${_density.label} · ${_cornerRadius.round()}px',
                variant: PiBadgeVariant.primary,
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const PiText(
                    'Visual Preset',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                  const SizedBox(height: PiSpacing.xs),
                  PiSegmented<PiPreset>(
                    block: true,
                    size: PiSegmentedSize.sm,
                    value: _preset,
                    onChanged: _setPreset,
                    options: const <PiSegmentedOption<PiPreset>>[
                      PiSegmentedOption<PiPreset>(
                        value: PiPreset.modern,
                        label: 'Modern',
                      ),
                      PiSegmentedOption<PiPreset>(
                        value: PiPreset.pixel,
                        label: 'Pixel',
                      ),
                    ],
                  ),
                  const SizedBox(height: PiSpacing.md),
                  const PiText(
                    'Color Mode',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                  const SizedBox(height: PiSpacing.xs),
                  PiSegmented<Brightness>(
                    block: true,
                    size: PiSegmentedSize.sm,
                    value: _brightness,
                    onChanged: _setBrightness,
                    options: const <PiSegmentedOption<Brightness>>[
                      PiSegmentedOption<Brightness>(
                        value: Brightness.light,
                        label: 'Light',
                        icon: PiIcons.sun,
                      ),
                      PiSegmentedOption<Brightness>(
                        value: Brightness.dark,
                        label: 'Dark',
                        icon: PiIcons.moon,
                      ),
                    ],
                  ),
                  const SizedBox(height: PiSpacing.md),
                  const PiText(
                    'Density Scale',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                  const SizedBox(height: PiSpacing.xs),
                  PiSegmented<PiDensity>(
                    block: true,
                    size: PiSegmentedSize.sm,
                    value: _density,
                    onChanged: (PiDensity d) => setState(() => _density = d),
                    options: const <PiSegmentedOption<PiDensity>>[
                      PiSegmentedOption<PiDensity>(
                        value: PiDensity.compact,
                        label: 'Compact',
                      ),
                      PiSegmentedOption<PiDensity>(
                        value: PiDensity.standard,
                        label: 'Default',
                      ),
                      PiSegmentedOption<PiDensity>(
                        value: PiDensity.comfortable,
                        label: 'Comfortable',
                      ),
                    ],
                  ),
                  const SizedBox(height: PiSpacing.lg),
                  const PiDivider(),
                  const SizedBox(height: PiSpacing.lg),
                  _buildSwatchPicker(
                    context: context,
                    label: 'Primary Seed Color',
                    selected: _primarySeed,
                    swatches: PiThemeBuilderConstants.primarySwatches,
                    controller: _primaryHexController,
                    onSelect: _selectPrimary,
                  ),
                  const SizedBox(height: PiSpacing.lg),
                  _buildSwatchPicker(
                    context: context,
                    label: 'Surface Seed Color',
                    selected: _surfaceSeed,
                    swatches: surfaceSwatches,
                    controller: _surfaceHexController,
                    onSelect: _selectSurface,
                  ),
                  const SizedBox(height: PiSpacing.lg),
                  PiSlider(
                    label: 'Corner Radius (${_cornerRadius.round()}px)',
                    value: _cornerRadius,
                    min: PiThemeBuilderConstants.minRadius,
                    max: PiThemeBuilderConstants.maxRadius,
                    step: 2,
                    onChanged: (double v) => setState(() => _cornerRadius = v),
                  ),
                ],
              ),
            ),
            // Right: Live isolated preview
            PiThemeScope(
              theme: customTheme,
              child: Builder(
                builder: (BuildContext scopedContext) {
                  final PiTheme scoped = scopedContext.piTheme;
                  final PiColorPalette sc = scoped.colors;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: sc.bg,
                      borderRadius: BorderRadius.circular(scoped.radii.xl),
                      border: Border.all(
                        color: scoped.isPixel ? sc.borderStrong : sc.border,
                        width: scoped.borders.thin,
                      ),
                      boxShadow: scoped.shadows.md,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(PiSpacing.xl),
                      child: DefaultTextStyle(
                        style: scoped.typography.body.copyWith(color: sc.text),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const Expanded(
                                  child: PiText(
                                    'Live Preview Stage',
                                    variant: PiTextVariant.s1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: PiSpacing.sm),
                                PiBadge(
                                  label: _toHex(sc.primary),
                                  variant: PiBadgeVariant.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: PiSpacing.md),
                            PiCard(
                              elevated: true,
                              title: 'Workspace Billing',
                              extra: const PiTag(
                                label: 'Active',
                                variant: PiTagVariant.success,
                                size: PiTagSize.sm,
                              ),
                              body: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  const PiInput(
                                    label: 'Project Domain',
                                    placeholder: 'app.tfe.id.vn',
                                    prefixIcon: PiIcons.globe,
                                  ),
                                  const SizedBox(height: PiSpacing.md),
                                  PiSelect<String>(
                                    label: 'Plan Tier',
                                    value: _previewPlan,
                                    onChanged: (String? v) =>
                                        setState(() => _previewPlan = v),
                                    options: const <PiSelectOption<String>>[
                                      PiSelectOption<String>(
                                        value: 'starter',
                                        label: 'Starter — Free',
                                      ),
                                      PiSelectOption<String>(
                                        value: 'pro',
                                        label: 'Pro — 499.000 ₫/mo',
                                      ),
                                      PiSelectOption<String>(
                                        value: 'enterprise',
                                        label: 'Enterprise — Custom',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: PiSpacing.md),
                                  PiSwitch(
                                    checked: _previewSwitch,
                                    label: 'Auto-renew subscription',
                                    onChanged: (bool v) =>
                                        setState(() => _previewSwitch = v),
                                  ),
                                  const SizedBox(height: PiSpacing.md),
                                  const PiProgress(percent: 72, showInfo: true),
                                  const SizedBox(height: PiSpacing.lg),
                                  PiSpace(
                                    wrap: true,
                                    gap: 2,
                                    children: <Widget>[
                                      PiButton(
                                        label: 'Save Changes',
                                        leadingIcon: const PiIcon(
                                          PiIcons.check,
                                        ),
                                        onPressed: () => PiToast.success(
                                          scopedContext,
                                          'Saved preview settings',
                                        ),
                                      ),
                                      PiButton(
                                        label: 'Outline',
                                        variant: PiButtonVariant.outline,
                                        onPressed: () {},
                                      ),
                                      PiButton(
                                        label: 'Ghost',
                                        variant: PiButtonVariant.ghost,
                                        onPressed: () {},
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: PiSpacing.md),
                            const PiAlert(
                              type: PiAlertType.info,
                              title: 'Scoped Preview',
                              description: 'All tokens above update live via PiThemeScope without affecting surrounding containers until applied.',
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCodeBlock(
          filename: 'lib/theme/app_pi_theme.dart',
          language: 'Dart',
          code: _generateSnippet(),
        ),
      ],
    );
  }

  Widget _buildSwatchPicker({
    required BuildContext context,
    required String label,
    required Color selected,
    required List<PiSeedColorSwatch> swatches,
    required TextEditingController controller,
    required ValueChanged<Color> onSelect,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            PiText(
              label,
              variant: PiTextVariant.caption,
              tone: PiTextTone.muted,
            ),
            PiText(
              _toHex(selected),
              variant: PiTextVariant.code,
              tone: PiTextTone.secondary,
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.sm),
        Wrap(
          spacing: PiSpacing.sm,
          runSpacing: PiSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (final PiSeedColorSwatch swatch in swatches)
              Semantics(
                button: true,
                selected: swatch.color == selected,
                label: 'Select ${swatch.name} (${_toHex(swatch.color)})',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onSelect(swatch.color),
                    child: AnimatedContainer(
                      duration: theme.motion.fast,
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: swatch.color,
                        borderRadius: BorderRadius.circular(theme.radii.sm),
                        border: Border.all(
                          color: swatch.color == selected
                              ? c.primary
                              : c.borderStrong,
                          width: swatch.color == selected ? 2.5 : 1,
                        ),
                      ),
                      child: swatch.color == selected
                          ? PiIcon(
                              PiIcons.check,
                              size: 14,
                              color: swatch.color.computeLuminance() > 0.55
                                  ? c.text
                                  : c.primaryFg,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            SizedBox(
              width: 118,
              child: PiInput(
                controller: controller,
                size: PiInputSize.sm,
                placeholder: '#4F46E5',
                onChanged: (String text) {
                  final Color? parsed = _parseHex(text);
                  if (parsed != null) {
                    setState(() => onSelect(parsed));
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
