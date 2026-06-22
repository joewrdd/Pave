import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Per-screen build/lifecycle profiler for debug builds.
///
/// Wrap a screen and `flutter run` will print:
///   - Mount + first-frame events.
///   - Per-build elapsed time (warns when >16ms = jank).
///   - Lifecycle state changes.
///   - Total builds + lifetime on dispose.
///   - Warning if >10 builds (potential rebuild storm).
///
/// Auto-attached to every route by `AppRoutes._wrapWithPerformanceTracking`
/// in `routes/app_routes.dart`. Zero overhead in release builds.
class PerformanceTracker extends StatefulWidget {
  const PerformanceTracker({
    required this.screenName,
    required this.child,
    super.key,
  });

  final String screenName;
  final Widget child;

  @override
  State<PerformanceTracker> createState() => _PerformanceTrackerState();
}

class _PerformanceTrackerState extends State<PerformanceTracker>
    with WidgetsBindingObserver {
  late final Stopwatch _buildStopwatch;
  late final Stopwatch _lifetimeStopwatch;
  int _buildCount = 0;

  @override
  void initState() {
    super.initState();
    _buildStopwatch = Stopwatch();
    _lifetimeStopwatch = Stopwatch();

    if (kDebugMode) {
      WidgetsBinding.instance.addObserver(this);
      _lifetimeStopwatch.start();
      debugPrint('🚀 [PERF] ${widget.screenName} initialized');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        debugPrint('📊 [PERF] ${widget.screenName} first frame rendered');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      _buildStopwatch.start();
      _buildCount++;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _buildStopwatch.stop();
        final ms = _buildStopwatch.elapsedMilliseconds;
        if (ms > 16) {
          debugPrint(
            '⚠️  [PERF] ${widget.screenName} build #$_buildCount took ${ms}ms (>16ms threshold)',
          );
        } else {
          debugPrint(
            '✅ [PERF] ${widget.screenName} build #$_buildCount took ${ms}ms',
          );
        }
        _buildStopwatch.reset();
      });
    }
    return widget.child;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kDebugMode) {
      debugPrint(
        '🔄 [PERF] ${widget.screenName} app state → $state',
      );
    }
  }

  @override
  void dispose() {
    if (kDebugMode) {
      WidgetsBinding.instance.removeObserver(this);
      _lifetimeStopwatch.stop();
      debugPrint(
        '🏁 [PERF] ${widget.screenName} disposed after ${_lifetimeStopwatch.elapsedMilliseconds}ms',
      );
      debugPrint('📈 [PERF] ${widget.screenName} total builds: $_buildCount');
      if (_buildCount > 10) {
        debugPrint(
          '⚠️  [PERF] ${widget.screenName} rebuilt $_buildCount times — consider optimization',
        );
      }
    }
    super.dispose();
  }
}
