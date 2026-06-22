import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../base_controller.dart';

/// Auto-scrolls focused fields above the keyboard, accounting for a fixed
/// header (top bar) and a fixed save bar at the bottom.
///
/// Usage:
/// ```dart
/// class MyFormController extends BaseController with KeyboardAwareScrollMixin {
///   @override
///   void onInit() {
///     super.onInit();
///     initKeyboardAwareScroll();
///   }
///
///   void onFieldFocus(GlobalKey fieldKey, FocusNode focusNode) {
///     bindField(fieldKey: fieldKey, focusNode: focusNode);
///   }
/// }
/// ```
mixin KeyboardAwareScrollMixin on BaseController {
  static const Duration _scrollDuration = Duration(milliseconds: 220);
  static const Duration _settleDuration = Duration(milliseconds: 80);
  static const double _viewportGap = 12;

  final ScrollController keyboardScrollController = ScrollController();
  final RxDouble keyboardScrollOffset = 0.0.obs;
  final GlobalKey scrollViewportKey = GlobalKey();
  final GlobalKey headerKey = GlobalKey();
  final GlobalKey saveBarKey = GlobalKey();

  final _KeyboardMetricsObserver _observer = _KeyboardMetricsObserver();
  Timer? _metricsDebounce;
  GlobalKey? _activeFieldKey;
  FocusNode? _activeFocusNode;

  void initKeyboardAwareScroll() {
    _observer.onMetrics = _handleMetricsChanged;
    WidgetsBinding.instance.addObserver(_observer);
    keyboardScrollController.addListener(_syncScrollOffset);
    registerDisposer(_disposeKeyboardAwareScroll);
  }

  void bindField({required GlobalKey fieldKey, required FocusNode focusNode}) {
    focusNode.addListener(() {
      if (!focusNode.hasFocus) return;
      _activeFieldKey = fieldKey;
      _activeFocusNode = focusNode;
      _scheduleAlignment();
    });
  }

  void clearActiveField() {
    _activeFieldKey = null;
    _activeFocusNode = null;
  }

  void jumpScrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!keyboardScrollController.hasClients) return;
      keyboardScrollController.jumpTo(0);
    });
  }

  void _syncScrollOffset() {
    keyboardScrollOffset.value = keyboardScrollController.offset;
  }

  void _handleMetricsChanged() {
    if (isClosed) return;
    final focusNode = _activeFocusNode;
    if (focusNode == null || !focusNode.hasFocus) return;
    _metricsDebounce?.cancel();
    _metricsDebounce = Timer(_settleDuration, () {
      if (isClosed) return;
      _scheduleAlignment();
    });
  }

  void _scheduleAlignment() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed) return;
      final fieldKey = _activeFieldKey;
      final focusNode = _activeFocusNode;
      if (fieldKey == null || focusNode == null || !focusNode.hasFocus) return;
      _alignField(fieldKey: fieldKey, focusNode: focusNode);
    });
  }

  void _alignField({
    required GlobalKey fieldKey,
    required FocusNode focusNode,
  }) {
    if (!focusNode.hasFocus) return;
    final fieldBox = fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final viewportBox =
        scrollViewportKey.currentContext?.findRenderObject() as RenderBox?;
    final headerBox =
        headerKey.currentContext?.findRenderObject() as RenderBox?;
    final saveBarBox =
        saveBarKey.currentContext?.findRenderObject() as RenderBox?;

    if (fieldBox == null ||
        viewportBox == null ||
        headerBox == null ||
        saveBarBox == null ||
        !keyboardScrollController.hasClients) {
      return;
    }

    final fieldTop = fieldBox.localToGlobal(Offset.zero).dy;
    final fieldBottom = fieldTop + fieldBox.size.height;
    final viewportTop = viewportBox.localToGlobal(Offset.zero).dy;
    final viewportBottom = viewportTop + viewportBox.size.height;
    final headerBottom = headerBox.localToGlobal(Offset.zero).dy +
        headerBox.size.height +
        _viewportGap;
    final saveBarTop = saveBarBox.localToGlobal(Offset.zero).dy - _viewportGap;

    final visibleTop = headerBottom.clamp(viewportTop, viewportBottom);
    final visibleBottom = saveBarTop.clamp(viewportTop, viewportBottom);
    if (visibleBottom <= visibleTop) return;

    var delta = 0.0;
    if (fieldBottom > visibleBottom) {
      delta = fieldBottom - visibleBottom;
    } else if (fieldTop < visibleTop) {
      delta = fieldTop - visibleTop;
    } else {
      return;
    }

    final target = (keyboardScrollController.offset + delta)
        .clamp(
          keyboardScrollController.position.minScrollExtent,
          keyboardScrollController.position.maxScrollExtent,
        )
        .toDouble();
    if ((target - keyboardScrollController.offset).abs() < 1) return;

    keyboardScrollController.animateTo(
      target,
      duration: _scrollDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _disposeKeyboardAwareScroll() {
    _metricsDebounce?.cancel();
    WidgetsBinding.instance.removeObserver(_observer);
    keyboardScrollController.removeListener(_syncScrollOffset);
    keyboardScrollController.dispose();
    keyboardScrollOffset.close();
  }
}

class _KeyboardMetricsObserver with WidgetsBindingObserver {
  VoidCallback? onMetrics;

  @override
  void didChangeMetrics() => onMetrics?.call();
}
