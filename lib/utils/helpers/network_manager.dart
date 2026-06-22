import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../loaders/loaders.dart';

/// Connectivity monitor with debounced toast notifications.
///
/// Registered as a permanent service in `InfraBindings`. Reactive — listen
/// to `connectionStatus` (RxList) for stream-based updates, or call
/// `isConnected()` for an imperative check.
class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.find();

  final Connectivity _connectivity = Connectivity();
  late final StreamSubscription<List<ConnectivityResult>>
      _connectivitySubscription;

  final RxList<ConnectivityResult> _connectionStatus =
      <ConnectivityResult>[].obs;
  RxList<ConnectivityResult> get connectionStatus => _connectionStatus;

  bool _wasConnected = true;

  Timer? _debounceTimer;

  /// Debounce window — prevents toast spam during rapid connectivity churn.
  static const int _debounceMs = 2000;

  /// User-facing toggle. Disable to stop showing connectivity toasts.
  bool showConnectivityToasts = true;

  @override
  void onInit() {
    super.onInit();
    _initConnectionState();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  Future<void> _initConnectionState() async {
    _wasConnected = await isConnected();
    if (kDebugMode) {
      debugPrint('[NetworkManager] Initial connection state: $_wasConnected');
    }
  }

  Future<void> _updateConnectionStatus(
    List<ConnectivityResult> result,
  ) async {
    _connectionStatus.value = result;

    final isCurrentlyConnected = !result.contains(ConnectivityResult.none);

    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      const Duration(milliseconds: _debounceMs),
      () => _handleConnectivityChange(isCurrentlyConnected),
    );
  }

  void _handleConnectivityChange(bool isCurrentlyConnected) {
    if (_wasConnected && !isCurrentlyConnected) {
      if (showConnectivityToasts) {
        Loaders.warningSnackBar(message: 'No Internet Connection');
      }
      if (kDebugMode) debugPrint('[NetworkManager] Connection lost');
    } else if (!_wasConnected && isCurrentlyConnected) {
      if (showConnectivityToasts) {
        Loaders.successSnackBar(message: 'Connection Restored', duration: 2);
      }
      if (kDebugMode) debugPrint('[NetworkManager] Connection restored');
    }
    _wasConnected = isCurrentlyConnected;
  }

  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return !result.any((e) => e == ConnectivityResult.none);
    } on PlatformException {
      return false;
    }
  }

  /// Human-readable connection type description.
  String get connectionType {
    if (_connectionStatus.contains(ConnectivityResult.wifi)) return 'WiFi';
    if (_connectionStatus.contains(ConnectivityResult.mobile)) {
      return 'Mobile Data';
    }
    if (_connectionStatus.contains(ConnectivityResult.ethernet)) {
      return 'Ethernet';
    }
    if (_connectionStatus.contains(ConnectivityResult.none)) {
      return 'No Connection';
    }
    return 'Unknown';
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
