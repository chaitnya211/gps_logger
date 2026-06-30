import 'dart:developer';

class AppLogger {
  static void info(String message) {
    log(
      message,
      name: 'APP',
    );
  }

  static void error(String message) {
    log(
      message,
      name: 'APP ERROR',
    );
  }
}