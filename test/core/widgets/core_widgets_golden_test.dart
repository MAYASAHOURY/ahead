@Tags(['golden'])
library;

import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_he.dart';
import 'widget_gallery.dart';

/// The golden images were generated on Windows. Linux CI renders fonts
/// differently (2.26% / 3.01% pixel diff on PR #27, above the 0.5% tolerance),
/// so these run only on Windows until a Linux golden job regenerates them on
/// ubuntu-latest (requested from Maya, owner of .github/). Remove the skip then.
final Object _skipOffWindows = Platform.isWindows
    ? false
    : 'Goldens are Windows-generated; skipped on non-Windows hosts until a '
          'Linux golden job exists (see PR #27).';

/// Goldens for the core design-system widgets in Hebrew (RTL).
/// Regenerate after an intended visual change (on Windows, for now):
///   flutter test --update-goldens --tags golden
void main() {
  group('core widget goldens', skip: _skipOffWindows, () {
    testWidgets('core widgets, Hebrew, 100% text', (tester) async {
      usePhoneView(tester, size: const Size(360, 1100));
      await pumpHe(
        tester,
        const RepaintBoundary(child: CoreWidgetGallery(includeDisabled: true)),
      );

      await expectLater(
        find.byType(CoreWidgetGallery),
        matchesGoldenFile('goldens/core_widgets_he.png'),
      );
    });

    testWidgets('core widgets, Hebrew, 200% text', (tester) async {
      useTextScale(tester, 2);
      usePhoneView(tester, size: const Size(360, 2000));
      await pumpHe(
        tester,
        const RepaintBoundary(child: CoreWidgetGallery(includeDisabled: true)),
      );

      await expectLater(
        find.byType(CoreWidgetGallery),
        matchesGoldenFile('goldens/core_widgets_he_200.png'),
      );
    });
  });
}
