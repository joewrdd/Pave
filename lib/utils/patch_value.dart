/// Sentinel for partial updates (PATCH bodies) that must distinguish:
///   - field absent — don't change
///   - field present and explicitly null — clear it
///   - field present with value — overwrite it
///
/// Plain `null` collapses the first two cases. `PatchValue` keeps them
/// distinct so a nullable contract field (e.g. `additional_info`) can be
/// cleared via PATCH.
///
/// Usage in a request DTO:
/// ```dart
/// class UserAddressUpdate {
///   final PatchValue<String?> additionalInfo;
///   UserAddressUpdate({this.additionalInfo = const PatchValue.absent()});
///   Map<String, dynamic> toJson() {
///     final body = <String, dynamic>{};
///     if (additionalInfo.isPresent) {
///       body['additional_info'] = additionalInfo.value; // may be null
///     }
///     return body;
///   }
/// }
/// ```
class PatchValue<T> {
  /// Field omitted from request body — server keeps existing value.
  const PatchValue.absent()
      : _value = null,
        isPresent = false;

  /// Field present in request body. [v] may be null (when [T] is nullable)
  /// to signal "clear it".
  const PatchValue.value(T v)
      : _value = v,
        isPresent = true;

  final T? _value;
  final bool isPresent;
  bool get isAbsent => !isPresent;

  /// Throws [StateError] when [isAbsent]. Guard with [isPresent].
  T get value {
    if (!isPresent) {
      throw StateError(
        'Cannot read .value on an absent PatchValue. Guard with .isPresent.',
      );
    }
    return _value as T;
  }

  /// Convenience: write into [body] under [key] iff present.
  void writeIfPresent(Map<String, dynamic> body, String key) {
    if (isPresent) body[key] = _value;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PatchValue<T> &&
        other.isPresent == isPresent &&
        other._value == _value;
  }

  @override
  int get hashCode => Object.hash(isPresent, _value);

  @override
  String toString() =>
      isPresent ? 'PatchValue.value($_value)' : 'PatchValue.absent()';
}
