/// Base exception type for the deep links subsystem.
class DeepLinkException implements Exception {
  const DeepLinkException(this.message, {this.uri, this.cause});

  final String message;
  final Uri? uri;
  final Object? cause;

  @override
  String toString() {
    final parts = <String>['DeepLinkException: $message'];
    if (uri != null) parts.add('uri=$uri');
    if (cause != null) parts.add('cause=$cause');
    return parts.join(' ');
  }
}

/// Thrown when no registered parser can handle an incoming URI.
class DeepLinkNotFoundException extends DeepLinkException {
  const DeepLinkNotFoundException(Uri uri)
      : super('No parser matched URI', uri: uri);
}

/// Thrown when a URI is well-formed but rejected by a parser
/// (malformed payload, bad params, etc).
class DeepLinkInvalidException extends DeepLinkException {
  const DeepLinkInvalidException(Uri uri, String reason)
      : super('Invalid deep link: $reason', uri: uri);
}

/// Thrown when a deep link targets a route that is not in the allowlist.
class DeepLinkRouteForbiddenException extends DeepLinkException {
  const DeepLinkRouteForbiddenException(Uri uri, this.route)
      : super('Route not in allowlist', uri: uri);

  final String route;

  @override
  String toString() => 'DeepLinkRouteForbiddenException: route=$route, uri=$uri';
}
