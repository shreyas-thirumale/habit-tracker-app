import 'package:flutter/foundation.dart';

class Log {
  static void d(String message) {
    if (kDebugMode) {
      print('🔍 DEBUG: $message');
    }
  }

  static void i(String message) {
    if (kDebugMode) {
      print('ℹ️  INFO: $message');
    }
  }

  static void w(String message) {
    if (kDebugMode) {
      print('⚠️  WARN: $message');
    }
  }

  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('❌ ERROR: $message');
      if (error != null) {
        print('Error details: $error');
      }
      if (stackTrace != null) {
        print('Stack trace: $stackTrace');
      }
    }
  }

  static void v(String message) {
    if (kDebugMode) {
      print('🔍 VERBOSE: $message');
    }
  }
}
