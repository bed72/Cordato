import 'dart:ui' show DisplayFeature;

import 'package:material_ui/material_ui.dart';

final class const RoutePaneLayout._({
  required final Rect left,
  required final Rect right,
}) {
  static const double _gapWidth = 12.0;
  static const double _minimumPaneWidth = 320.0;

  static RoutePaneLayout? split(MediaQueryData media) {
    final size = media.size;
    final safeLeft = media.viewPadding.left;
    final safeRight = size.width - media.viewPadding.right;
    if (safeRight - safeLeft < 2 * _minimumPaneWidth + _gapWidth) {
      return null;
    }

    final center = (safeLeft + safeRight) / 2;
    double gapLeft = center - _gapWidth / 2;
    double gapRight = center + _gapWidth / 2;
    for (final feature in media.displayFeatures) {
      final bounds = feature.bounds;
      final isVerticalSeparation =
          (feature.type == .hinge || feature.type == .fold) &&
          bounds.height > bounds.width &&
          bounds.height >= size.height / 2;
      if (isVerticalSeparation) {
        final halfGap = bounds.width >= _gapWidth
            ? bounds.width / 2
            : _gapWidth / 2;
        gapLeft = bounds.center.dx - halfGap;
        gapRight = bounds.center.dx + halfGap;
        break;
      }
    }

    if (gapLeft - safeLeft < _minimumPaneWidth ||
        safeRight - gapRight < _minimumPaneWidth) {
      return null;
    }

    return RoutePaneLayout._(
      left: Rect.fromLTRB(0, 0, gapLeft, size.height),
      right: Rect.fromLTRB(gapRight, 0, size.width, size.height),
    );
  }

  static MediaQueryData mediaFor(MediaQueryData media, Rect bounds) {
    final paneMedia = media.removeDisplayFeatures(bounds);
    if (identical(paneMedia, media)) {
      return media;
    }

    return paneMedia.copyWith(
      size: bounds.size,
      displayFeatures: [
        for (final feature in paneMedia.displayFeatures)
          DisplayFeature(
            bounds: feature.bounds.intersect(bounds).shift(-bounds.topLeft),
            type: feature.type,
            state: feature.state,
          ),
      ],
    );
  }
}
