import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/dev/pave_gallery_screen.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';
import 'package:pave/utils/theme/responsive/responsive_tier.dart';
import 'package:pave/utils/theme/theme.dart';

/// Dev capture harness — renders the Phase 0 gallery to a PNG golden so the
/// design can be reviewed without a device. Run:
///   flutter test --update-goldens test/dev/gallery_capture_test.dart
void main() {
  testWidgets('capture pave gallery', (tester) async {
    // Load the real bundled fonts so typography renders as shipped.
    Future<void> loadFont(String family, String path) async {
      final bytes = File(path).readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(bytes.buffer.asByteData()));
      await loader.load();
    }

    await loadFont('Inter', 'assets/fonts/Inter.ttf');
    await loadFont('Inconsolata', 'assets/fonts/Inconsolata.ttf');

    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(430 * 2, 3050 * 2);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppThemeBuilder.buildTheme(Brightness.dark, ResponsiveTier.large),
        home: const PaveGalleryScreen(),
      ),
    );

    // Advance into the animations to a representative frame (controllers repeat,
    // so we must NOT pumpAndSettle).
    await tester.pump(const Duration(milliseconds: 900));

    await expectLater(
      find.byType(PaveGalleryScreen),
      matchesGoldenFile('goldens/pave_gallery.png'),
    );

    // Dispose live tickers before teardown.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('capture icon style board', (tester) async {
    Future<void> loadFont(String family, String path) async {
      final bytes = File(path).readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(bytes.buffer.asByteData()));
      await loader.load();
    }

    await loadFont('Inter', 'assets/fonts/Inter.ttf');

    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(720 * 3, 560 * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppThemeBuilder.buildTheme(Brightness.dark, ResponsiveTier.large),
        home: const _IconBoard(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await expectLater(
      find.byType(_IconBoard),
      matchesGoldenFile('goldens/pave_icon_styles.png'),
    );
  });
}

class _IconBoard extends StatelessWidget {
  const _IconBoard();

  static const _shapes = [
    PaveIconShape.home,
    PaveIconShape.discover,
    PaveIconShape.search,
    PaveIconShape.profile,
    PaveIconShape.save,
    PaveIconShape.send,
    PaveIconShape.aiMark,
    PaveIconShape.chat,
  ];

  @override
  Widget build(BuildContext context) {
    Widget styleRow(String label, PaveIconStyle style) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.textStyles.titleMedium?.copyWith(
                  color: ConstantColors.neonVolt,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final s in _shapes) PaveIcon(s, size: 44, style: style),
                ],
              ),
            ],
          ),
        );

    return Scaffold(
      backgroundColor: ConstantColors.chBlack,
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ICON STYLE DIRECTIONS',
              style: context.textStyles.labelMedium?.copyWith(
                color: context.appColors.textSecondary,
                letterSpacing: 1.6,
              ),
            ),
            styleRow('A · Circuit  (line + single neon node)', PaveIconStyle.circuit),
            const Divider(color: ConstantColors.chCharcoal, height: 1),
            styleRow('B · Duotone glow  (neon + forest + halo)',
                PaveIconStyle.duotoneGlow),
            const Divider(color: ConstantColors.chCharcoal, height: 1),
            styleRow('C · Constellation  (node-graph / AI)',
                PaveIconStyle.constellation),
          ],
        ),
      ),
    );
  }
}
