import 'deep_link_event.dart';

/// Pluggable parser. The service runs registered parsers in insertion order
/// (most recently registered first); the first non-null result wins.
abstract class DeepLinkParser {
  DeepLinkEvent? parse(Uri uri);
}

/// Default parser. Maps `<scheme>://<host><path>?<params>` to a route of the
/// form `/host/path` and copies query parameters verbatim.
///
/// If [scheme] is supplied, parsers other URI schemes return null (delegating
/// to a different parser, e.g. https for universal links).
class DefaultDeepLinkParser implements DeepLinkParser {
  const DefaultDeepLinkParser({this.scheme});

  final String? scheme;

  @override
  DeepLinkEvent? parse(Uri uri) {
    if (scheme != null && uri.scheme != scheme) return null;

    final hostSegment = uri.host.isEmpty ? '' : '/${uri.host}';
    final pathSegment = uri.path;
    final route =
        ('$hostSegment$pathSegment').replaceAll(RegExp(r'/+'), '/');

    return DeepLinkEvent(
      uri: uri,
      route: route.isEmpty ? '/' : route,
      params: Map<String, String>.from(uri.queryParameters),
      receivedAt: DateTime.now(),
    );
  }
}

/// Parser that only accepts URIs whose route is contained in [allowed].
/// Useful as a route allowlist preventing malicious payload navigation.
class AllowlistDeepLinkParser implements DeepLinkParser {
  const AllowlistDeepLinkParser({
    required this.delegate,
    required this.allowed,
  });

  final DeepLinkParser delegate;
  final Set<String> allowed;

  @override
  DeepLinkEvent? parse(Uri uri) {
    final event = delegate.parse(uri);
    if (event == null) return null;
    return allowed.contains(event.route) ? event : null;
  }
}
