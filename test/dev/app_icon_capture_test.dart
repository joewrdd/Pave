import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/utils/constants/colors.dart';

/// Generates the launcher icon from our actual companion avatar. Run:
///   flutter test test/dev/app_icon_capture_test.dart
/// then: dart run flutter_launcher_icons
void main() {
  Future<void> capture(
    WidgetTester tester, {
    required Widget child,
    required String path,
  }) async {
    const size = 1024.0;
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: SizedBox(width: size, height: size, child: child),
        ),
      ),
    );
    // Advance into the breathing animation to a representative frame.
    await tester.pump(const Duration(milliseconds: 1500));

    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    // PNG encoding must run on the real async clock, not the fake test clock.
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asUint8List();
    });

    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes as Uint8List);
  }

  testWidgets('generate launcher icons from avatar', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1024, 1024);
    addTearDown(tester.view.reset);

    // Full-bleed icon: avatar on pure black.
    await capture(
      tester,
      path: 'assets/icon/app_icon.png',
      child: Container(
        color: ConstantColors.chBlack,
        alignment: Alignment.center,
        child: const PaveAssistantAvatar(
          state: PaveAvatarState.happy,
          size: 800,
          showParticles: false,
          showGlow: true,
        ),
      ),
    );

    // Android adaptive foreground: avatar on transparent, inset for safe zone.
    await capture(
      tester,
      path: 'assets/icon/app_icon_foreground.png',
      child: const Center(
        child: PaveAssistantAvatar(
          state: PaveAvatarState.happy,
          size: 640,
          showParticles: false,
          showGlow: true,
        ),
      ),
    );

    // Dispose live tickers before teardown.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
