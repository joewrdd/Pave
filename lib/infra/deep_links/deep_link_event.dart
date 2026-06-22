import 'package:flutter/foundation.dart';

/// Typed value object emitted when a deep link activates.
///
/// [route] is the normalized application route string (e.g. `/post/123`),
/// derived by the active [DeepLinkParser]. [params] holds parsed query
/// parameters. [uri] preserves the original URI for round-trip access.
@immutable
class DeepLinkEvent {
  const DeepLinkEvent({
    required this.uri,
    required this.route,
    this.params = const {},
    required this.receivedAt,
  });

  final Uri uri;
  final String route;
  final Map<String, String> params;
  final DateTime receivedAt;

  DeepLinkEvent copyWith({
    Uri? uri,
    String? route,
    Map<String, String>? params,
    DateTime? receivedAt,
  }) {
    return DeepLinkEvent(
      uri: uri ?? this.uri,
      route: route ?? this.route,
      params: params ?? this.params,
      receivedAt: receivedAt ?? this.receivedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeepLinkEvent &&
          other.uri == uri &&
          other.route == route &&
          mapEquals(other.params, params));

  @override
  int get hashCode => Object.hash(uri, route, Object.hashAll(params.entries));

  @override
  String toString() =>
      'DeepLinkEvent(route: $route, params: $params, uri: $uri)';
}
