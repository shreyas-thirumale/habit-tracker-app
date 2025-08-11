import '../services/logger.dart';

class Guard {
  /// Safely execute an async operation with error handling
  static Future<T?> safeAsync<T>(
    Future<T> Function() operation, {
    String? context,
    T? fallback,
  }) async {
    try {
      return await operation();
    } catch (e, stackTrace) {
      Log.e('${context ?? 'Operation'} failed', e, stackTrace);
      return fallback;
    }
  }

  /// Safely execute an async operation that returns void
  static Future<void> safeAsyncVoid(
    Future<void> Function() operation, {
    String? context,
  }) async {
    try {
      await operation();
    } catch (e, stackTrace) {
      Log.e('${context ?? 'Operation'} failed', e, stackTrace);
    }
  }

  /// Execute an async operation with custom error handling
  static Future<T?> safeAsyncWithHandler<T>(
    Future<T> Function() operation,
    T? Function(dynamic error, StackTrace? stackTrace) errorHandler, {
    String? context,
  }) async {
    try {
      return await operation();
    } catch (e, stackTrace) {
      Log.e('${context ?? 'Operation'} failed', e, stackTrace);
      return errorHandler(e, stackTrace);
    }
  }
}
