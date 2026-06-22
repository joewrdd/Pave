import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// Platform / device utility helpers.
class DeviceUtils {
  DeviceUtils._();

  static BuildContext? get _ctx => Get.context;

  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).requestFocus(FocusNode());
  }

  static Future<void> setStatusBarColor(Color color) async {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: color),
    );
  }

  static bool isLandscapeOrientation(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.landscape;

  static bool isPortraitOrientation(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.portrait;

  static void setFullScreen(bool enable) {
    SystemChrome.setEnabledSystemUIMode(
      enable ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  static double getPixelRatio() {
    final c = _ctx;
    if (c == null) return 1.0;
    return MediaQuery.of(c).devicePixelRatio;
  }

  static double getBottomNavigationBarHeight() => kBottomNavigationBarHeight;
  static double getAppBarHeight() => kToolbarHeight;

  static Future<bool> isKeyboardVisible() async {
    final c = _ctx;
    if (c == null) return false;
    return View.of(c).viewInsets.bottom > 0;
  }

  static void vibrate(Duration duration) {
    HapticFeedback.vibrate();
    Future<void>.delayed(duration, HapticFeedback.vibrate);
  }

  static Future<void> setPreferredOrientations(
    List<DeviceOrientation> orientations,
  ) =>
      SystemChrome.setPreferredOrientations(orientations);

  static void hideStatusBar() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  }

  static void showStatusBar() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  static bool isIOS() => Platform.isIOS;
  static bool isAndroid() => Platform.isAndroid;

  static Future<void> launchUrl(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      throw 'Could Not Launch $url';
    }
  }

  /// Platform-aware image source picker (gallery vs camera).
  /// Returns the picked source or null on dismissal.
  ///
  /// For starter: returns String? — `'gallery'` or `'camera'`. The camera
  /// module wires this to `image_picker.ImageSource` when enabled.
  static Future<String?> selectImageSource(BuildContext context) async {
    if (kIsWeb) return null;
    if (Platform.isIOS) {
      return showCupertinoModalPopup<String>(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          title: const Text('Select Image Source'),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop('gallery'),
              child: const Text('Gallery'),
            ),
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop('camera'),
              child: const Text('Camera'),
            ),
          ],
        ),
      );
    }
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Image Source'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('gallery'),
            child: const Text('Gallery'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('camera'),
            child: const Text('Camera'),
          ),
        ],
      ),
    );
  }
}
