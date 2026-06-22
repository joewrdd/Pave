/// Logger interface — swap implementations in tests via
/// `LoggerService.configure(MockLoggerService())`.
abstract class ILoggerService {
  void debug(String message, [String? tag]);
  void info(String message, [String? tag]);
  void warning(String message, [String? tag]);
  void error(String message, [dynamic error, StackTrace? stackTrace]);

  /// Semantic API call log: `[API] GET /api/v1/users → 200`.
  void api(String method, String endpoint, [int? statusCode]);

  /// User action log for analytics-correlated debug.
  void action(String action, [Map<String, dynamic>? params]);
}
