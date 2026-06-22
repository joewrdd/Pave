import 'dart:async';

import 'deep_link_event.dart';
import 'deep_link_parser.dart';

/// Public contract for the deep link service.
///
/// Implementations listen for incoming URIs (cold start + warm reception)
/// and emit them as typed [DeepLinkEvent]s through [linkStream].
/// Consumers register one or more [DeepLinkParser]s to translate URIs into
/// application route events.
abstract class IDeepLinkService {
  /// Broadcast stream of links activated while the app is running.
  Stream<DeepLinkEvent> get linkStream;

  /// The link the app was cold-started with, if any. Returns null when the
  /// app was launched normally.
  Future<DeepLinkEvent?> getInitialLink();

  /// Register a parser. Parsers added later are tried first, so a feature
  /// can override the default with a route-specific implementation.
  void registerParser(DeepLinkParser parser);

  /// Manually parse a URI without consuming it from the live stream.
  /// Returns null if no parser claims it.
  DeepLinkEvent? tryParse(Uri uri);
}
