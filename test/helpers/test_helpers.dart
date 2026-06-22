import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Set up a clean GetX environment for unit + widget tests.
///
/// Call in `setUp` of every test that uses any GetX state.
Future<void> setupTestEnvironment() async {
  Get.testMode = true;

  // Reset GetX registry between tests.
  Get.reset();

  // Initialize logger so app code that calls Log.* doesn't crash.
  LoggerService.configureDefault();

  // Reset LocalStorage so each test starts fresh.
  LocalStorage.resetForTesting();
}

Future<void> cleanupTestEnvironment() async {
  Get.reset();
}

/// Wrap a widget in a minimal `GetMaterialApp` for widget tests.
Future<void> pumpApp(
  WidgetTester tester, {
  required Widget child,
  Bindings? initialBinding,
}) async {
  await tester.pumpWidget(
    GetMaterialApp(
      home: Scaffold(body: child),
      initialBinding: initialBinding,
    ),
  );
  await tester.pump();
}
