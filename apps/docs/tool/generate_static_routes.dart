import 'dart:convert';
import 'dart:io';

const String _siteOrigin = 'https://fl-pi.tfe.id.vn';
const String _appVersion = '0.2.3';
const String _licenseUrl = 'https://opensource.org/licenses/MIT';
const String _repoUrl = 'https://github.com/thanhtung1010/fl-pi';
const String _pubPublisherUrl =
    'https://pub.dev/publishers/tfe.id.vn/packages';
const String _ngPiUrl = 'https://ng-pi.tfe.id.vn';
const String _orgUrl = 'https://tfe.id.vn';

/// Metadata for a single static route parsed from `pi_docs_constants.dart`.
class _RouteEntry {
  const _RouteEntry({
    required this.enumName,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryName,
    required this.packageName,
    required this.keywords,
    required this.canonicalPath,
    required this.outputPaths,
    required this.isWidget,
    required this.isHomepage,
    required this.priority,
  });

  final String enumName;
  final String id;
  final String title;
  final String subtitle;
  final String categoryName;
  final String packageName;
  final String keywords;
  final String canonicalPath;
  final List<String> outputPaths;
  final bool isWidget;
  final bool isHomepage;
  final String priority;

  String get canonicalUrl =>
      canonicalPath == '/' ? '$_siteOrigin/' : '$_siteOrigin$canonicalPath';

  String get categoryLabel => _categoryLabels[categoryName] ?? categoryName;

  String get pageTitle {
    if (isHomepage) {
      return 'fl-pi — Platform-Independent Flutter Design System';
    }
    if (isWidget) {
      return '$title Widget ($packageName) — fl-pi Flutter Design System';
    }
    return '$title — fl-pi Flutter Design System';
  }

  String get metaDescription {
    if (isHomepage) {
      return 'fl-pi is a platform-independent Flutter Design System built directly on package:flutter/widgets.dart with Modern & Pixel presets, a strict 4px density grid, Vietnamese geo pickers, and 10 modular pub.dev packages.';
    }
    if (isWidget) {
      final String primaryClass = _primaryWidgetClass();
      final String prefix = primaryClass.isEmpty
          ? '$title widget in $packageName'
          : '$primaryClass ($title) widget in $packageName';
      return '$prefix for Flutter: $subtitle Built on package:flutter/widgets.dart with Modern & Pixel presets.';
    }
    return '$title ($packageName) — $subtitle';
  }

  String _primaryWidgetClass() {
    if (!isWidget) {
      return '';
    }
    for (final String token in keywords.split(RegExp(r'\s+'))) {
      if (token.startsWith('Pi') && token.length > 2) {
        return token;
      }
    }
    return '';
  }

  List<String> get widgetClasses {
    final List<String> classes = <String>[];
    for (final String token in keywords.split(RegExp(r'\s+'))) {
      if ((token.startsWith('Pi') || token.startsWith('showPi')) &&
          token.length > 2) {
        classes.add(token);
      }
    }
    return classes;
  }
}

const Map<String, String> _categoryLabels = <String, String>{
  'introduction': 'Introduction',
  'customization': 'Customization',
  'templates': 'Templates',
  'releases': 'Releases',
  'general': 'General',
  'layout': 'Layout',
  'navigation': 'Navigation',
  'dataEntry': 'Data Entry',
  'dataDisplay': 'Data Display',
  'feedback': 'Feedback',
  'geo': 'Geo',
  'standalone': 'Standalone',
};

const Set<String> _docsCategoryNames = <String>{
  'introduction',
  'customization',
  'templates',
  'releases',
};

void main(List<String> args) {
  final String webBuildDir = _parseArg(args, '--build-dir') ?? 'build/web';
  final bool updateWebSitemap = args.contains('--update-web-sitemap');
  final String lastMod = _formatIsoDate(DateTime.now().toUtc());

  final File constantsFile = File('lib/src/pi_docs_constants.dart');
  final File llmsFullFile = File('web/llms-full.txt');
  final File templateFile = File('$webBuildDir/index.html');

  if (!constantsFile.existsSync()) {
    stderr.writeln('Error: ${constantsFile.path} not found. Run from apps/docs.');
    exitCode = 1;
    return;
  }
  if (!templateFile.existsSync()) {
    stderr.writeln(
      'Error: ${templateFile.path} not found. Run `flutter build web --release --wasm --pwa-strategy=none` first.',
    );
    exitCode = 1;
    return;
  }

  final String baseTemplate = _normalizeBaseHref(
    templateFile.readAsStringSync(),
  );
  final List<_RouteEntry> routes = _parseRoutesFromConstants(
    constantsFile.readAsStringSync(),
  );
  final Map<String, List<String>> apiByClass = llmsFullFile.existsSync()
      ? _parseApiLinesFromLlmsFull(llmsFullFile.readAsStringSync())
      : <String, List<String>>{};
  final Map<String, String> codeSnippetsByEnum = _extractDemoCodeSnippets();

  int generatedFiles = 0;
  for (final _RouteEntry route in routes) {
    final List<String> apiLines = _resolveApiLines(route, apiByClass);
    final String dartSnippet =
        codeSnippetsByEnum[route.enumName] ?? _fallbackDartSnippet(route);
    final String html = _renderRouteHtml(
      baseTemplate: baseTemplate,
      route: route,
      allRoutes: routes,
      apiLines: apiLines,
      dartSnippet: dartSnippet,
    );

    for (final String outputPath in route.outputPaths) {
      final File outFile = outputPath == '/'
          ? File('$webBuildDir/index.html')
          : File('$webBuildDir$outputPath/index.html');
      outFile.parent.createSync(recursive: true);
      outFile.writeAsStringSync(html);
      generatedFiles++;
    }
  }

  final String sitemapXml = _buildSitemapXml(routes, lastMod: lastMod);
  File('$webBuildDir/sitemap.xml').writeAsStringSync(sitemapXml);
  if (updateWebSitemap) {
    File('web/sitemap.xml').writeAsStringSync(sitemapXml);
  }

  stdout.writeln(
    'Generated $generatedFiles static route HTML files across '
    '${routes.length} canonical routes and updated sitemap.xml in $webBuildDir.',
  );
}

String? _parseArg(List<String> args, String flag) {
  final String prefix = '$flag=';
  for (int i = 0; i < args.length; i++) {
    final String arg = args[i];
    if (arg.startsWith(prefix)) {
      return arg.substring(prefix.length);
    }
    if (arg == flag && i + 1 < args.length) {
      return args[i + 1];
    }
  }
  return null;
}

String _formatIsoDate(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String _normalizeBaseHref(String html) {
  return html.replaceFirst(
    RegExp(r'<base\s+href="[^"]*"\s*/?>', caseSensitive: false),
    '<base href="/">',
  );
}

List<_RouteEntry> _parseRoutesFromConstants(String source) {
  final RegExp enumBlockRegex = RegExp(
    r'enum\s+PiDocsPage\s*\{([\s\S]*?)\n\s*const\s+PiDocsPage\(',
  );
  final Match? enumMatch = enumBlockRegex.firstMatch(source);
  if (enumMatch == null) {
    throw StateError('Could not locate enum PiDocsPage in pi_docs_constants.dart');
  }
  final String enumBody = enumMatch.group(1)!;

  final RegExp entryRegex = RegExp(
    r'^\s*([a-zA-Z0-9_]+)\(\s*([\s\S]*?)\n\s*\)[,;]',
    multiLine: true,
  );

  final List<_RouteEntry> routes = <_RouteEntry>[];
  for (final RegExpMatch match in entryRegex.allMatches(enumBody)) {
    final String enumName = match.group(1)!;
    final String body = match.group(2)!;
    final String id = _extractSingleQuotedField(body, 'id');
    final String title = _extractSingleQuotedField(body, 'title');
    final String subtitle = _extractSingleQuotedField(body, 'subtitle');
    final String packageName = _extractSingleQuotedField(body, 'packageName');
    final String keywords = _extractSingleQuotedField(
      body,
      'keywords',
      optional: true,
    );
    final Match? catMatch = RegExp(
      r'category:\s*PiDocsCategory\.([a-zA-Z0-9_]+)',
    ).firstMatch(body);
    if (catMatch == null) {
      continue;
    }
    final String categoryName = catMatch.group(1)!;
    final bool isWidget = !_docsCategoryNames.contains(categoryName);

    final (
      String canonicalPath,
      List<String> outputPaths,
      bool isHomepage,
      String priority,
    ) = switch (enumName) {
      'overview' => (
        '/',
        <String>['/', '/docs/overview'],
        true,
        '1.0',
      ),
      'gettingStarted' => (
        '/docs/getting-started',
        <String>['/docs/getting-started'],
        false,
        '0.9',
      ),
      'themeDensity' => (
        '/docs/theme',
        <String>['/docs/theme'],
        false,
        '0.9',
      ),
      'themeBuilder' => (
        '/theme-builder',
        <String>['/theme-builder', '/docs/theme-builder'],
        false,
        '0.9',
      ),
      'i18n' => (
        '/docs/i18n',
        <String>['/docs/i18n'],
        false,
        '0.8',
      ),
      'templates' => (
        '/templates',
        <String>['/templates', '/docs/templates'],
        false,
        '0.9',
      ),
      'changelog' => (
        '/docs/changelog',
        <String>['/docs/changelog'],
        false,
        '0.7',
      ),
      'address' => (
        '/widgets/address',
        <String>[
          '/widgets/address',
          '/widgets/address-picker',
          '/widgets/geo-picker',
        ],
        false,
        '0.8',
      ),
      _ => (
        '/widgets/$id',
        <String>['/widgets/$id'],
        false,
        '0.8',
      ),
    };

    routes.add(
      _RouteEntry(
        enumName: enumName,
        id: id,
        title: title,
        subtitle: subtitle,
        categoryName: categoryName,
        packageName: packageName,
        keywords: keywords,
        canonicalPath: canonicalPath,
        outputPaths: outputPaths,
        isWidget: isWidget,
        isHomepage: isHomepage,
        priority: priority,
      ),
    );
  }
  return routes;
}

String _extractSingleQuotedField(
  String body,
  String fieldName, {
  bool optional = false,
}) {
  final RegExp regex = RegExp(
    "$fieldName:\\s*'((?:\\\\'|[^'])*)'",
    multiLine: true,
  );
  final Match? match = regex.firstMatch(body);
  if (match == null) {
    if (optional) {
      return '';
    }
    throw StateError('Missing field $fieldName in PiDocsPage entry.');
  }
  return match.group(1)!.replaceAll(r"\'", "'");
}

Map<String, List<String>> _parseApiLinesFromLlmsFull(String content) {
  final Map<String, List<String>> map = <String, List<String>>{};
  final List<String> lines = content.split('\n');
  final RegExp classRegex = RegExp(r'\b((?:show)?Pi[A-Z][A-Za-z0-9_]*)\b');

  for (final String rawLine in lines) {
    final String line = rawLine.trim();
    if (!line.startsWith('- ')) {
      continue;
    }
    final String cleaned = line.substring(2).trim();
    final Set<String> mentioned = <String>{
      for (final Match m in classRegex.allMatches(cleaned)) m.group(1)!,
    };
    for (final String cls in mentioned) {
      final List<String> bucket = map.putIfAbsent(cls, () => <String>[]);
      if (!bucket.contains(cleaned) && bucket.length < 4) {
        bucket.add(cleaned);
      }
    }
  }
  return map;
}

Map<String, String> _extractDemoCodeSnippets() {
  final Map<String, String> snippets = <String, String>{};
  final Directory srcDir = Directory('lib/src');
  if (!srcDir.existsSync()) {
    return snippets;
  }

  final RegExp headerRegex = RegExp(
    r'PiDocsPageHeader\(\s*page:\s*PiDocsPage\.([a-zA-Z0-9_]+)\s*\)',
  );
  final RegExp codeBlockRegex = RegExp(r"code:\s*'''([\s\S]*?)'''");

  for (final FileSystemEntity entity in srcDir.listSync()) {
    if (entity is! File || !entity.path.endsWith('_pages.dart')) {
      continue;
    }
    final String content = entity.readAsStringSync();
    final List<RegExpMatch> headerMatches = headerRegex
        .allMatches(content)
        .toList();
    for (int i = 0; i < headerMatches.length; i++) {
      final RegExpMatch current = headerMatches[i];
      final String enumName = current.group(1)!;
      final int sliceStart = current.end;
      final int sliceEnd = i + 1 < headerMatches.length
          ? headerMatches[i + 1].start
          : content.length;
      final String section = content.substring(sliceStart, sliceEnd);
      final Match? codeMatch = codeBlockRegex.firstMatch(section);
      if (codeMatch != null) {
        snippets[enumName] = codeMatch.group(1)!.trim();
      }
    }
  }
  return snippets;
}

List<String> _resolveApiLines(
  _RouteEntry route,
  Map<String, List<String>> apiByClass,
) {
  if (!route.isWidget) {
    return switch (route.enumName) {
      'overview' => const <String>[
        '10 modular pub.dev packages: fl_pi, fl_pi_base, fl_pi_navigation, fl_pi_data_entry, fl_pi_data_display, fl_pi_feedback, fl_pi_geo, fl_pi_command, fl_pi_transfer, fl_pi_tour.',
        'Zero Material/Cupertino widget dependencies: built directly on package:flutter/widgets.dart with PiThemeScope and optional ThemeExtension<PiTheme>.',
        'Presets & Density: PiPreset.modern (rounded, soft shadows) and PiPreset.pixel (0px sharp corners, 2px borders) across Light/Dark and PiDensity (compact 3.5px, standard 4.0px, comfortable 4.5px).',
      ],
      'gettingStarted' => const <String>[
        'Install umbrella package: flutter pub add fl_pi (requires Dart ^3.14.0 and Flutter ^3.50.0).',
        'Wrap root app in PiThemeScope(theme: PiTheme.light(preset: PiPreset.modern, density: PiDensity.standard), child: ...).',
        'Resolve tokens everywhere via context.piTheme (colors, radii, borders, shadows, typography, densityMetrics, motion).',
      ],
      'themeDensity' => const <String>[
        'PiTheme.light({PiPreset preset, PiDensity density}) / PiTheme.dark({PiPreset preset, PiDensity density}).',
        'PiSpacing 4px scale: none (0), xs (4), sm (8), md (12), lg (16), x20 (20), xl (24), xxl (32), x40 (40), x48 (48), x64 (64).',
        'PiDensityMetrics: compact (3.5px unit, 32px md control), standard (4.0px unit, 40px md control), comfortable (4.5px unit, 48px md control).',
      ],
      'themeBuilder' => const <String>[
        'PiTheme.fromSeed({Brightness brightness, PiPreset preset, PiDensity density, Color? primaryColor, Color? surfaceColor, double? borderRadius}).',
        'PiColorPalette.withSeed({Color? primary, Color? surface, Brightness brightness}) and PiRadii.scaled(double md).',
        'Live interactive preview across Modern & Pixel presets with copyable PiThemeData Dart code output.',
      ],
      'i18n' => const <String>[
        'PiLocalizations.delegate & PiLocalizations.supportedLocales (English `en` and Vietnamese `vi`).',
        'context.piL10n falls back gracefully to PiLocalizations.en even without registering delegates.',
        'Covers PiTable pagination, PiEmpty, PiTransfer, PiSchedule, PiCommandPalette, PiTour, PiCurrencyFormatter, and PiGeoLocale.',
      ],
      'templates' => const <String>[
        'Admin Dashboard: PiPageHeader, PiGrid KPIs, PiProgress, PiInput + PiSelect filters, sortable paginated PiTable, PiAvatar, PiTag, PiTimeline, and PiToast.',
        'Mobile Checkout with PiGeo: Vietnam post-2025 2-tier PiAddressPicker, PiCurrencyFormatter VND totals, PiRadioGroup, PiQr VietQR payment code, and PiCheckbox.',
        'Onboarding Flow with PiTour: 3-step PiTour spotlight walkthrough over PiInput, PiSelect, PiTransfer, and PiProgress.',
      ],
      'changelog' => const <String>[
        'v0.1.3: Full 5-widget @ng-pi/geo parity in fl_pi_geo (PiCountrySelect, PiNationalitySelect, PiPhoneInput, PiAddressInput, PiVnAddressConverter) backed by real ISO-3166-1 and Vietnam post-2025/legacy datasets.',
        'v0.1.2: Per-route static HTML SEO & AI crawler directives, PiLocalizations integration, and 100% public Dartdoc coverage across all 10 packages.',
        'v0.1.1: Full Wave-1 SEO & AI search optimization, Interactive Theme Builder, Screen Templates, and PiLocalizations (en/vi).',
        'v0.1.0: 10 consolidated modular pub.dev packages, 51 dedicated widget showcase pages, cached SVG/QR rendering, and CI/CD automation.',
      ],
      _ => const <String>[],
    };
  }

  final List<String> collected = <String>[];
  final List<String> primary = <String>[];
  final List<String> secondary = <String>[];
  for (final String cls in route.widgetClasses) {
    final List<String>? lines = apiByClass[cls];
    if (lines != null) {
      for (final String line in lines) {
        final bool isSignature =
            line.startsWith('`$cls') ||
            line.startsWith('Constructor:') ||
            line.startsWith('Enums:') ||
            line.startsWith('Model:');
        if (isSignature) {
          if (!primary.contains(line)) {
            primary.add(line);
          }
        } else if (!secondary.contains(line)) {
          secondary.add(line);
        }
      }
    }
  }
  collected
    ..addAll(primary)
    ..addAll(secondary);
  if (collected.isEmpty) {
    collected.add(
      'Exported from `package:${route.packageName}/${route.packageName}.dart` (also re-exported by `package:fl_pi/fl_pi.dart`).',
    );
  }
  return collected.take(4).toList();
}

String _fallbackDartSnippet(_RouteEntry route) {
  return switch (route.enumName) {
    'themeBuilder' => '''final PiThemeData theme = PiThemeData.fromSeed(
  brightness: Brightness.light,
  preset: PiPreset.modern,
  density: PiDensity.standard,
  primaryColor: const Color(0xFF6622CC),
  borderRadius: 8,
);

PiThemeScope(
  theme: theme,
  child: const PiButton(label: 'Apply Theme', onPressed: _onTap),
);''',
    'templates' => '''PiGrid(
  columns: 1,
  mdColumns: 2,
  lgColumns: 4,
  gap: 4,
  children: <Widget>[
    PiCard(title: 'Revenue', body: const PiText('₫128,450,000', variant: PiTextVariant.h3)),
    PiCard(title: 'Orders', body: const PiText('1,420', variant: PiTextVariant.h3)),
  ],
);''',
    _ => '''import 'package:${route.packageName}/${route.packageName}.dart';
import 'package:flutter/widgets.dart';

PiThemeScope(
  theme: PiTheme.light(
    preset: PiPreset.modern,
    density: PiDensity.standard,
  ),
  child: const PiButton(
    label: 'Hello fl-pi',
    onPressed: _noop,
  ),
);''',
  };
}

String _renderRouteHtml({
  required String baseTemplate,
  required _RouteEntry route,
  required List<_RouteEntry> allRoutes,
  required List<String> apiLines,
  required String dartSnippet,
}) {
  final String escapedTitle = _escapeHtml(route.pageTitle);
  final String escapedDesc = _escapeHtml(route.metaDescription);
  final String escapedCanonical = _escapeHtml(route.canonicalUrl);
  final String jsonLd = _buildJsonLd(route);
  final String semanticMain = _buildSemanticMain(
    route: route,
    allRoutes: allRoutes,
    apiLines: apiLines,
    dartSnippet: dartSnippet,
  );

  String html = baseTemplate;
  html = html.replaceFirst(
    RegExp(r'<title>[\s\S]*?</title>', caseSensitive: false),
    '<title>$escapedTitle</title>',
  );
  html = html.replaceFirst(
    RegExp(
      r'<meta\s+name="description"\s+content="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<meta name="description" content="$escapedDesc">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<link\s+rel="canonical"\s+href="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<link rel="canonical" href="$escapedCanonical">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<meta\s+property="og:title"\s+content="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<meta property="og:title" content="$escapedTitle">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<meta\s+property="og:description"\s+content="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<meta property="og:description" content="$escapedDesc">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<meta\s+property="og:url"\s+content="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<meta property="og:url" content="$escapedCanonical">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<meta\s+name="twitter:title"\s+content="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<meta name="twitter:title" content="$escapedTitle">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<meta\s+name="twitter:description"\s+content="[^"]*"\s*/?>',
      caseSensitive: false,
    ),
    '<meta name="twitter:description" content="$escapedDesc">',
  );
  html = html.replaceFirst(
    RegExp(
      r'<script\s+type="application/ld\+json">[\s\S]*?</script>',
      caseSensitive: false,
    ),
    '<script type="application/ld+json">\n$jsonLd\n  </script>',
  );
  html = html.replaceFirst(
    RegExp(
      r'<div\s+class="fl-pi-boot-title">[\s\S]*?</div>',
      caseSensitive: false,
    ),
    '<div class="fl-pi-boot-title">$escapedTitle</div>',
  );
  html = html.replaceFirst(
    RegExp(
      r'<p\s+class="fl-pi-boot-subtitle">[\s\S]*?</p>',
      caseSensitive: false,
    ),
    '<p class="fl-pi-boot-subtitle">$escapedDesc</p>',
  );
  html = html.replaceFirst(
    RegExp(
      r'<!--\s*FL_PI_SEO_CONTENT_START\s*-->[\s\S]*?<!--\s*FL_PI_SEO_CONTENT_END\s*-->',
    ),
    '<!-- FL_PI_SEO_CONTENT_START -->\n$semanticMain\n  <!-- FL_PI_SEO_CONTENT_END -->',
  );

  return html;
}

String _buildJsonLd(_RouteEntry route) {
  final Map<String, Object?> payload;
  if (route.isHomepage) {
    payload = <String, Object?>{
      '@context': 'https://schema.org',
      '@graph': <Map<String, Object?>>[
        <String, Object?>{
          '@type': 'Organization',
          '@id': '$_orgUrl/#organization',
          'name': 'Pi Team',
          'url': _orgUrl,
          'sameAs': <String>[
            _ngPiUrl,
            _repoUrl,
            _pubPublisherUrl,
          ],
        },
        <String, Object?>{
          '@type': 'WebSite',
          '@id': '$_siteOrigin/#website',
          'name': 'fl-pi',
          'url': '$_siteOrigin/',
          'description': route.metaDescription,
          'publisher': <String, String>{'@id': '$_orgUrl/#organization'},
        },
        <String, Object?>{
          '@type': 'SoftwareApplication',
          '@id': '$_siteOrigin/#application',
          'name': 'fl-pi',
          'applicationCategory': 'DeveloperApplication',
          'operatingSystem': 'Android, iOS, Web, macOS, Windows, Linux',
          'softwareVersion': _appVersion,
          'license': _licenseUrl,
          'url': '$_siteOrigin/',
          'description': route.metaDescription,
          'author': <String, String>{'@id': '$_orgUrl/#organization'},
          'sameAs': <String>[
            'https://pub.dev/packages/fl_pi',
            _repoUrl,
            'https://github.com/thanhtung1010/fl-pi-skills',
          ],
        },
      ],
    };
  } else {
    final List<Map<String, Object?>> breadcrumbs = <Map<String, Object?>>[
      <String, Object?>{
        '@type': 'ListItem',
        'position': 1,
        'name': 'fl-pi',
        'item': '$_siteOrigin/',
      },
      if (route.isWidget) ...<Map<String, Object?>>[
        <String, Object?>{
          '@type': 'ListItem',
          'position': 2,
          'name': 'Widgets (${route.categoryLabel})',
          'item': '$_siteOrigin/widgets/button',
        },
        <String, Object?>{
          '@type': 'ListItem',
          'position': 3,
          'name': route.title,
          'item': route.canonicalUrl,
        },
      ] else ...<Map<String, Object?>>[
        <String, Object?>{
          '@type': 'ListItem',
          'position': 2,
          'name': 'Docs',
          'item': '$_siteOrigin/docs/getting-started',
        },
        <String, Object?>{
          '@type': 'ListItem',
          'position': 3,
          'name': route.title,
          'item': route.canonicalUrl,
        },
      ],
    ];

    payload = <String, Object?>{
      '@context': 'https://schema.org',
      '@graph': <Map<String, Object?>>[
        <String, Object?>{
          '@type': 'BreadcrumbList',
          'itemListElement': breadcrumbs,
        },
        <String, Object?>{
          '@type': 'SoftwareSourceCode',
          'name': route.isWidget
              ? '${route.title} (${route.packageName})'
              : '${route.title} — fl-pi',
          'version': _appVersion,
          'description': route.metaDescription,
          'programmingLanguage': 'Dart',
          'runtimePlatform': 'Flutter',
          'url': route.canonicalUrl,
          'codeRepository': _repoUrl,
          'license': _licenseUrl,
          'codeSampleType': 'code snippet',
          'isPartOf': <String, Object?>{
            '@type': 'SoftwareApplication',
            'name': 'fl-pi',
            'applicationCategory': 'DeveloperApplication',
            'url': '$_siteOrigin/',
          },
        },
      ],
    };
  }

  return const JsonEncoder.withIndent('  ')
      .convert(payload)
      .replaceAll('</script>', r'<\/script>');
}

String _buildSemanticMain({
  required _RouteEntry route,
  required List<_RouteEntry> allRoutes,
  required List<String> apiLines,
  required String dartSnippet,
}) {
  final StringBuffer sb = StringBuffer();
  final String h1Text = route.isHomepage
      ? 'fl-pi — Platform-Independent Flutter Design System'
      : route.isWidget
      ? '${route.title} — Flutter Widget (${route.packageName})'
      : '${route.title} — fl-pi Flutter Design System';

  final List<_RouteEntry> relatedRoutes = allRoutes
      .where(
        (_RouteEntry other) =>
            other.enumName != route.enumName &&
            other.categoryName == route.categoryName,
      )
      .take(8)
      .toList();

  final List<_RouteEntry> coreDocsLinks = allRoutes
      .where(
        (_RouteEntry other) =>
            !other.isWidget && other.enumName != route.enumName,
      )
      .toList();

  sb.writeln('  <main id="fl-pi-seo-content" class="fl-pi-seo-content">');
  sb.writeln('    <nav aria-label="Breadcrumb">');
  sb.writeln('      <a href="/">fl-pi</a> &rsaquo; ');
  if (route.isHomepage) {
    sb.writeln('      <span>Overview</span>');
  } else if (route.isWidget) {
    sb.writeln(
      '      <a href="/widgets/button">Widgets</a> &rsaquo; '
      '<span>${_escapeHtml(route.categoryLabel)}</span> &rsaquo; '
      '<span>${_escapeHtml(route.title)}</span>',
    );
  } else {
    sb.writeln(
      '      <a href="/docs/getting-started">Docs</a> &rsaquo; '
      '<span>${_escapeHtml(route.title)}</span>',
    );
  }
  sb.writeln('    </nav>');

  sb.writeln('    <header>');
  sb.writeln('      <h1>${_escapeHtml(h1Text)}</h1>');
  sb.writeln('      <p>${_escapeHtml(route.metaDescription)}</p>');
  sb.writeln(
    '      <p><strong>Package:</strong> <code>${_escapeHtml(route.packageName)}</code> '
    '&middot; <strong>Category:</strong> ${_escapeHtml(route.categoryLabel)} '
    '&middot; <strong>Version:</strong> $_appVersion '
    '&middot; <strong>Layer:</strong> <code>package:flutter/widgets.dart</code> (zero Material/Cupertino lock-in)</p>',
  );
  sb.writeln('    </header>');

  sb.writeln('    <section>');
  sb.writeln('      <h2>Installation &amp; Import</h2>');
  sb.writeln(
    '      <pre><code>flutter pub add ${_escapeHtml(route.packageName)}\n'
    "import 'package:${_escapeHtml(route.packageName)}/${_escapeHtml(route.packageName)}.dart';</code></pre>",
  );
  sb.writeln('    </section>');

  if (apiLines.isNotEmpty) {
    sb.writeln('    <section>');
    sb.writeln(
      route.isWidget
          ? '      <h2>API Parameters &amp; Constructors</h2>'
          : '      <h2>Key Capabilities &amp; APIs</h2>',
    );
    sb.writeln('      <ul>');
    for (final String line in apiLines) {
      sb.writeln('        <li>${_formatInlineMarkdownToHtml(line)}</li>');
    }
    sb.writeln('      </ul>');
    sb.writeln('    </section>');
  }

  sb.writeln('    <section>');
  sb.writeln('      <h2>Dart Usage Example</h2>');
  sb.writeln(
    '      <pre><code class="language-dart">${_escapeHtml(dartSnippet)}</code></pre>',
  );
  sb.writeln('    </section>');

  if (route.isHomepage) {
    final int widgetCount =
        allRoutes.where((_RouteEntry r) => r.isWidget).length;
    sb.writeln('    <section>');
    sb.writeln('      <h2>All $widgetCount Flutter Widgets</h2>');
    sb.writeln('      <ul>');
    for (final _RouteEntry w in allRoutes.where((_RouteEntry r) => r.isWidget)) {
      sb.writeln(
        '        <li><a href="${_escapeHtml(w.canonicalPath)}">${_escapeHtml(w.title)}</a> '
        '(<code>${_escapeHtml(w.packageName)}</code>) — ${_escapeHtml(w.subtitle)}</li>',
      );
    }
    sb.writeln('      </ul>');
    sb.writeln('    </section>');
  } else if (relatedRoutes.isNotEmpty) {
    sb.writeln('    <section>');
    sb.writeln(
      '      <h2>Related ${_escapeHtml(route.categoryLabel)} Pages</h2>',
    );
    sb.writeln('      <ul>');
    for (final _RouteEntry rel in relatedRoutes) {
      sb.writeln(
        '        <li><a href="${_escapeHtml(rel.canonicalPath)}">${_escapeHtml(rel.title)}</a> — ${_escapeHtml(rel.subtitle)}</li>',
      );
    }
    sb.writeln('      </ul>');
    sb.writeln('    </section>');
  }

  sb.writeln('    <nav aria-label="fl-pi Documentation Navigation">');
  sb.writeln('      <h2>Explore fl-pi Documentation</h2>');
  sb.writeln('      <ul>');
  for (final _RouteEntry doc in coreDocsLinks) {
    sb.writeln(
      '        <li><a href="${_escapeHtml(doc.canonicalPath)}">${_escapeHtml(doc.title)}</a></li>',
    );
  }
  sb.writeln('        <li><a href="/llms.txt">llms.txt (AI Index)</a></li>');
  sb.writeln(
    '        <li><a href="/llms-full.txt">llms-full.txt (Complete API Reference)</a></li>',
  );
  sb.writeln(
    '        <li><a href="/.well-known/ard.json">Agentic Resource Discovery (ard.json)</a></li>',
  );
  sb.writeln(
    '        <li><a href="https://pub.dev/packages/${_escapeHtml(route.packageName)}">pub.dev/${_escapeHtml(route.packageName)}</a></li>',
  );
  sb.writeln('        <li><a href="$_repoUrl">GitHub Repository</a></li>');
  sb.writeln('      </ul>');
  sb.writeln('    </nav>');
  sb.writeln('  </main>');

  return sb.toString().trimRight();
}

String _buildSitemapXml(List<_RouteEntry> routes, {required String lastMod}) {
  final StringBuffer sb = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');

  for (final _RouteEntry route in routes) {
    sb
      ..writeln('  <url>')
      ..writeln('    <loc>${_escapeHtml(route.canonicalUrl)}</loc>')
      ..writeln('    <lastmod>$lastMod</lastmod>')
      ..writeln('    <priority>${route.priority}</priority>')
      ..writeln('  </url>');
  }

  sb.writeln('</urlset>');
  return sb.toString();
}

String _escapeHtml(String input) {
  return input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}

String _formatInlineMarkdownToHtml(String input) {
  final String escaped = _escapeHtml(input);
  final String withCode = escaped.replaceAllMapped(
    RegExp(r'`([^`]+)`'),
    (Match m) => '<code>${m.group(1)}</code>',
  );
  return withCode.replaceAllMapped(
    RegExp(r'\*\*([^*]+)\*\*'),
    (Match m) => '<strong>${m.group(1)}</strong>',
  );
}
