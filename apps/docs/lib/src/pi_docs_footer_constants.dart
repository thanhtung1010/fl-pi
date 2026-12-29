import 'package:fl_pi/fl_pi.dart';

/// Descriptor for an entry inside the 3-column NG-ZORRO-style docs footer.
class PiDocsFooterLink {
  const PiDocsFooterLink({
    required this.label,
    this.subtitle,
    this.url,
    this.opensFeedback = false,
  });

  final String label;
  final String? subtitle;
  final String? url;
  final bool opensFeedback;
}

/// Column definition inside the 3-column docs footer.
class PiDocsFooterColumn {
  const PiDocsFooterColumn({
    required this.title,
    required this.icon,
    required this.links,
  });

  final String title;
  final PiIconData icon;
  final List<PiDocsFooterLink> links;
}

/// Static constants for the NG-ZORRO-style 3-column docs footer and feedback modal.
abstract final class PiDocsFooterConstants {
  static const String copyrightLine = 'Made with ❤️ by Tùng Trịnh';
  static const String feedbackEmail = 'tungthedev@gmail.com';
  static const String githubHost = 'github.com';
  static const String githubIssuesPath = '/thanhtung1010/fl-pi/issues/new';
  static const int minSummaryLength = 3;
  static const int maxSummaryLength = 140;
  static const int maxDetailsLength = 2000;

  /// Matches ASCII control characters (except newline and tab).
  static final RegExp controlCharPattern = RegExp(
    r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]',
  );

  /// Matches sensitive local filesystem paths (`file://`, macOS/Linux home
  /// paths, Windows drive paths) so they are redacted before building external
  /// feedback URLs.
  static final RegExp localPathPattern = RegExp(
    r'(?:file://[^\s]+|/(?:Users|home|var|tmp|private|etc|opt)/[^\s]+|[A-Za-z]:\\[^\s]+)',
    caseSensitive: false,
  );

  static const List<PiDocsFooterColumn> columns = <PiDocsFooterColumn>[
    PiDocsFooterColumn(
      title: 'Resources',
      icon: PiIcons.layers,
      links: <PiDocsFooterLink>[
        PiDocsFooterLink(
          label: 'ng-pi',
          subtitle: 'Angular',
          url: 'https://ng-pi.tfe.id.vn',
        ),
        PiDocsFooterLink(label: 'Flutter', url: 'https://flutter.dev'),
        PiDocsFooterLink(label: 'Dart', url: 'https://dart.dev'),
        PiDocsFooterLink(
          label: 'pub.dev Packages',
          url: 'https://pub.dev/publishers/tfe.id.vn/packages',
        ),
      ],
    ),
    PiDocsFooterColumn(
      title: 'Contact',
      icon: PiIcons.mail,
      links: <PiDocsFooterLink>[
        PiDocsFooterLink(
          label: 'GitHub',
          url: 'https://github.com/thanhtung1010/fl-pi',
        ),
        PiDocsFooterLink(
          label: 'Discussions',
          url: 'https://github.com/thanhtung1010/fl-pi/discussions',
        ),
        PiDocsFooterLink(label: 'Email', url: 'mailto:tungthedev@gmail.com'),
        PiDocsFooterLink(label: 'Portfolio', url: 'https://tfe.id.vn'),
      ],
    ),
    PiDocsFooterColumn(
      title: 'Help',
      icon: PiIcons.info,
      links: <PiDocsFooterLink>[
        PiDocsFooterLink(
          label: 'Changelog',
          url: 'https://github.com/thanhtung1010/fl-pi/releases',
        ),
        PiDocsFooterLink(
          label: 'Bug Report',
          url: 'https://github.com/thanhtung1010/fl-pi/issues/new',
        ),
        PiDocsFooterLink(label: 'Send Feedback', opensFeedback: true),
        PiDocsFooterLink(
          label: 'llms.txt',
          url: 'https://fl-pi.tfe.id.vn/llms.txt',
        ),
        PiDocsFooterLink(
          label: 'Agent Skill',
          url: 'https://github.com/thanhtung1010/fl-pi-skills',
        ),
      ],
    ),
  ];

  static const List<PiSelectOption<String>> feedbackCategories =
      <PiSelectOption<String>>[
        PiSelectOption<String>(
          value: 'Feature Request',
          label: 'Feature Request',
        ),
        PiSelectOption<String>(value: 'Bug Report', label: 'Bug Report'),
        PiSelectOption<String>(
          value: 'Documentation',
          label: 'Documentation & Examples',
        ),
        PiSelectOption<String>(
          value: 'Design & Tokens',
          label: 'Design Tokens & Presets',
        ),
      ];
}
