import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';
import 'pi_theme_builder_constants.dart';

@immutable
class _PiThemeBuilderConfig {
  const _PiThemeBuilderConfig({
    required this.brightness,
    required this.preset,
    required this.density,
    required this.primarySeed,
    required this.surfaceSeed,
    required this.cornerRadius,
  });

  final Brightness brightness;
  final PiPreset preset;
  final PiDensity density;
  final Color primarySeed;
  final Color surfaceSeed;
  final double cornerRadius;

  PiThemeData toThemeData() {
    return PiThemeData.fromSeed(
      brightness: brightness,
      preset: preset,
      density: density,
      primaryColor: primarySeed,
      surfaceColor: surfaceSeed,
      borderRadius: cornerRadius,
    );
  }

  _PiThemeBuilderConfig copyWith({
    Brightness? brightness,
    PiPreset? preset,
    PiDensity? density,
    Color? primarySeed,
    Color? surfaceSeed,
    double? cornerRadius,
  }) {
    return _PiThemeBuilderConfig(
      brightness: brightness ?? this.brightness,
      preset: preset ?? this.preset,
      density: density ?? this.density,
      primarySeed: primarySeed ?? this.primarySeed,
      surfaceSeed: surfaceSeed ?? this.surfaceSeed,
      cornerRadius: cornerRadius ?? this.cornerRadius,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is _PiThemeBuilderConfig &&
        other.brightness == brightness &&
        other.preset == preset &&
        other.density == density &&
        other.primarySeed == primarySeed &&
        other.surfaceSeed == surfaceSeed &&
        other.cornerRadius == cornerRadius;
  }

  @override
  int get hashCode => Object.hash(
    brightness,
    preset,
    density,
    primarySeed,
    surfaceSeed,
    cornerRadius,
  );
}

/// Interactive Theme Builder allowing developers to switch presets, toggle
/// density and brightness, customize primary/surface seed colors and corner
/// radii live, preview widgets in an isolated [PiThemeScope], and copy a
/// ready-to-paste `PiThemeData(...)` Dart snippet.
///
/// State updates are scoped via a local [ValueNotifier] + [RepaintBoundary] so
/// dragging color or radius controls repaints only the preview pane and code
/// snippet without rebuilding the surrounding docs shell.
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
  late final ValueNotifier<_PiThemeBuilderConfig> _configNotifier;
  final TextEditingController _primaryHexController = TextEditingController();
  final TextEditingController _surfaceHexController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final PiThemeData base = _baseTheme(
      brightness: widget.initialBrightness,
      preset: widget.initialPreset,
      density: widget.initialDensity,
    );
    _configNotifier = ValueNotifier<_PiThemeBuilderConfig>(
      _PiThemeBuilderConfig(
        brightness: widget.initialBrightness,
        preset: widget.initialPreset,
        density: widget.initialDensity,
        primarySeed: base.colors.primary,
        surfaceSeed: base.colors.surface,
        cornerRadius: base.radii.md,
      ),
    );
    _primaryHexController.text = _toHex(base.colors.primary);
    _surfaceHexController.text = _toHex(base.colors.surface);
  }

  @override
  void dispose() {
    _configNotifier.dispose();
    _primaryHexController.dispose();
    _surfaceHexController.dispose();
    super.dispose();
  }

  PiThemeData _baseTheme({
    required Brightness brightness,
    required PiPreset preset,
    required PiDensity density,
  }) {
    return brightness == Brightness.dark
        ? PiThemeData.dark(preset: preset, density: density)
        : PiThemeData.light(preset: preset, density: density);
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
    final _PiThemeBuilderConfig current = _configNotifier.value;
    if (current.brightness == next) {
      return;
    }
    final PiThemeData nextBase = _baseTheme(
      brightness: next,
      preset: current.preset,
      density: current.density,
    );
    _surfaceHexController.text = _toHex(nextBase.colors.surface);
    _configNotifier.value = current.copyWith(
      brightness: next,
      surfaceSeed: nextBase.colors.surface,
    );
  }

  void _setPreset(PiPreset next) {
    final _PiThemeBuilderConfig current = _configNotifier.value;
    if (current.preset == next) {
      return;
    }
    _configNotifier.value = current.copyWith(
      preset: next,
      cornerRadius: next == PiPreset.pixel ? 0 : 8,
    );
  }

  void _setDensity(PiDensity next) {
    final _PiThemeBuilderConfig current = _configNotifier.value;
    if (current.density == next) {
      return;
    }
    _configNotifier.value = current.copyWith(density: next);
  }

  void _selectPrimary(Color color, {bool syncController = true}) {
    if (syncController) {
      _primaryHexController.text = _toHex(color);
    }
    _configNotifier.value = _configNotifier.value.copyWith(primarySeed: color);
  }

  void _selectSurface(Color color, {bool syncController = true}) {
    if (syncController) {
      _surfaceHexController.text = _toHex(color);
    }
    _configNotifier.value = _configNotifier.value.copyWith(surfaceSeed: color);
  }

  void _setRadius(double radius) {
    _configNotifier.value = _configNotifier.value.copyWith(
      cornerRadius: radius,
    );
  }

  void _resetAll() {
    final PiThemeData base = _baseTheme(
      brightness: Brightness.light,
      preset: PiPreset.modern,
      density: PiDensity.standard,
    );
    _primaryHexController.text = _toHex(base.colors.primary);
    _surfaceHexController.text = _toHex(base.colors.surface);
    _configNotifier.value = _PiThemeBuilderConfig(
      brightness: Brightness.light,
      preset: PiPreset.modern,
      density: PiDensity.standard,
      primarySeed: base.colors.primary,
      surfaceSeed: base.colors.surface,
      cornerRadius: base.radii.md,
    );
  }

  String _generateSnippet(_PiThemeBuilderConfig config) {
    final String factoryCall = config.brightness == Brightness.dark
        ? 'PiThemeData.dark'
        : 'PiThemeData.light';
    final String radiusText = config.cornerRadius.round().toString();
    return '''final PiThemeData base = $factoryCall(
  preset: PiPreset.${config.preset.name},
  density: PiDensity.${config.density.name},
);

final PiThemeData theme = PiThemeData(
  brightness: Brightness.${config.brightness.name},
  preset: PiPreset.${config.preset.name},
  density: PiDensity.${config.density.name},
  colors: base.colors.withSeed(
    primary: ${_toDartColorLiteral(config.primarySeed)},
    surface: ${_toDartColorLiteral(config.surfaceSeed)},
    brightness: Brightness.${config.brightness.name},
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(
          page: PiDocsPage.themeBuilder,
          extra: PiSpace(
            wrap: true,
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
                    widget.onApplyToShell!(_configNotifier.value.toThemeData());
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
            // Left: Builder controls scoped to _configNotifier
            RepaintBoundary(
              child: ValueListenableBuilder<_PiThemeBuilderConfig>(
                valueListenable: _configNotifier,
                builder:
                    (
                      BuildContext context,
                      _PiThemeBuilderConfig config,
                      Widget? _,
                    ) {
                      final List<PiSeedColorSwatch> surfaceSwatches =
                          config.brightness == Brightness.dark
                          ? PiThemeBuilderConstants.darkSurfaceSwatches
                          : PiThemeBuilderConstants.lightSurfaceSwatches;
                      return PiCard(
                        title: 'Theme Controls',
                        extra: PiBadge(
                          label:
                              '${config.preset.label} · ${config.density.label} · ${config.cornerRadius.round()}px',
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
                              value: config.preset,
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
                              value: config.brightness,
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
                              value: config.density,
                              onChanged: _setDensity,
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
                              selected: config.primarySeed,
                              swatches: PiThemeBuilderConstants.primarySwatches,
                              controller: _primaryHexController,
                              onSelect: _selectPrimary,
                            ),
                            const SizedBox(height: PiSpacing.lg),
                            _buildSwatchPicker(
                              context: context,
                              label: 'Surface Seed Color',
                              selected: config.surfaceSeed,
                              swatches: surfaceSwatches,
                              controller: _surfaceHexController,
                              onSelect: _selectSurface,
                            ),
                            const SizedBox(height: PiSpacing.lg),
                            PiSlider(
                              label:
                                  'Corner Radius (${config.cornerRadius.round()}px)',
                              value: config.cornerRadius,
                              min: PiThemeBuilderConstants.minRadius,
                              max: PiThemeBuilderConstants.maxRadius,
                              step: 2,
                              onChanged: _setRadius,
                            ),
                          ],
                        ),
                      );
                    },
              ),
            ),
            // Right: Live isolated preview pane scoped to _configNotifier
            RepaintBoundary(
              child: ValueListenableBuilder<_PiThemeBuilderConfig>(
                valueListenable: _configNotifier,
                builder:
                    (
                      BuildContext context,
                      _PiThemeBuilderConfig config,
                      Widget? _,
                    ) {
                      return _PiThemeBuilderPreviewStage(
                        theme: config.toThemeData(),
                        primaryHex: _toHex(config.primarySeed),
                      );
                    },
              ),
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xl),
        RepaintBoundary(
          child: ValueListenableBuilder<_PiThemeBuilderConfig>(
            valueListenable: _configNotifier,
            builder:
                (
                  BuildContext context,
                  _PiThemeBuilderConfig config,
                  Widget? _,
                ) {
                  return PiCodeBlock(
                    filename: 'lib/theme/app_pi_theme.dart',
                    language: 'Dart',
                    code: _generateSnippet(config),
                  );
                },
          ),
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
    required void Function(Color color, {bool syncController}) onSelect,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: PiText(
                label,
                variant: PiTextVariant.caption,
                tone: PiTextTone.muted,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: PiSpacing.sm),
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
                    onTap: () => onSelect(swatch.color, syncController: true),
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
                    onSelect(parsed, syncController: false);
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

class _PiThemeBuilderPreviewStage extends StatefulWidget {
  const _PiThemeBuilderPreviewStage({
    required this.theme,
    required this.primaryHex,
  });

  final PiThemeData theme;
  final String primaryHex;

  @override
  State<_PiThemeBuilderPreviewStage> createState() =>
      _PiThemeBuilderPreviewStageState();
}

class _PiThemeBuilderPreviewStageState
    extends State<_PiThemeBuilderPreviewStage> {
  bool _previewSwitch = true;
  String? _previewPlan = 'pro';

  @override
  Widget build(BuildContext context) {
    final PiThemeData scoped = widget.theme;
    final PiColorPalette sc = scoped.colors;

    return PiThemeScope(
      theme: scoped,
      child: Builder(
        builder: (BuildContext scopedContext) {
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
                          label: widget.primaryHex,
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
                                leadingIcon: const PiIcon(PiIcons.check),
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
    );
  }
}
