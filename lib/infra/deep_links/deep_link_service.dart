import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:get/get.dart';

import 'package:pave/infra/logging/logger.dart';

import 'deep_link_event.dart';
import 'deep_link_parser.dart';
import 'i_deep_link_service.dart';

/// app_links backed implementation of [IDeepLinkService].
///
/// Lifecycle:
///   1. App boot: [onInit] subscribes to the live URI stream.
///   2. Cold start: caller invokes [getInitialLink] once after Get.find,
///      typically inside the root navigator's redirect handler.
///   3. Each incoming URI runs through registered parsers (LIFO order);
///      the first non-null match is broadcast through [linkStream].
///
/// Keep parser registration in feature bootstrap, not here, so the service
/// stays generic.
class DeepLinkService extends GetxService implements IDeepLinkService {
  DeepLinkService({String? scheme}) : _defaultScheme = scheme {
    _parsers.add(DefaultDeepLinkParser(scheme: scheme));
  }

  static const _tag = 'DeepLinkService';

  final String? _defaultScheme;
  final AppLinks _appLinks = AppLinks();
  final List<DeepLinkParser> _parsers = [];
  final StreamController<DeepLinkEvent> _events =
      StreamController<DeepLinkEvent>.broadcast();

  StreamSubscription<Uri>? _sub;
  bool _started = false;

  String? get defaultScheme => _defaultScheme;

  @override
  Stream<DeepLinkEvent> get linkStream => _events.stream;

  @override
  void registerParser(DeepLinkParser parser) {
    _parsers.insert(0, parser);
  }

  @override
  Future<DeepLinkEvent?> getInitialLink() async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri == null) return null;
      Log.info('Cold-start deep link: $uri', _tag);
      return tryParse(uri);
    } catch (e, stack) {
      Log.error('Failed to fetch initial deep link', e, stack);
      return null;
    }
  }

  @override
  DeepLinkEvent? tryParse(Uri uri) {
    for (final parser in _parsers) {
      final event = parser.parse(uri);
      if (event != null) return event;
    }
    Log.warning('No parser matched URI: $uri', _tag);
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    if (_started) return;
    _started = true;

    _sub = _appLinks.uriLinkStream.listen(
      (uri) {
        final event = tryParse(uri);
        if (event != null) {
          Log.info('Deep link received: ${event.route}', _tag);
          _events.add(event);
        }
      },
      onError: (Object e, StackTrace stack) {
        Log.error('Deep link stream error', e, stack);
      },
    );

    // Cold-start resolution. Fire-and-forget; emits onto the same stream
    // listeners are already subscribed to.
    unawaited(_emitInitialLink());
  }

  Future<void> _emitInitialLink() async {
    final initial = await getInitialLink();
    if (initial != null) {
      _events.add(initial);
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    _events.close();
    super.onClose();
  }
}
