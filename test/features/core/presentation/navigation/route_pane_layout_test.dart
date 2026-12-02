import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EdgeInsets, MediaQueryData;

import 'package:cordato/features/core/presentation/navigation/route_pane_layout.dart';

void main() {
  test('compact windows cannot split even when a fold is reported', () {
    const crease = DisplayFeature(
      bounds: Rect.fromLTRB(200, 0, 200, 800),
      type: .fold,
      state: .postureFlat,
    );

    expect(
      RoutePaneLayout.split(
        const MediaQueryData(size: Size(400, 800), displayFeatures: [crease]),
      ),
      isNull,
    );
  });

  test('wide windows split evenly without a vertical fold', () {
    const tabletop = DisplayFeature(
      bounds: Rect.fromLTRB(0, 450, 840, 450),
      type: .fold,
      state: .postureHalfOpened,
    );

    final layout = RoutePaneLayout.split(
      const MediaQueryData(size: Size(840, 900), displayFeatures: [tabletop]),
    )!;

    expect(layout.left, const Rect.fromLTRB(0, 0, 414, 900));
    expect(layout.right, const Rect.fromLTRB(426, 0, 840, 900));
  });

  test('a vertical hinge occupies the gap between the two panes', () {
    const hinge = DisplayFeature(
      bounds: Rect.fromLTRB(385, 0, 407, 900),
      type: .hinge,
      state: .postureHalfOpened,
    );

    final layout = RoutePaneLayout.split(
      const MediaQueryData(size: Size(840, 900), displayFeatures: [hinge]),
    )!;

    expect(layout.left.right, hinge.bounds.left);
    expect(layout.right.left, hinge.bounds.right);
  });

  test('an off-center hinge can leave too little space for one pane', () {
    const hinge = DisplayFeature(
      bounds: Rect.fromLTRB(310, 0, 325, 900),
      type: .hinge,
      state: .postureHalfOpened,
    );

    expect(
      RoutePaneLayout.split(
        const MediaQueryData(size: Size(840, 900), displayFeatures: [hinge]),
      ),
      isNull,
    );
  });

  test('Duo inner portrait can split with room for both panes', () {
    final layout = RoutePaneLayout.split(
      const MediaQueryData(size: Size(669, 951)),
    )!;

    expect(layout.left.width, 328.5);
    expect(layout.right.width, 328.5);
  });

  test('asymmetric safe areas leave equally wide content', () {
    const media = MediaQueryData(
      size: Size(951, 669),
      padding: EdgeInsets.only(right: 84),
      viewPadding: EdgeInsets.only(right: 84),
    );
    final layout = RoutePaneLayout.split(media)!;

    expect(layout.left.width, 427.5);
    expect(layout.right.width - 84, 427.5);
  });

  test('safe area can rule out splitting an otherwise wide window', () {
    expect(
      RoutePaneLayout.split(
        const MediaQueryData(
          size: Size(669, 951),
          viewPadding: EdgeInsets.only(right: 30),
        ),
      ),
      isNull,
    );
  });

  test(
    'right pane keeps keyboard and outer safe area, excluding the hinge',
    () {
      const media = MediaQueryData(
        size: Size(840, 900),
        padding: EdgeInsets.fromLTRB(24, 30, 18, 0),
        viewInsets: EdgeInsets.only(bottom: 300),
        displayFeatures: [
          DisplayFeature(
            bounds: Rect.fromLTRB(385, 0, 407, 900),
            type: .hinge,
            state: .postureHalfOpened,
          ),
        ],
      );
      final layout = RoutePaneLayout.split(media)!;

      final right = RoutePaneLayout.mediaFor(media, layout.right);

      expect(right.size, const Size(433, 900));
      expect(right.padding, const EdgeInsets.only(top: 30, right: 18));
      expect(right.viewInsets.bottom, 300);
      expect(right.displayFeatures, isEmpty);
    },
  );
}
