import 'pi_docs_constants.dart';

/// Normalizes a browser pathname by stripping query/hash fragments, collapsing
/// trailing slashes, and ensuring a leading `/`.
String normalizePiDocsRoutePath(String rawPath) {
  final String withoutFragment = rawPath.split('#').first.split('?').first;
  String normalized = withoutFragment.trim();
  if (normalized.isEmpty) {
    return '/';
  }
  if (!normalized.startsWith('/')) {
    normalized = '/$normalized';
  }
  while (normalized.length > 1 && normalized.endsWith('/')) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  return normalized.toLowerCase();
}

/// Resolves a clean URL pathname (e.g. `/`, `/docs/theme`, `/theme-builder`,
/// `/templates`, `/widgets/table`, `/widgets/pi-table`) to its [PiDocsPage].
///
/// Returns `null` when [rawPath] does not match any known docs or widget route.
PiDocsPage? resolvePiDocsPageFromPath(String rawPath) {
  final String path = normalizePiDocsRoutePath(rawPath);
  if (path == '/' || path == '/docs' || path == '/docs/overview') {
    return PiDocsPage.overview;
  }
  if (path == '/theme-builder' || path == '/docs/theme-builder') {
    return PiDocsPage.themeBuilder;
  }
  if (path == '/templates' || path == '/docs/templates') {
    return PiDocsPage.templates;
  }
  if (path == '/widgets/address-picker' ||
      path == '/widgets/pi-address-picker' ||
      path == '/widgets/geo-picker' ||
      path == '/widgets/pi-geo-picker') {
    return PiDocsPage.address;
  }

  for (final PiDocsPage page in PiDocsPage.values) {
    if (page.routePath == path) {
      return page;
    }
  }

  if (path.startsWith('/widgets/pi-')) {
    final String strippedId = path.substring('/widgets/pi-'.length);
    for (final PiDocsPage page in PiDocsPage.values) {
      if (page.tab == PiDocsTab.widgets && page.id == strippedId) {
        return page;
      }
    }
  }

  return null;
}
