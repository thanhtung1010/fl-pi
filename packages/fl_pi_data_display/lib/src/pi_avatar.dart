import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_avatar_constants.dart';
import 'pi_avatar_utils.dart';

/// User or entity avatar with safe URL validation, initials fallback, icon
/// fallback, and optional presence status dot.
class PiAvatar extends StatefulWidget {
  /// Creates a [PiAvatar].
  const PiAvatar({
    super.key,
    this.src,
    this.text,
    this.icon = PiIcons.user,
    this.size = PiAvatarSize.md,
    this.shape = PiAvatarShape.circle,
    this.tone = PiAvatarTone.standard,
    this.status,
    this.semanticLabel,
  });

  /// The src configuration value.
  final String? src;

  /// Primary high-contrast foreground text color.
  final String? text;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData icon;

  /// Visual control size variant.
  final PiAvatarSize size;

  /// Corner and silhouette geometry variant.
  final PiAvatarShape shape;

  /// Semantic color tone.
  final PiAvatarTone tone;

  /// Current semantic status state.
  final PiAvatarStatus? status;

  /// Accessibility label announced by screen readers.
  final String? semanticLabel;

  @override
  State<PiAvatar> createState() => _PiAvatarState();
}

class _PiAvatarState extends State<PiAvatar> {
  bool _imageFailed = false;

  @override
  void didUpdateWidget(PiAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.src != widget.src) {
      _imageFailed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final double dim = piAvatarPixelSizes[widget.size]!;
    final double iconDim = piAvatarIconSizes[widget.size]!;
    final double radius = theme.isPixel
        ? 0
        : (widget.shape == PiAvatarShape.circle
              ? theme.radii.full
              : theme.radii.md);

    final (Color bg, Color fg, Color border) = switch (widget.tone) {
      PiAvatarTone.standard => (c.bgMuted, c.text, c.borderStrong),
      PiAvatarTone.primary => (c.primarySubtle, c.primary, c.sweetBorder),
      PiAvatarTone.success => (c.successBg, c.successText, c.successBorder),
      PiAvatarTone.warning => (c.warningBg, c.warningText, c.warningBorder),
      PiAvatarTone.danger => (c.errorBg, c.errorText, c.errorBorder),
      PiAvatarTone.info => (c.infoBg, c.infoText, c.infoBorder),
    };

    final String? trimmedSrc = widget.src?.trim();
    final bool isSafeSrc = !_imageFailed && isSafePiAvatarSrc(trimmedSrc);
    final bool canUseNetworkImage =
        isSafeSrc &&
        (trimmedSrc!.startsWith('http://') ||
            trimmedSrc.startsWith('https://'));
    final bool canUseDataImage =
        isSafeSrc && piAvatarSafeDataImagePattern.hasMatch(trimmedSrc!);

    final String initials = piAvatarInitials(widget.text);

    Widget inner;
    if (canUseNetworkImage) {
      inner = Image.network(
        trimmedSrc,
        width: dim,
        height: dim,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext ctx, Object error, StackTrace? stackTrace) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_imageFailed) {
              setState(() => _imageFailed = true);
            }
          });
          return _buildFallback(
            theme: theme,
            initials: initials,
            iconDim: iconDim,
            fg: fg,
            dim: dim,
          );
        },
      );
    } else if (canUseDataImage) {
      Uint8List? bytes;
      try {
        final int commaIdx = trimmedSrc.indexOf(',');
        if (commaIdx >= 0) {
          bytes = base64Decode(trimmedSrc.substring(commaIdx + 1));
        }
      } catch (_) {
        bytes = null;
      }
      inner = bytes != null
          ? Image.memory(
              bytes,
              width: dim,
              height: dim,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext ctx, Object error, StackTrace? stackTrace) {
                    return _buildFallback(
                      theme: theme,
                      initials: initials,
                      iconDim: iconDim,
                      fg: fg,
                      dim: dim,
                    );
                  },
            )
          : _buildFallback(
              theme: theme,
              initials: initials,
              iconDim: iconDim,
              fg: fg,
              dim: dim,
            );
    } else {
      inner = _buildFallback(
        theme: theme,
        initials: initials,
        iconDim: iconDim,
        fg: fg,
        dim: dim,
      );
    }

    final Widget avatarBox = Container(
      width: dim,
      height: dim,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: theme.isPixel ? c.borderStrong : border,
          width: theme.borders.thin,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Center(child: inner),
      ),
    );

    if (widget.status == null) {
      return Semantics(
        image: true,
        label: widget.semanticLabel ?? widget.text ?? 'Avatar',
        child: avatarBox,
      );
    }

    final Color dotColor = switch (widget.status!) {
      PiAvatarStatus.online => c.success,
      PiAvatarStatus.busy => c.error,
      PiAvatarStatus.away => c.warning,
      PiAvatarStatus.offline => c.textMuted,
    };

    final double dotDim = widget.size == PiAvatarSize.sm ? 8 : 10;

    return Semantics(
      image: true,
      label: widget.semanticLabel ?? widget.text ?? 'Avatar',
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          avatarBox,
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: dotDim,
              height: dotDim,
              decoration: BoxDecoration(
                color: dotColor,
                borderRadius: BorderRadius.circular(
                  theme.isPixel ? 0 : theme.radii.full,
                ),
                border: Border.all(color: c.surface, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallback({
    required PiTheme theme,
    required String initials,
    required double iconDim,
    required Color fg,
    required double dim,
  }) {
    if (initials.isNotEmpty) {
      return Center(
        child: Text(
          initials,
          textAlign: TextAlign.center,
          textHeightBehavior: piNormalizedTextHeightBehavior,
          style: theme.typography.caption.copyWith(
            fontSize: dim * 0.36,
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      );
    }
    return Center(
      child: PiIcon(widget.icon, size: iconDim, color: fg),
    );
  }
}

/// Overlapping group of [PiAvatar] items with a `+N` overflow badge.
class PiAvatarGroup extends StatelessWidget {
  /// Creates a [PiAvatarGroup].
  const PiAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = PiAvatarSize.md,
  });

  /// The avatars configuration value.
  final List<PiAvatar> avatars;

  /// Maximum allowed numeric value or visible item count.
  final int max;

  /// Visual control size variant.
  final PiAvatarSize size;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final double dim = piAvatarPixelSizes[size]!;
    final double overlap = dim * 0.28;
    final int visibleCount = avatars.length > max ? max : avatars.length;
    final int overflow = avatars.length - visibleCount;
    final int totalSlots = visibleCount + (overflow > 0 ? 1 : 0);

    if (totalSlots == 0) {
      return const SizedBox.shrink();
    }

    final double totalWidth = dim + (totalSlots - 1) * (dim - overlap);

    return SizedBox(
      width: totalWidth,
      height: dim,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = 0; i < visibleCount; i++)
            Positioned(
              left: i * (dim - overlap),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    theme.isPixel ? 0 : theme.radii.full,
                  ),
                  border: Border.all(color: c.surface, width: 2),
                ),
                child: avatars[i],
              ),
            ),
          if (overflow > 0)
            Positioned(
              left: visibleCount * (dim - overlap),
              child: Container(
                width: dim,
                height: dim,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primarySubtle,
                  borderRadius: BorderRadius.circular(
                    theme.isPixel ? 0 : theme.radii.full,
                  ),
                  border: Border.all(color: c.surface, width: 2),
                ),
                child: Text(
                  '+$overflow',
                  textAlign: TextAlign.center,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.caption.copyWith(
                    fontSize: dim * 0.34,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: c.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
