/// Backend response envelope.
///
/// All API responses follow this shape:
///   `{ "success": bool, "message": string, "data": T?, "code": int? }`
///
/// `T` is the typed payload. Use the generic factory:
///   `StandardResponse<MyModel>.fromJson(json, MyModel.fromJson)`
class StandardResponse<T> {
  const StandardResponse({
    required this.success,
    required this.message,
    this.data,
    this.httpStatus,
  });

  final bool success;
  final String message;
  final T? data;
  final int? httpStatus;

  factory StandardResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    final rawCode = json['code'];
    final parsedStatus = rawCode is int
        ? rawCode
        : int.tryParse(rawCode?.toString() ?? '');
    return StandardResponse<T>(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      httpStatus: parsedStatus,
    );
  }

  Map<String, dynamic> toJson(Object? Function(T)? toJsonT) {
    return {
      'success': success,
      'message': message,
      'data': data != null && toJsonT != null ? toJsonT(data as T) : data,
      'code': httpStatus,
    };
  }

  @override
  String toString() =>
      'StandardResponse(success: $success, message: $message, '
      'data: $data, httpStatus: $httpStatus)';
}
