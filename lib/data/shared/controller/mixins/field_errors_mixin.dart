import 'package:get/get.dart';

import 'package:pave/utils/error/app_exception.dart';

import '../base_controller.dart';

/// Reactive field-keyed validation errors.
///
/// Consume in widgets via:
/// ```dart
/// Obx(() => MyField(
///   error: controller.fieldError('email'),
/// ))
/// ```
mixin FieldErrorsMixin on BaseController {
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  void initFieldErrors() {
    registerDisposer(_disposeFieldErrors);
  }

  bool hasFieldError(String key) => fieldErrors.containsKey(key);
  String? fieldError(String key) => fieldErrors[key];

  void clearFieldErrors() => fieldErrors.clear();
  void clearFieldError(String key) => fieldErrors.remove(key);

  /// Pull field errors from a [ValidationException] response.
  void applyFieldErrors(AppException e) {
    if (e is ValidationException && e.fieldErrors != null) {
      fieldErrors.addAll(e.fieldErrors!);
    }
  }

  void _disposeFieldErrors() {
    fieldErrors.close();
  }
}
